import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';
import 'edit_profile_screen.dart';
import '../auth/login_screen.dart';
import 'user_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;
    if (user == null) return const SizedBox.shrink();

    final isWorker = user.role == 'worker';
    final workerJobs = app.jobHistoryForWorker(user.id);
    final completedCount = isWorker
        ? workerJobs.where((j) => j.status == 'Completed').length
        : app.clientMyJobs.where((j) => j.status == 'Completed').length;

    void openEdit() {
      Navigator.push(context, kapwaRoute(const EditProfileScreen()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            icon: const Icon(Icons.edit_outlined),
            onPressed: openEdit,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          children: [
            ProfileContentBody(
              name: user.name,
              initials: user.initials,
              email: user.email,
              phone: user.phone,
              bio: user.bio,
              photoUrl: user.photoUrl,
              address: user.address,
              role: user.role,
              hasBusiness: user.hasBusiness,
              businessName: user.businessName,
              businessServices: user.businessServices,
              businessHours: user.businessHours,
              businessExperience: user.businessExperience,
              rating: user.rating,
              completedJobs: completedCount,
              isVerified: user.isVerified,
              earnings: app.workerTotalEarnings(user.id),
              workerJobs: workerJobs,
              clientCategories: app.usualJobCategoriesForClient(user.id),
              reviews: app.reviewsForUser(user.id),
              onEditTap: openEdit,
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.errorBrick),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.logout_rounded, color: AppColors.errorBrick, size: 20),
                label: const Text(
                  'Log out',
                  style: TextStyle(color: AppColors.errorBrick, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                onPressed: () async {
                  await KapwaLoader.run(context, () => app.logout(), message: 'Logging out...');
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(context, kapwaRoute(const LoginScreen()), (_) => false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}