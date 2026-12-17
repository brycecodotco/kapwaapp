import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';
import 'job_details_screen.dart';

class HomeJobsScreen extends StatelessWidget {
  const HomeJobsScreen({super.key});

  static IconData categoryIcon(String cat) {
    switch (cat) {
      case 'Cleaning':
        return Icons.cleaning_services_rounded;
      case 'Repairs':
        return Icons.handyman_rounded;
      case 'Delivery':
        return Icons.local_shipping_rounded;
      default:
        return Icons.school_rounded;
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
    final hasPhoto = user?.photoUrl != null && user!.photoUrl!.isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 14),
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
                IconButton(
                  tooltip: 'Saved Jobs',
                  icon: Icon(
                    app.showSavedOnly ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: app.showSavedOnly ? AppColors.errorBrick : AppColors.primaryBrown,
                  ),
                  onPressed: app.toggleShowSavedOnly,
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              onChanged: app.setSearch,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search jobs by title, category, or place...',
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterDropdown(
                    icon: Icons.location_on_outlined,
                    value: currentLoc,
                    items: locations,
                    onChanged: (v) {
                      if (v != null) app.setLocationFilter(v);
                    },
                  ),
                  const SizedBox(width: 8),
                  _filterDropdown(
                    icon: Icons.sort_rounded,
                    value: app.sortBy,
                    items: const ['Newest', 'Highest Pay', 'Lowest Pay'],
                    onChanged: (v) {
                      if (v != null) app.setSortBy(v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: categories.map((cat) {
                final selected = app.selectedCategory == cat;
                final catColor = AppColors.categoryColor(cat);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GestureDetector(
                      onTap: () => app.setCategory(cat),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            height: 54,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: selected ? catColor : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: selected ? catColor : AppColors.border),
                            ),
                            child: Icon(categoryIcon(cat), color: selected ? Colors.white : catColor),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            cat,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12, fontWeight: selected ? FontWeight.bold : FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  app.showSavedOnly ? 'Saved jobs (${list.length})' : 'Available jobs (${list.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    if (app.showSavedOnly) app.toggleShowSavedOnly();
                    app.setCategory('All');
                    app.setLocationFilter('All Locations');
                  },
                  child: const Text('Reset filters', style: TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.w600)),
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
                          Icon(Icons.work_off_outlined, size: 42, color: AppColors.placeholderBrown),
                          SizedBox(height: 10),
                          Center(
                            child: Text(
                              'No open jobs match your filter.\nPull down to refresh.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: AppColors.mutedBrown),
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final job = list[i];
                          final catColor = AppColors.categoryColor(job.category);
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
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: catColor.withAlpha(28),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Icon(categoryIcon(job.category), color: catColor),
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
                                                const Icon(Icons.location_on_outlined, size: 14, color: AppColors.mutedBrown),
                                                const SizedBox(width: 3),
                                                Expanded(
                                                  child: Text(
                                                    '${job.location} • ${job.distance}',
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '₱${job.budget.toStringAsFixed(0)}',
                                            style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 16),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(job.duration, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 11)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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

  Widget _filterDropdown({
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          icon: Icon(icon, size: 17, color: AppColors.primaryBrown),
          items: items.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 13)))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}