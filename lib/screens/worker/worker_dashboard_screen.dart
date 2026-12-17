import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';
import '../shared/home_jobs_screen.dart';
import '../shared/job_details_screen.dart';

class WorkerDashboardScreen extends StatefulWidget {
  final VoidCallback onFindJobs;
  const WorkerDashboardScreen({super.key, required this.onFindJobs});

  @override
  State<WorkerDashboardScreen> createState() => _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends State<WorkerDashboardScreen> {
  String _statusFilter = 'All';

  List<JobPost> _applyFilter(List<JobPost> all, String uid) {
    if (_statusFilter == 'All') return all;
    if (_statusFilter == 'Active') {
      return all
          .where((j) =>
              j.assignedWorkerId == uid &&
              (j.status == 'Accepted' || j.status == 'In Progress' || j.status == 'Awaiting Confirmation'))
          .toList();
    }
    if (_statusFilter == 'Applied') {
      return all.where((j) => j.status == 'Open').toList();
    }
    return all.where((j) => j.assignedWorkerId == uid && j.status == 'Completed').toList();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final uid = user?.id ?? '';
    final myJobs = app.workerMyJobs;
    final filtered = _applyFilter(myJobs, uid);
    final hasPhoto = user?.photoUrl != null && user!.photoUrl!.isNotEmpty;

    final earnings = app.workerTotalEarnings(uid);
    final activeCount = myJobs
        .where((j) =>
            j.assignedWorkerId == uid &&
            (j.status == 'Accepted' || j.status == 'In Progress' || j.status == 'Awaiting Confirmation'))
        .length;
    final appliedCount = myJobs.where((j) => j.status == 'Open').length;
    final completedCount = myJobs.where((j) => j.assignedWorkerId == uid && j.status == 'Completed').length;
    final openCount = app.workerOpenJobs.length;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.refreshJobs,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          children: [
            // Header
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryBrown,
                  backgroundImage: hasPhoto ? NetworkImage(user.photoUrl!) : null,
                  child: !hasPhoto
                      ? Text(user?.initials ?? 'W', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Worker Portal', style: TextStyle(color: AppColors.caramel, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        'Good day, ${user?.name ?? "Worker"}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star_rounded, size: 16, color: AppColors.caramel),
                      const SizedBox(width: 4),
                      Text('${(user?.rating ?? 5.0).toStringAsFixed(1)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Dashboard Summary Grid
            const Text('Dashboard', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                _dashCard(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Total Earned',
                  value: '₱${earnings.toStringAsFixed(0)}',
                  color: AppColors.successOlive,
                ),
                const SizedBox(width: 10),
                _dashCard(
                  icon: Icons.work_history_rounded,
                  label: 'Active Jobs',
                  value: '$activeCount',
                  color: AppColors.infoTeal,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _dashCard(
                  icon: Icons.hourglass_top_rounded,
                  label: 'Applications',
                  value: '$appliedCount',
                  color: AppColors.caramel,
                ),
                const SizedBox(width: 10),
                _dashCard(
                  icon: Icons.check_circle_rounded,
                  label: 'Completed',
                  value: '$completedCount',
                  color: AppColors.primaryBrown,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Quick Find Jobs Banner
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.onFindJobs,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primaryBrown, AppColors.caramel],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withAlpha(45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.search_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$openCount Open Jobs Available',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const Text(
                            'Tap here to browse and apply nearby',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // My Work List Header & Filters
            Text('My Work & Applications (${filtered.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Active', 'Applied', 'Completed'].map((tab) {
                  final selected = _statusFilter == tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: selected,
                      selectedColor: AppColors.primaryBrown,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.cocoaText,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) => setState(() => _statusFilter = tab),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),

            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.work_outline_rounded, size: 42, color: AppColors.placeholderBrown),
                    const SizedBox(height: 10),
                    Text(
                      myJobs.isEmpty
                          ? 'No applications or active jobs yet.\nTap the banner above to find work!'
                          : 'No jobs under "$_statusFilter".',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.mutedBrown),
                    ),
                  ],
                ),
              )
            else
              ...List.generate(filtered.length, (i) {
                final job = filtered[i];
                final stColor = AppColors.statusColor(job.status);
                final catColor = AppColors.categoryColor(job.category);
                final statusLabel = job.status == 'Open' ? 'Waiting Approval' : job.status;

                return AnimatedEntrance(
                  delayMs: i * 35,
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(context, kapwaRoute(JobDetailsScreen(job: job))),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(color: catColor.withAlpha(28), borderRadius: BorderRadius.circular(12)),
                              child: Icon(HomeJobsScreen.categoryIcon(job.category), color: catColor),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    job.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: stColor.withAlpha(28), borderRadius: BorderRadius.circular(10)),
                                        child: Text(
                                          statusLabel,
                                          style: TextStyle(color: stColor, fontSize: 11, fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Client: ${job.posterName}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '₱${job.budget.toStringAsFixed(0)}',
                              style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _dashCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withAlpha(28),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                  Text(label, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12), overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}