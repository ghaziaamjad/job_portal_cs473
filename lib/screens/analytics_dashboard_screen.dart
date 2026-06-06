import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/job_provider.dart';
import '../providers/application_provider.dart';

class AnalyticsDashboardScreen extends StatelessWidget {
  const AnalyticsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
      ),
      body: Consumer2<JobProvider, ApplicationProvider>(
        builder: (context, jobProvider, appProvider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Overview Cards
              const Text(
                'Overview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _OverviewCard(
                    icon: Icons.work,
                    title: 'Total Jobs',
                    value: jobProvider.jobs.length.toString(),
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _OverviewCard(
                    icon: Icons.send,
                    title: 'Applications',
                    value: appProvider.totalApplications.toString(),
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _OverviewCard(
                    icon: Icons.bookmark,
                    title: 'Saved Jobs',
                    value: jobProvider.savedJobs.length.toString(),
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 12),
                  _OverviewCard(
                    icon: Icons.star,
                    title: 'Offers',
                    value: appProvider.offerCount.toString(),
                    color: Colors.purple,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Jobs by Category - Pie Chart
              if (jobProvider.jobsByCategory.isNotEmpty) ...[
                const Text(
                  'Jobs by Category',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 220,
                          child: PieChart(
                            PieChartData(
                              sections: _buildPieSections(
                                  jobProvider.jobsByCategory),
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildLegend(jobProvider.jobsByCategory),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Jobs by Type - Bar Chart
              if (jobProvider.jobsByType.isNotEmpty) ...[
                const Text(
                  'Jobs by Employment Type',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      height: 200,
                      child: BarChart(
                        BarChartData(
                          barGroups:
                              _buildBarGroups(jobProvider.jobsByType),
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final keys = jobProvider.jobsByType.keys
                                      .toList();
                                  if (value.toInt() < keys.length) {
                                    return Text(
                                      keys[value.toInt()],
                                      style: const TextStyle(fontSize: 11),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // Applications by Status
              if (appProvider.applications.isNotEmpty) ...[
                const Text(
                  'Applications by Status',
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: appProvider.applicationsByStatus.entries
                          .map((e) => Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 10),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(e.key,
                                            style: const TextStyle(
                                                fontWeight:
                                                    FontWeight.w500)),
                                        Text(e.value.toString(),
                                            style: const TextStyle(
                                                color: Colors.grey)),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    LinearProgressIndicator(
                                      value: e.value /
                                          appProvider.totalApplications,
                                      backgroundColor:
                                          Colors.grey.shade200,
                                      valueColor:
                                          const AlwaysStoppedAnimation<
                                                  Color>(
                                              Color(0xFF1E88E5)),
                                      minHeight: 8,
                                      borderRadius:
                                          BorderRadius.circular(4),
                                    ),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // Top Skills in Demand
              const Text(
                'Top Skills in Demand',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: jobProvider.topSkillsDemand
                        .take(6)
                        .map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 100,
                                    child: Text(e.key,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500)),
                                  ),
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      value: e.value /
                                          (jobProvider.topSkillsDemand
                                                  .first.value ==
                                              0
                                              ? 1
                                              : jobProvider
                                                  .topSkillsDemand
                                                  .first
                                                  .value),
                                      backgroundColor:
                                          Colors.grey.shade200,
                                      valueColor:
                                          const AlwaysStoppedAnimation(
                                              Colors.green),
                                      minHeight: 8,
                                      borderRadius:
                                          BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('${e.value}',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey)),
                                ],
                              ),
                            ))
                        .toList(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  List<PieChartSectionData> _buildPieSections(Map<String, int> data) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    final total = data.values.reduce((a, b) => a + b);
    return data.entries.toList().asMap().entries.map((e) {
      final index = e.key;
      final entry = e.value;
      return PieChartSectionData(
        value: entry.value.toDouble(),
        title: '${(entry.value / total * 100).toStringAsFixed(0)}%',
        color: colors[index % colors.length],
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.white, fontSize: 11),
      );
    }).toList();
  }

  Widget _buildLegend(Map<String, int> data) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
    ];
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: data.entries.toList().asMap().entries.map((e) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: colors[e.key % colors.length],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(e.value.key,
                style: const TextStyle(fontSize: 11)),
          ],
        );
      }).toList(),
    );
  }

  List<BarChartGroupData> _buildBarGroups(Map<String, int> data) {
    return data.entries.toList().asMap().entries.map((e) {
      return BarChartGroupData(
        x: e.key,
        barRods: [
          BarChartRodData(
            toY: e.value.value.toDouble(),
            color: const Color(0xFF1E88E5),
            width: 30,
            borderRadius: BorderRadius.circular(4),
          ),
        ],
      );
    }).toList();
  }
}

class _OverviewCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _OverviewCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                title,
                style: const TextStyle(
                    color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
