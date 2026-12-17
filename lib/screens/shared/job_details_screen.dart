import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';
import 'home_jobs_screen.dart';
import 'payment_screen.dart';
import 'rating_screen.dart';
import 'chat_screen.dart';
import 'user_profile_screen.dart';

class JobDetailsScreen extends StatelessWidget {
  final JobPost job;
  const JobDetailsScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final liveJob = app.jobs.firstWhere((j) => j.id == job.id, orElse: () => job);
    final isSaved = app.savedJobIds.contains(liveJob.id);
    final isCustomer = app.currentUser?.role == 'customer';
    final alreadyApplied = liveJob.applicants.any((a) => a.workerId == app.currentUser?.id);
    final usualCategories = app.usualJobCategoriesForClient(liveJob.customerId);
    final clientReviewsCount = app.reviewsForUser(liveJob.customerId).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job details'),
        actions: [
          if (!isCustomer)
            IconButton(
              icon: Icon(
                isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isSaved ? AppColors.errorBrick : null,
              ),
              onPressed: () => app.toggleSaveJob(liveJob.id),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 155,
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surfaceTan,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: (liveJob.photoPath != null && liveJob.photoPath!.isNotEmpty)
                  ? Image.network(
                      liveJob.photoPath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _categoryBanner(liveJob),
                    )
                  : _categoryBanner(liveJob),
            ),
            const SizedBox(height: 16),
            Text(liveJob.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  '₱${liveJob.budget.toStringAsFixed(0)}',
                  style: const TextStyle(color: AppColors.primaryBrown, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Text('  fixed price', style: TextStyle(color: AppColors.mutedBrown)),
                const Spacer(),
                Chip(label: Text(liveJob.status), backgroundColor: AppColors.surfaceTan),
              ],
            ),
            const SizedBox(height: 14),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.push(
                context,
                kapwaRoute(
                  UserProfileScreen(
                    userId: liveJob.customerId,
                    fallbackName: liveJob.posterName,
                    forceRole: 'customer',
                  ),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: AppColors.primaryBrown,
                          child: Text(liveJob.posterInitials, style: const TextStyle(color: Colors.white)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(liveJob.posterName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified_rounded, size: 15, color: AppColors.successOlive),
                                ],
                              ),
                              Text(
                                '★ ${liveJob.posterRating} • $clientReviewsCount reviews • Tap for profile',
                                style: const TextStyle(color: AppColors.caramel, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.mutedBrown),
                      ],
                    ),
                    if (usualCategories.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Usually posts: ${usualCategories.entries.map((e) => "${e.key} (${e.value})").join(", ")}',
                        style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined, color: AppColors.primaryBrown),
              title: Text(liveJob.location),
              trailing: Text(liveJob.distance, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule_rounded, color: AppColors.primaryBrown),
              title: Text(liveJob.schedule),
              trailing: Text('About ${liveJob.duration}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            Text(liveJob.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 18),
            if (isCustomer && liveJob.status == 'Open') ...[
              const Text('Applicants (tap to view profile)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (liveJob.applicants.isEmpty)
                const Text('Waiting for workers to apply...', style: TextStyle(color: AppColors.mutedBrown))
              else
                ...liveJob.applicants.map(
                  (applicant) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: () => Navigator.push(
                        context,
                        kapwaRoute(
                          UserProfileScreen(
                            userId: applicant.workerId,
                            fallbackName: applicant.workerName,
                            forceRole: 'worker',
                          ),
                        ),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.caramel,
                        child: Text(applicant.initials, style: const TextStyle(color: Colors.white)),
                      ),
                      title: Text(applicant.workerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('★ ${applicant.rating} • ${applicant.completedJobs} completed'),
                      trailing: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBrown,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () async {
                          await KapwaLoader.run(
                            context,
                            () => app.bookWorker(liveJob, applicant),
                            message: 'Approving worker...',
                          );
                          if (!context.mounted) return;
                          Navigator.push(context, kapwaRoute(PaymentScreen(job: liveJob)));
                        },
                        child: const Text('Approve'),
                      ),
                    ),
                  ),
                ),
            ] else
              Text('${liveJob.applicants.length} applicant(s)', style: const TextStyle(color: AppColors.mutedBrown)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _buildBottomBar(context, app, liveJob, isCustomer, alreadyApplied),
        ),
      ),
    );
  }

  Widget _categoryBanner(JobPost liveJob) {
    final catColor = AppColors.categoryColor(liveJob.category);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Chip(label: Text(liveJob.category), backgroundColor: AppColors.surface),
        const SizedBox(height: 6),
        Icon(HomeJobsScreen.categoryIcon(liveJob.category), color: catColor, size: 42),
      ],
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    AppProvider app,
    JobPost liveJob,
    bool isCustomer,
    bool alreadyApplied,
  ) {
    final uid = app.currentUser?.id ?? '';
    final isApprovedPair = liveJob.status != 'Open' &&
        liveJob.status != 'Removed' &&
        (liveJob.customerId == uid || liveJob.assignedWorkerId == uid);

    Widget chatBtn() => IconButton.outlined(
          tooltip: 'Open Chat',
          style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
          icon: const Icon(Icons.chat_bubble_outline, color: AppColors.primaryBrown),
          onPressed: () => Navigator.push(context, kapwaRoute(JobChatDetailScreen(job: liveJob))),
        );

    if (liveJob.status == 'Completed') {
      final rated = isCustomer ? liveJob.customerRated : liveJob.workerRated;
      return Row(
        children: [
          if (isApprovedPair) ...[chatBtn(), const SizedBox(width: 10)],
          Expanded(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.goldenTan,
                foregroundColor: AppColors.cocoaText,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: rated ? null : () => Navigator.push(context, kapwaRoute(RatingScreen(job: liveJob))),
              child: Text(rated ? 'Review Submitted' : 'Rate & Review', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      );
    }

    if (isCustomer) {
      if (liveJob.status == 'Accepted') {
        return Row(
          children: [
            chatBtn(),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBrown,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.push(context, kapwaRoute(PaymentScreen(job: liveJob))),
                child: const Text('Pay to Start Job', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      }
      if (liveJob.status == 'Awaiting Confirmation' || liveJob.status == 'In Progress') {
        return Row(
          children: [
            chatBtn(),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldenTan,
                  foregroundColor: AppColors.cocoaText,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () async {
                  await KapwaLoader.run(
                    context,
                    () => app.confirmCompletion(liveJob),
                    message: 'Releasing payment...',
                  );
                  if (!context.mounted) return;
                  Navigator.push(context, kapwaRoute(RatingScreen(job: liveJob)));
                },
                child: const Text('Confirm Completion', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      }
      return const SizedBox.shrink();
    } else {
      // Worker Side
      if (liveJob.assignedWorkerId == uid && liveJob.status == 'Accepted') {
        return ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBrown,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('Approved! Chat with Client', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => Navigator.push(context, kapwaRoute(JobChatDetailScreen(job: liveJob))),
        );
      }
      if (liveJob.assignedWorkerId == uid && liveJob.status == 'In Progress') {
        return Row(
          children: [
            chatBtn(),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.goldenTan,
                  foregroundColor: AppColors.cocoaText,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () async {
                  await KapwaLoader.run(
                    context,
                    () => app.markJobDone(liveJob),
                    message: 'Updating status...',
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Marked as done! Waiting for client confirmation.')),
                  );
                },
                child: const Text('Mark as Done', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        );
      }
      if (liveJob.assignedWorkerId == uid && liveJob.status == 'Awaiting Confirmation') {
        return ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBrown,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.chat_bubble_outline),
          label: const Text('Chat with Client', style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: () => Navigator.push(context, kapwaRoute(JobChatDetailScreen(job: liveJob))),
        );
      }

      if (liveJob.status != 'Open') return const SizedBox.shrink();

      // Open job: No chat until approved! Only Apply button.
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryBrown,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(52),
        ),
        onPressed: alreadyApplied
            ? null
            : () async {
                await KapwaLoader.run(
                  context,
                  () => app.applyToJob(liveJob),
                  message: 'Sending application...',
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Application sent! Chat unlocks once approved.')),
                );
              },
        child: Text(
          alreadyApplied ? 'Applied • Waiting for Approval' : 'Apply now',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
    }
  }
}