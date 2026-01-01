import 'package:flutter/material.dart';
import '../models/tool_status.dart';
import '../services/ai_service.dart';

class ToolCard extends StatelessWidget {
  final ToolStatus tool;
  final VoidCallback onTap;

  const ToolCard({
    super.key,
    required this.tool,
    required this.onTap,
  });

  Future<void> _showAIInfo(
      BuildContext context, String title, String issue) async {
    final ai = AIService();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: SizedBox(
          height: 100,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );

    String explanation;
    try {
      explanation = await ai.explainIssue(title, issue);
    } catch (e) {
      explanation = "AI service failed.\nReason: $e";
    } finally {
      Navigator.pop(context);
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("$title – AI Info"),
        content: SingleChildScrollView(child: Text(explanation)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: tool.isInstalled
              ? Colors.green.withOpacity(0.4)
              : Colors.red.withOpacity(0.4),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Icon(
            tool.isInstalled ? Icons.check_circle : Icons.error,
            key: ValueKey(tool.isInstalled),
            color: tool.isInstalled ? Colors.green : Colors.red,
            size: 28,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                tool.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Chip(
              label: Text(
                tool.isInstalled ? "READY" : "MISSING",
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: tool.isInstalled
                  ? Colors.green.withOpacity(0.15)
                  : Colors.red.withOpacity(0.15),
              labelStyle: TextStyle(
                color: tool.isInstalled ? Colors.green : Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        subtitle: Text(
          tool.message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: "AI Explanation",
          onPressed: () {
            _showAIInfo(
              context,
              tool.name,
              tool.isInstalled
                  ? "Tool is installed. Explain its purpose and common issues."
                  : tool.message,
            );
          },
        ),
        onTap: onTap,
      ),
    );
  }
}