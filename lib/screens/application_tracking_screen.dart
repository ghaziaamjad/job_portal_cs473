import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/application_provider.dart';
import '../models/application_model.dart';

class ApplicationTrackingScreen extends StatelessWidget {
  const ApplicationTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Applications'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Sync',
            onPressed: () =>
                context.read<ApplicationProvider>().syncApplications(),
          ),
        ],
      ),
      body: Consumer<ApplicationProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Sync message
              if (provider.syncMessage != null)
                Container(
                  width: double.infinity,
                  color: Colors.blue.shade50,
                  padding: const EdgeInsets.symmetric(
                      vertical: 8, horizontal: 16),
                  child: Text(
                    provider.syncMessage!,
                    style: const TextStyle(color: Colors.blue, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ),

              // Stats row
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _StatCard('Total', provider.totalApplications,
                        Colors.blue),
                    _StatCard('Active', provider.activeApplications,
                        Colors.green),
                    _StatCard(
                        'Interviews', provider.interviewCount, Colors.orange),
                    _StatCard('Offers', provider.offerCount, Colors.purple),
                  ],
                ),
              ),

              if (provider.applications.isEmpty)
                const Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.work_outline,
                            size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text('No applications yet',
                            style: TextStyle(color: Colors.grey)),
                        SizedBox(height: 8),
                        Text('Apply for jobs to track them here',
                            style: TextStyle(
                                color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: provider.applications.length,
                    itemBuilder: (context, index) {
                      final app = provider.applications[index];
                      return _ApplicationCard(application: app);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatCard(this.label, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  final JobApplication application;
  const _ApplicationCard({required this.application});

  Color _statusColor(ApplicationStatus status) {
    switch (status) {
      case ApplicationStatus.applied:
        return Colors.blue;
      case ApplicationStatus.screening:
        return Colors.orange;
      case ApplicationStatus.interview:
        return Colors.purple;
      case ApplicationStatus.offer:
        return Colors.green;
      case ApplicationStatus.rejected:
        return Colors.red;
      case ApplicationStatus.withdrawn:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        application.jobTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        application.company,
                        style: TextStyle(
                            color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor(application.status)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: _statusColor(application.status)
                            .withOpacity(0.5)),
                  ),
                  child: Text(
                    application.statusText,
                    style: TextStyle(
                      color: _statusColor(application.status),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.calendar_today,
                    size: 13, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  'Applied: ${DateFormat('MMM dd, yyyy').format(application.appliedDate)}',
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                if (!application.isSynced) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.cloud_off,
                      size: 13, color: Colors.orange),
                  const Text(
                    ' Not synced',
                    style: TextStyle(color: Colors.orange, fontSize: 11),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            // Status progress
            _StatusProgressBar(currentStatus: application.status),
            const SizedBox(height: 12),
            // Update status buttons
            SizedBox(
              width: double.infinity,
              child: PopupMenuButton<ApplicationStatus>(
                onSelected: (status) {
                  context
                      .read<ApplicationProvider>()
                      .updateStatus(application.id, status);
                },
                itemBuilder: (_) => ApplicationStatus.values
                    .map((s) => PopupMenuItem(
                          value: s,
                          child: Text(
                              JobApplication(
                                id: '',
                                jobId: '',
                                jobTitle: '',
                                company: '',
                                appliedDate: DateTime.now(),
                                status: s,
                              ).statusText),
                        ))
                    .toList(),
                child: OutlinedButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.edit, size: 14),
                  label: const Text('Update Status',
                      style: TextStyle(fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusProgressBar extends StatelessWidget {
  final ApplicationStatus currentStatus;
  const _StatusProgressBar({required this.currentStatus});

  static const stages = [
    ApplicationStatus.applied,
    ApplicationStatus.screening,
    ApplicationStatus.interview,
    ApplicationStatus.offer,
  ];

  @override
  Widget build(BuildContext context) {
    if (currentStatus == ApplicationStatus.rejected ||
        currentStatus == ApplicationStatus.withdrawn) {
      return Row(
        children: [
          Icon(
            Icons.cancel,
            color: currentStatus == ApplicationStatus.rejected
                ? Colors.red
                : Colors.grey,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            currentStatus == ApplicationStatus.rejected
                ? 'Application Rejected'
                : 'Application Withdrawn',
            style: TextStyle(
              color: currentStatus == ApplicationStatus.rejected
                  ? Colors.red
                  : Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      );
    }

    final currentIndex = stages.indexOf(currentStatus);

    return Row(
      children: List.generate(stages.length, (i) {
        final isCompleted = i <= currentIndex;
        final isLast = i == stages.length - 1;

        return Expanded(
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted
                      ? const Color(0xFF1E88E5)
                      : Colors.grey.shade300,
                ),
                child: isCompleted
                    ? const Icon(Icons.check,
                        size: 12, color: Colors.white)
                    : null,
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i < currentIndex
                        ? const Color(0xFF1E88E5)
                        : Colors.grey.shade300,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
