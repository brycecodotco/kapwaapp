import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';
import '../shared/home_jobs_screen.dart';
import '../shared/job_details_screen.dart';

class ClientJobsScreen extends StatefulWidget {
  const ClientJobsScreen({super.key});

  @override
  State<ClientJobsScreen> createState() => _ClientJobsScreenState();
}

class _ClientJobsScreenState extends State<ClientJobsScreen> {
  String _statusFilter = 'All';

  List<JobPost> _applyFilter(List<JobPost> all) {
    if (_statusFilter == 'All') return all;
    if (_statusFilter == 'Open') return all.where((j) => j.status == 'Open').toList();
    if (_statusFilter == 'Active') {
      return all
          .where((j) => j.status == 'Accepted' || j.status == 'In Progress' || j.status == 'Awaiting Confirmation')
          .toList();
    }
    return all.where((j) => j.status == 'Completed').toList();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final myJobs = app.clientMyJobs;
    final filtered = _applyFilter(myJobs);
    final hasPhoto = user?.photoUrl != null && user!.photoUrl!.isNotEmpty;

    final openCount = myJobs.where((j) => j.status == 'Open').length;
    final activeCount = myJobs
        .where((j) => j.status == 'Accepted' || j.status == 'In Progress' || j.status == 'Awaiting Confirmation')
        .length;
    final pendingApplicants = myJobs
        .where((j) => j.status == 'Open')
        .fold<int>(0, (sum, j) => sum + j.applicants.length);
    final totalSpent = myJobs
        .where((j) => j.status == 'In Progress' || j.status == 'Awaiting Confirmation' || j.status == 'Completed')
        .fold<double>(0.0, (sum, j) => sum + j.budget + AppProvider.serviceFee);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: app.refreshJobs,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryBrown,
                  backgroundImage: hasPhoto ? NetworkImage(user.photoUrl!) : null,
                  child: !hasPhoto
                      ? Text(user?.initials ?? 'C', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Client Portal', style: TextStyle(color: AppColors.caramel, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(
                        'Hello, ${user?.name ?? "Client"}',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Dashboard', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                _dashCard(icon: Icons.assignment_rounded, label: 'Total Posted', value: '${myJobs.length}', color: AppColors.primaryBrown),
                const SizedBox(width: 10),
                _dashCard(icon: Icons.people_alt_rounded, label: 'Applicants', value: '$pendingApplicants', color: AppColors.caramel),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _dashCard(icon: Icons.work_history_rounded, label: 'Active Jobs', value: '$activeCount', color: AppColors.infoTeal),
                const SizedBox(width: 10),
                _dashCard(icon: Icons.payments_rounded, label: 'Total Spent', value: '₱${totalSpent.toStringAsFixed(0)}', color: AppColors.successOlive),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Your Posted Jobs (${filtered.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                if (openCount > 0 && pendingApplicants > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.caramel.withAlpha(30), borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      '$pendingApplicants waiting review',
                      style: const TextStyle(color: AppColors.primaryBrown, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Open', 'Active', 'Completed'].map((tab) {
                  final selected = _statusFilter == tab;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(tab),
                      selected: selected,
                      selectedColor: AppColors.primaryBrown,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.cocoaText, fontWeight: FontWeight.w600),
                      onSelected: (_) => setState(() => _statusFilter = tab),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.assignment_outlined, size: 42, color: AppColors.placeholderBrown),
                    const SizedBox(height: 10),
                    Text(
                      myJobs.isEmpty
                          ? 'You have not posted any jobs yet.\nTap "Post Job" below to hire help!'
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
                final catColor = AppColors.categoryColor(job.category);
                final stColor = AppColors.statusColor(job.status);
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
                                  Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(color: stColor.withAlpha(28), borderRadius: BorderRadius.circular(10)),
                                        child: Text(job.status, style: TextStyle(color: stColor, fontSize: 11, fontWeight: FontWeight.w600)),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          job.assignedWorkerName != null
                                              ? 'Worker: ${job.assignedWorkerName}'
                                              : '${job.applicants.length} applicant(s)',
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
                            Text('₱${job.budget.toStringAsFixed(0)}',
                                style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 16)),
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

  Widget _dashCard({required IconData icon, required String label, required String value, required Color color}) {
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
              decoration: BoxDecoration(color: color.withAlpha(28), borderRadius: BorderRadius.circular(12)),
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