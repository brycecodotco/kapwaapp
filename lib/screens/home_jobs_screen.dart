import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import '../widgets/kapwa_animations.dart';
import 'job_details_screen.dart';

class HomeJobsScreen extends StatelessWidget {
  const HomeJobsScreen({super.key});

  static IconData categoryIcon(String cat) {
    switch (cat) {
      case 'Cleaning': return Icons.cleaning_services_rounded;
      case 'Repairs': return Icons.handyman_rounded;
      case 'Delivery': return Icons.local_shipping_rounded;
      default: return Icons.school_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    final categories = ['Cleaning', 'Repairs', 'Delivery', 'Tutoring'];
    final list = app.workerOpenJobs;
    final locations = app.availableLocations;
    final currentLoc = locations.contains(app.locationFilter) ? app.locationFilter : 'All Locations';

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
                  backgroundColor: AppColors.primaryBrown,
                  child: Text(user?.initials ?? 'W', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Worker Portal', style: TextStyle(color: AppColors.caramel, fontSize: 12, fontWeight: FontWeight.bold)),
                    Text('Good day, ${user?.name ?? 'Worker'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Saved Jobs',
                  icon: Icon(app.showSavedOnly ? Icons.favorite : Icons.favorite_border,
                      color: app.showSavedOnly ? AppColors.errorBrick : AppColors.primaryBrown),
                  onPressed: app.toggleShowSavedOnly,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              onChanged: app.setSearch,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search jobs by title, category, or place...',
              ),
            ),
            const SizedBox(height: 10),
            // Adjustable Location & Sort filters (Not locked to user address!)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: currentLoc,
                        icon: const Icon(Icons.location_on_outlined, size: 18, color: AppColors.primaryBrown),
                        items: locations.map((l) => DropdownMenuItem(value: l, child: Text(l, style: const TextStyle(fontSize: 13)))).toList(),
                        onChanged: (v) {
                          if (v != null) app.setLocationFilter(v);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: app.sortBy,
                        icon: const Icon(Icons.sort_rounded, size: 18, color: AppColors.primaryBrown),
                        items: ['Newest', 'Highest Pay', 'Lowest Pay']
                            .map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13))))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) app.setSortBy(v);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: categories.map((cat) {
                final selected = app.selectedCategory == cat;
                return GestureDetector(
                  onTap: () => app.setCategory(cat),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 68,
                        height: 52,
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primaryBrown : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selected ? AppColors.primaryBrown : AppColors.border),
                        ),
                        child: Icon(categoryIcon(cat), color: selected ? Colors.white : AppColors.primaryBrown),
                      ),
                      const SizedBox(height: 4),
                      Text(cat, style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(app.showSavedOnly ? 'Saved jobs' : 'Available jobs (${list.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                    if (app.showSavedOnly) app.toggleShowSavedOnly();
                    app.setCategory('All');
                    app.setLocationFilter('All Locations');
                  },
                  child: const Text('Reset filters', style: TextStyle(color: AppColors.primaryBrown)),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: app.refreshJobs,
                child: list.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 60),
                          Center(child: Text('No open jobs match your filter.\nPull down to refresh.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.mutedBrown))),
                        ],
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final job = list[i];
                          return AnimatedEntrance(
                            delayMs: i * 40,
                            child: Card(
                              color: AppColors.surface,
                              margin: const EdgeInsets.only(bottom: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                leading: Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(color: AppColors.surfaceTan, borderRadius: BorderRadius.circular(12)),
                                  child: Icon(categoryIcon(job.category), color: AppColors.primaryBrown),
                                ),
                                title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Row(
                                  children: [
                                    const Icon(Icons.location_on_outlined, size: 14, color: AppColors.mutedBrown),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text('${job.location} • ${job.distance}',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('₱${job.budget.toStringAsFixed(0)}',
                                        style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 16)),
                                    Text(job.duration, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 11)),
                                  ],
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