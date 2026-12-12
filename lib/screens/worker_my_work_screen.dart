import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import '../widgets/kapwa_animations.dart';
import 'job_details_screen.dart';

class WorkerMyWorkScreen extends StatelessWidget {
  const WorkerMyWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final myJobs = app.workerMyJobs;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Work & Applications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Completed jobs: ${app.currentUser?.completedJobs ?? 0} • Rating: ${app.currentUser?.rating ?? 5.0} ★',
                style: const TextStyle(color: AppColors.mutedBrown)),
            const SizedBox(height: 16),
            Expanded(
              child: myJobs.isEmpty
                  ? const Center(
                      child: Text('No applications or active jobs yet.\nBrowse "Find Jobs" to apply!',
                          textAlign: TextAlign.center, style: TextStyle(color: AppColors.mutedBrown)),
                    )
                  : ListView.builder(
                      itemCount: myJobs.length,
                      itemBuilder: (context, i) {
                        final job = myJobs[i];
                        return Card(
                          color: AppColors.surface,
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          child: ListTile(
                            title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('Client: ${job.posterName} • Status: ${job.status}',
                                style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
                            trailing: Text('₱${job.budget.toStringAsFixed(0)}',
                                style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold)),
                            onTap: () => Navigator.push(context, kapwaRoute(JobDetailsScreen(job: job))),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}