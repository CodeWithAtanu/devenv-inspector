import 'package:flutter/material.dart';
import '../screens/dashboard_screen.dart';
import '../models/tool_status.dart';
import '../screens/settings_screen.dart';

class AppScaffold extends StatefulWidget {
  final Widget child;
  final List<ToolStatus> results;

  const AppScaffold({
    super.key,
    required this.child,
    required this.results,
  });

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 220,
            color: Theme.of(context).colorScheme.surfaceVariant,
            child: Column(
              children: [
                const SizedBox(height: 24),
                const Text(
                  "DevEnv\nInspector",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                _navItem(Icons.dashboard, "Dashboard", 0),
                _navItem(Icons.build, "Inspector", 1),
                _navItem(Icons.settings, "Settings", 2), // ✅ ADD THIS
              ],
            ),
          ),

          // Content
          Expanded(
            child: selectedIndex == 0
                ? DashboardScreen(results: widget.results)
                : selectedIndex == 1
                ? widget.child
                : const SettingsScreen(),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String title, int index) {
    final selected = selectedIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: selected
            ? Theme.of(context)
            .colorScheme
            .primary
            .withAlpha(30)
            : Colors.transparent,
      ),
      child: ListTile(
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            icon,
            key: ValueKey(selected),
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context)
                .colorScheme
                .onSurfaceVariant,
          ),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context)
                .colorScheme
                .onSurfaceVariant,
          ),
          child: Text(title),
        ),
        onTap: () {
          setState(() => selectedIndex = index);
        },
      ),
    );
  }
}