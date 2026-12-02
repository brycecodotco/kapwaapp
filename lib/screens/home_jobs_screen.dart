import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import 'job_details_screen.dart';

class HomeJobsScreen extends StatelessWidget {
  const HomeJobsScreen({super.key});

  IconData _catIcon(String cat) {
    switch (cat) {
      case 'Cleaning': return Icons.auto_awesome;
      case 'Repairs': return Icons.build_outlined;
      case 'Delivery': return Icons.local_shipping_outlined;
      default: return Icons.menu_book_outlined;
    }
  }

  Color _catColor(String cat) {
    switch (cat) {
      case 'Cleaning': return AppColors.primaryTeal;
      case 'Repairs': return AppColors.accentAmber;
      case 'Delivery': return AppColors.errorRed;
      default: return Colors.indigoAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final categories = ['Cleaning', 'Repairs', 'Delivery', 'Tutoring'];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primaryTeal,
                  child: Text(user?.initials ?? 'MD', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Good morning', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    Text(user?.name ?? 'Mario', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.notifications_none),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No new notifications')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: app.setSearch,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search jobs near you',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: categories.map((cat) {
                final selected = app.selectedCategory == cat;
                final color = _catColor(cat);
                return GestureDetector(
                  onTap: () => app.setCategory(cat),
                  child: Column(
                    children: [
                      Container(
                        width: 66,
                        height: 54,
                        decoration: BoxDecoration(
                          color: selected ? color.withAlpha(60) : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selected ? color : AppColors.border),
                        ),
                        child: Icon(_catIcon(cat), color: color),
                      ),
                      const SizedBox(height: 6),
                      Text(cat, style: TextStyle(fontSize: 12, color: selected ? Colors.white : AppColors.textMuted)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Jobs near you', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => app.setCategory('All'),
                  child: const Text('See all', style: TextStyle(color: AppColors.primaryTeal)),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: app.filteredJobs.length,
                itemBuilder: (context, i) {
                  final job = app.filteredJobs[i];
                  final color = _catColor(job.category);
                  return Card(
                    color: AppColors.surface,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: AppColors.border),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color.withAlpha(40),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(_catIcon(job.category), color: color),
                      ),
                      title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('📍 ${job.location.split(',').first} • ${job.distance}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('₱${job.budget.toStringAsFixed(0)}',
                              style: const TextStyle(color: AppColors.primaryTeal, fontWeight: FontWeight.bold, fontSize: 15)),
                          Text(job.duration, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                        ],
                      ),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => JobDetailsScreen(job: job)),
                      ),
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