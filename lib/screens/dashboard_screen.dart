import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/tool_status.dart';

class DashboardScreen extends StatelessWidget {
  final List<ToolStatus> results;

  const DashboardScreen({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    final installed = results.where((t) => t.isInstalled).length;
    final missing = results.length - installed;
    final readiness =
    results.isEmpty ? 0 : ((installed / results.length) * 100).round();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "System Dashboard",
            style: Theme.of(context).textTheme.headlineMedium,
          ),

          const SizedBox(height: 24),

          // Readiness Card
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "System Readiness",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                "Based on installed development tools",
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Chart
          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                sections: [
                  PieChartSectionData(
                    value: installed.toDouble(),
                    title: "Installed\n$installed",
                    color: Colors.green,
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: missing.toDouble(),
                    title: "Missing\n$missing",
                    color: Colors.red,
                    radius: 80,
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}