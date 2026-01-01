import 'package:flutter/material.dart';
import '../services/system_checker.dart';
import '../models/tool_status.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/tool_card.dart';
import '../services/ai_service.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import '../data/tool_fix_guides.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/update_service.dart';
import '../services/app_version.dart';
import '../services/version_compare.dart';
import '../widgets/update_dialog.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SystemChecker checker = SystemChecker();
  List<ToolStatus> results = [];
  bool aiSummaryLoading = false;
  String? aiSystemSummary;
  bool loading = false;
  bool hasScanned = false;
  ToolStatus? selectedTool;
  String? aiExplanation;
  bool aiLoading = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkUpdate(context);
    });
  }

  Future<void> checkUpdate(BuildContext context) async {
    final current = await AppVersion.getCurrentVersion();
    final update = await UpdateService.checkForUpdate();

    if (update == null) return;

    if (isNewerVersion(current, update.version)) {
      showDialog(
        context: context,
        barrierDismissible: !update.mandatory,
        builder: (_) => UpdateDialog(updateInfo: update),
      );
    }
  }
  int get installedCount =>
      results.where((t) => t.isInstalled).length;

  int get missingCount =>
      results.where((t) => !t.isInstalled).length;

  double get readinessPercent {
    if (results.isEmpty) return 0;
    return installedCount / results.length;
  }
  double categoryProgress(ToolCategory category) {
    final tools = results.where((t) => t.category == category).toList();
    if (tools.isEmpty) return 0;

    final installedCount = tools.where((t) => t.isInstalled).length;
    return installedCount / tools.length;
  }

  Future<void> scanSystem() async {
    setState(() => loading = true);

    final data = await checker.runChecks();

    ToolStatus? autoSelect;

    // 🔥 Prefer first missing tool
    try {
      autoSelect = data.firstWhere((t) => !t.isInstalled);
    } catch (_) {
      // fallback: first tool if all installed
      if (data.isNotEmpty) {
        autoSelect = data.first;
      }
    }

    setState(() {
      results = data;
      hasScanned = true;
      selectedTool = autoSelect; // ✅ AUTO OPEN
      loading = false;
    });
  }
  Widget _summaryCard(BuildContext context) {
    final percent = (readinessPercent * 100).round();

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "System Status",
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _statusChip(
                        context,
                        Icons.check_circle,
                        "$installedCount Installed",
                        Colors.green,
                      ),
                      const SizedBox(width: 8),
                      _statusChip(
                        context,
                        Icons.cancel,
                        "$missingCount Missing",
                        Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              "$percent%",
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: percent == 100
                    ? Colors.green
                    : Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _statusChip(
      BuildContext context,
      IconData icon,
      String label,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }
  Map<ToolCategory, List<ToolStatus>> groupByCategory(List<ToolStatus> tools) {
    final Map<ToolCategory, List<ToolStatus>> map = {};
    for (final tool in tools) {
      map.putIfAbsent(tool.category, () => []).add(tool);
    }
    return map;
  }
  Future<void> analyzeSystemWithAI() async {
    if (results.isEmpty) return;

    setState(() {
      aiSummaryLoading = true;
      aiSystemSummary = null;
    });

    final ai = AIService();

    try {
      final response = await ai
          .explainIssue(
        "System Analysis",
        buildSystemPrompt(),
      )
          .timeout(const Duration(seconds: 25));

      setState(() {
        aiSystemSummary = response;
      });
    } on TimeoutException {
      setState(() {
        aiSystemSummary =
        "⏱ AI analysis timed out.\nPlease try again or check your internet connection.";
      });
    } catch (e) {
      setState(() {
        aiSystemSummary =
        "❌ AI analysis failed.\nReason: ${e.toString()}";
      });
    } finally {
      setState(() {
        aiSummaryLoading = false;
      });
    }
  }
  String buildSystemPrompt() {
    final buffer = StringBuffer();

    buffer.writeln("Analyze the developer system readiness.");
    buffer.writeln("Give a concise summary and actionable fixes.");
    buffer.writeln("");

    for (final tool in results) {
      buffer.writeln(
        "- ${tool.name}: ${tool.isInstalled ? "Installed" : "Missing"}",
      );

      if (!tool.isInstalled && tool.message != null) {
        buffer.writeln("  Error: ${tool.message}");
      }
    }

    buffer.writeln("");
    buffer.writeln("Return:");
    buffer.writeln("1. Overall readiness summary");
    buffer.writeln("2. Missing tools");
    buffer.writeln("3. Priority fixes");
    buffer.writeln("4. Optional improvements");

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final groupedTools = groupByCategory(results);

    return AppScaffold(
      results: results,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 🔹 Title
            Text(
              "System Readiness",
              style: Theme.of(context).textTheme.headlineMedium,
            ),

            const SizedBox(height: 16),

            // 🔹 Buttons
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: scanSystem,
                  icon: const Icon(Icons.search),
                  label: const Text("Scan System"),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.psychology),
                  label: const Text("Analyze My System (AI)"),
                  onPressed: results.isEmpty ? null : analyzeSystemWithAI,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 🔹 Summary
            if (results.isNotEmpty) ...[
              _summaryCard(context),
              const SizedBox(height: 16),
              _categoryDashboard(),
            ],

            const SizedBox(height: 16),

            // 🔹 AI loading
            if (aiSummaryLoading)
              const Center(child: CircularProgressIndicator()),

            // 🔹 AI summary
            if (!aiSummaryLoading && aiSystemSummary != null)
              Card(
                margin: const EdgeInsets.only(top: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "AI System Summary",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ✅ FIX: make AI summary scrollable
                      SizedBox(
                        height: 260, // important for desktop
                        child: SingleChildScrollView(
                          child: Text(
                            aiSystemSummary!,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 🔹 MAIN CONTENT (FIXED)
            Expanded(
              child: Row(
                children: [

                  // LEFT: Tool list
                  Expanded(
                    flex: 2,
                    child: ListView(
                      children: groupedTools.entries
                          .map((e) => _categorySection(e.key, e.value))
                          .toList(),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // RIGHT: Detail panel
                  Expanded(
                    flex: 3,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: selectedTool != null
                          ? _toolDetailPanel(selectedTool!)
                          : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.touch_app,
                              size: 48,
                              color: Theme.of(context)
                                  .colorScheme
                                  .primary,
                            ),
                            const SizedBox(height: 12),
                            const Text("Select a tool"),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _categoryDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _categoryTile("Backend", ToolCategory.backend),
        _categoryTile("Frontend", ToolCategory.frontend),
        _categoryTile("Mobile", ToolCategory.mobile),
        _categoryTile("System", ToolCategory.system),
      ],
    );
  }

  Widget _categoryTile(String title, ToolCategory category) {
    final progress = categoryProgress(category);

    Color color;
    if (progress >= 0.75) {
      color = Colors.green;
    } else if (progress >= 0.4) {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$title – ${(progress * 100).toInt()}%",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: progress,
            color: color,
            backgroundColor: color.withOpacity(0.2),
            minHeight: 8,
          ),
        ],
      ),
    );
  }
  Widget _categorySection(
      ToolCategory category,
      List<ToolStatus> tools,
      ) {
    return ExpansionTile(
      initiallyExpanded: true,
      title: Text(
        _categoryTitle(category),
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      children: tools.map((tool) {
        return ToolCard(
          tool: tool,
          onTap: () {
            setState(() {
              selectedTool = tool;
              aiExplanation = null;
            });
          },
        );
      }).toList(),
    );
  }

  String _categoryTitle(ToolCategory category) {
    switch (category) {
      case ToolCategory.backend:
        return "Backend Tools";
      case ToolCategory.frontend:
        return "Frontend Tools";
      case ToolCategory.mobile:
        return "Mobile Development";
      case ToolCategory.system:
        return "System Tools";
    }
  }
  Widget _toolDetailPanel(ToolStatus tool) {
    return Card(
      margin: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),

        // ✅ Make content scrollable
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔹 Header
              Row(
                children: [
                  Text(
                    tool.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        selectedTool = null;
                        aiExplanation = null;
                        aiLoading = false;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // 🔹 Tool message
              Text(
                tool.message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              // 🔧 Static Fix Guide (Instant)
              if (!tool.isInstalled && toolFixGuides.containsKey(tool.name)) ...[
                const SizedBox(height: 20),

                Text(
                  "Quick Fix (Recommended)",
                  style: Theme.of(context).textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  "Install Command:",
                  style: Theme.of(context).textTheme.labelMedium,
                ),

                const SizedBox(height: 4),

                SelectableText(
                  toolFixGuides[tool.name]?.installCommand ?? "",
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 6),

                ElevatedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text("Copy Install Command"),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(
                        text: toolFixGuides[tool.name]?.installCommand ?? "",
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Install command copied")),
                    );
                  },
                ),

                const SizedBox(height: 12),

                Text(
                  "Verify Installation:",
                  style: Theme.of(context).textTheme.labelMedium,
                ),

                const SizedBox(height: 4),

                SelectableText(
                  toolFixGuides[tool.name]?.verifyCommand ?? "",
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // 🔹 AI Fix Guide button
              ElevatedButton.icon(
                icon: const Icon(Icons.auto_fix_high),
                label: const Text("AI Fix Guide"),
                onPressed: () async {
                  setState(() {
                    aiLoading = true;
                    aiExplanation = null;
                  });

                  final ai = AIService();

                  try {
                    final response = await ai.explainIssue(
                      tool.name,
                      tool.message,
                    );

                    setState(() {
                      aiExplanation = response;
                    });
                  } catch (e) {
                    setState(() {
                      aiExplanation =
                      "AI service failed.\nReason: $e";
                    });
                  } finally {
                    setState(() {
                      aiLoading = false;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              // 🔄 Loading
              if (aiLoading)
                const Center(child: CircularProgressIndicator()),

              // 📄 AI Explanation
              if (!aiLoading && aiExplanation != null) ...[
                const SizedBox(height: 16),
                MarkdownBody(
                  data: aiExplanation!,
                  styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                    p: Theme.of(context).textTheme.bodyMedium,
                    h1: Theme.of(context).textTheme.titleLarge,
                    h2: Theme.of(context).textTheme.titleMedium,
                    strong: const TextStyle(fontWeight: FontWeight.bold),
                    code: const TextStyle(
                      fontFamily: 'monospace',
                      backgroundColor: Color(0x11000000),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}