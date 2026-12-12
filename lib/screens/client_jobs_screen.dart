import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import '../widgets/kapwa_animations.dart';
import 'job_details_screen.dart';

class ClientJobsScreen extends StatelessWidget {
  const ClientJobsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final myJobs = app.clientMyJobs;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryBrown,
                  child: Text(
                    app.currentUser?.initials ?? 'C',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Client Portal',
                      style: TextStyle(color: AppColors.caramel, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Hello, ${app.currentUser?.name ?? "Client"}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Your Posted Jobs', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Expanded(
              child: RefreshIndicator(
                onRefresh: app.refreshJobs,
                child: myJobs.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 80),
                          Center(
                            child: Text(
                              'You have not posted any jobs yet.\nTap "Post Job" below to hire help!\n(Pull down to refresh)',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.mutedBrown),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        itemCount: myJobs.length,
                        itemBuilder: (context, i) {
                          final job = myJobs[i];
                          return AnimatedEntrance(
                            delayMs: i * 50,
                            child: Card(
                              color: AppColors.surface,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(14),
                                title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${job.applicants.length} applicant(s) • Status: ${job.status}',
                                    style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12),
                                  ),
                                ),
                                trailing: Text(
                                  '₱${job.budget.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    color: AppColors.primaryBrown,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                onTap: () => Navigator.push(context, kapwaRoute(JobDetailsScreen(job: job))),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
