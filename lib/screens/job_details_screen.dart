import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../models/kapwa_models.dart';
import '../providers/app_provider.dart';
import 'payment_screen.dart';
import 'rating_screen.dart';

class JobDetailsScreen extends StatelessWidget {
  final JobPost job;
  const JobDetailsScreen({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final isSaved = app.savedJobIds.contains(job.id);
    final isCustomer = app.currentUser?.role == 'customer';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job details'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            icon: Icon(isSaved ? Icons.favorite : Icons.favorite_border, color: isSaved ? Colors.redAccent : null),
            onPressed: () => app.toggleSaveJob(job.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 110,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Chip(label: Text(job.category), backgroundColor: AppColors.primaryTeal.withAlpha(40)),
                  const Icon(Icons.auto_awesome, color: AppColors.primaryTeal, size: 32),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(job.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('₱${job.budget.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.primaryTeal, fontSize: 20, fontWeight: FontWeight.bold)),
                const Text('  fixed price', style: TextStyle(color: AppColors.textMuted)),
                const Spacer(),
                Chip(label: Text(job.status)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  CircleAvatar(backgroundColor: AppColors.primaryTeal, child: Text(job.posterInitials)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(job.posterName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('★★★★★ ${job.posterRating} • ${job.posterCompletedJobs} jobs',
                          style: const TextStyle(color: AppColors.accentAmber, fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primaryTeal),
                    ),
                    child: const Text('Verified', style: TextStyle(color: AppColors.primaryTeal, fontSize: 12)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined, color: AppColors.textMuted),
              title: Text(job.location),
              trailing: Text(job.distance, style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time, color: AppColors.textMuted),
              title: Text(job.schedule),
              trailing: Text('About ${job.duration}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            const Divider(color: AppColors.border),
            const SizedBox(height: 8),
            Text(job.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 16),
            Text('${job.applicants.length} applicants (${job.applicants.join(", ")})',
                style: const TextStyle(color: AppColors.textMuted)),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: _buildActionButton(context, app, isCustomer),
      ),
    );
  }

  Widget _buildActionButton(BuildContext context, AppProvider app, bool isCustomer) {
    if (job.status == 'Completed') {
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RatingScreen(job: job))),
        child: const Text('Rate & Review', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }
    if (isCustomer) {
      if (job.status == 'Open') {
        return ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
          onPressed: () {
            app.bookWorker(job, 'Mario D.');
            Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(job: job)));
          },
          child: const Text('Book Worker (Mario D.) & Pay', style: TextStyle(fontWeight: FontWeight.bold)),
        );
      }
      if (job.status == 'Accepted') {
        return ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(job: job))),
          child: const Text('Proceed to Payment', style: TextStyle(fontWeight: FontWeight.bold)),
        );
      }
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
        onPressed: () {
          app.confirmCompletion(job);
          Navigator.push(context, MaterialPageRoute(builder: (_) => RatingScreen(job: job)));
        },
        child: const Text('Confirm Completion & Release Pay', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    } else {
      if (job.status == 'In Progress') {
        return ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
          onPressed: () {
            app.markJobDone(job);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked as done! Waiting for customer confirmation.')));
          },
          child: const Text('Mark as Done', style: TextStyle(fontWeight: FontWeight.bold)),
        );
      }
      return ElevatedButton(
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryTeal, foregroundColor: Colors.black, minimumSize: const Size.fromHeight(50)),
        onPressed: () {
          app.applyToJob(job);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application sent!')));
        },
        child: const Text('Apply now', style: TextStyle(fontWeight: FontWeight.bold)),
      );
    }
  }
}