import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';

class UserProfileScreen extends StatelessWidget {
  final String userId;
  final String fallbackName;
  final String? forceRole;

  const UserProfileScreen({
    super.key,
    required this.userId,
    this.fallbackName = 'Kapwa User',
    this.forceRole,
  });

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.findUserById(userId);
    final role = forceRole ?? user?.role ?? 'worker';
    final isWorker = role == 'worker';
    final userReviews = app.reviewsForUser(userId);
    final workerJobs = app.jobHistoryForWorker(userId);
    final clientCategories = app.usualJobCategoriesForClient(userId);
    final earnings = app.workerTotalEarnings(userId);

    return Scaffold(
      appBar: AppBar(
        title: Text(isWorker ? 'Worker Profile' : 'Client Profile', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: ProfileContentBody(
          name: user?.name ?? fallbackName,
          initials: user?.initials ?? (fallbackName.isNotEmpty ? fallbackName[0] : 'K'),
          email: user?.email ?? '',
          phone: user?.phone ?? '',
          bio: user?.bio ?? '',
          photoUrl: user?.photoUrl,
          address: user?.address ?? 'Philippines',
          role: role,
          hasBusiness: user?.hasBusiness ?? false,
          businessName: user?.businessName ?? '',
          businessServices: user?.businessServices ?? '',
          businessHours: user?.businessHours ?? '',
          businessExperience: user?.businessExperience ?? '',
          rating: user?.rating ?? 5.0,
          completedJobs: isWorker
              ? workerJobs.where((j) => j.status == 'Completed').length
              : (user?.completedJobs ?? 0),
          isVerified: user?.isVerified ?? true,
          earnings: earnings,
          workerJobs: workerJobs,
          clientCategories: clientCategories,
          reviews: userReviews,
        ),
      ),
    );
  }
}

class ProfileContentBody extends StatelessWidget {
  final String name;
  final String initials;
  final String email;
  final String phone;
  final String bio;
  final String? photoUrl;
  final String address;
  final String role;
  final bool hasBusiness;
  final String businessName;
  final String businessServices;
  final String businessHours;
  final String businessExperience;
  final double rating;
  final int completedJobs;
  final bool isVerified;
  final double earnings;
  final List<JobPost> workerJobs;
  final Map<String, int> clientCategories;
  final List<ReviewItem> reviews;
  final VoidCallback? onEditTap;

  const ProfileContentBody({
    super.key,
    required this.name,
    required this.initials,
    this.email = '',
    this.phone = '',
    this.bio = '',
    this.photoUrl,
    required this.address,
    required this.role,
    this.hasBusiness = false,
    this.businessName = '',
    this.businessServices = '',
    this.businessHours = '',
    this.businessExperience = '',
    required this.rating,
    required this.completedJobs,
    required this.isVerified,
    required this.earnings,
    required this.workerJobs,
    required this.clientCategories,
    required this.reviews,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final isWorker = role == 'worker';
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Card
        Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    height: 68,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primaryBrown, AppColors.caramel],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                  if (onEditTap != null)
                    Positioned(
                      top: 10,
                      right: 12,
                      child: InkWell(
                        onTap: onEditTap,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withAlpha(235),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.edit_outlined, size: 14, color: AppColors.primaryBrown),
                              SizedBox(width: 4),
                              Text('Edit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBrown)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: -38,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                      child: CircleAvatar(
                        radius: 40,
                        backgroundColor: AppColors.primaryBrown,
                        backgroundImage: hasPhoto ? NetworkImage(photoUrl!) : null,
                        child: !hasPhoto
                            ? Text(
                                initials,
                                style: const TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 46),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                child: Column(
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.verified_rounded, color: AppColors.successOlive, size: 19),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceTan,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isWorker ? 'Worker' : 'Client',
                        style: const TextStyle(color: AppColors.primaryBrown, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (bio.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        bio,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.cocoaText, fontSize: 13, height: 1.4),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Stats Row
        Row(
          children: [
            _statCard(Icons.star_rounded, 'Rating', rating.toStringAsFixed(1), AppColors.caramel),
            const SizedBox(width: 10),
            _statCard(Icons.check_circle_outline_rounded, 'Completed', '$completedJobs', AppColors.successOlive),
            if (isWorker) ...[
              const SizedBox(width: 10),
              _statCard(Icons.account_balance_wallet_outlined, 'Earned', '₱${earnings.toStringAsFixed(0)}', AppColors.primaryBrown),
            ],
          ],
        ),
        const SizedBox(height: 18),

        // Account Details Card
        const Text('Account Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              _detailRow(Icons.location_on_outlined, 'Address', address),
              if (phone.isNotEmpty) ...[
                const Divider(color: AppColors.border, height: 12),
                _detailRow(Icons.phone_outlined, 'Phone', phone),
              ],
              if (email.isNotEmpty) ...[
                const Divider(color: AppColors.border, height: 12),
                _detailRow(Icons.mail_outline, 'Email', email),
              ],
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Worker: Small Business Card (if registered)
        if (isWorker && hasBusiness && businessName.isNotEmpty) ...[
          const Text('Small Business', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppColors.surfaceTan, borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.storefront_rounded, color: AppColors.primaryBrown, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(businessName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
                ),
                if (businessServices.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _detailRow(Icons.handyman_outlined, 'Services', businessServices),
                ],
                if (businessHours.isNotEmpty) ...[
                  const Divider(color: AppColors.border, height: 12),
                  _detailRow(Icons.schedule_rounded, 'Hours', businessHours),
                ],
                if (businessExperience.isNotEmpty) ...[
                  const Divider(color: AppColors.border, height: 12),
                  _detailRow(Icons.workspace_premium_outlined, 'Experience', businessExperience),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
        ],

        // Client: Usual Job Types
        if (!isWorker) ...[
          const Text('Usual Job Types', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (clientCategories.isEmpty)
            _emptyBox(Icons.category_outlined, 'No job categories posted yet')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: clientCategories.entries.map((e) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '${e.key} • ${e.value}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.primaryBrown),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 22),
        ],

        // Worker: Job History
        if (isWorker) ...[
          const Text('Job History', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          if (workerJobs.isEmpty)
            _emptyBox(Icons.work_history_outlined, 'No job history yet')
          else
            ...workerJobs.map((j) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    title: Text(j.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        '${j.category} • ${j.posterName} • ${j.status}',
                        style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12),
                      ),
                    ),
                    trailing: Text(
                      '₱${j.budget.toStringAsFixed(0)}',
                      style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ),
                )),
          const SizedBox(height: 22),
        ],

        // Reviews Section
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Reviews', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text('${reviews.length} total', style: const TextStyle(color: AppColors.mutedBrown, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 10),
        if (reviews.isEmpty)
          _emptyBox(Icons.rate_review_outlined, 'No reviews yet')
        else
          ...reviews.map((r) => Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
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
                          radius: 14,
                          backgroundColor: AppColors.surfaceTan,
                          child: Text(
                            r.fromUserName.isNotEmpty ? r.fromUserName[0].toUpperCase() : 'K',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryBrown),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(r.fromUserName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        ),
                        Row(
                          children: List.generate(
                            5,
                            (i) => Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: i < r.stars ? AppColors.caramel : AppColors.border,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(r.jobTitle, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
                    if (r.tags.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: r.tags
                            .map((t) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceTan,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(t, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                                ))
                            .toList(),
                      ),
                    ],
                    if (r.comment.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(r.comment, style: const TextStyle(height: 1.4, fontSize: 13)),
                    ],
                  ],
                ),
              )),
      ],
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryBrown),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 13)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(IconData icon, String label, String value, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 22),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _emptyBox(IconData icon, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.mutedBrown, size: 28),
          const SizedBox(height: 8),
          Text(text, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 13)),
        ],
      ),
    );
  }
}