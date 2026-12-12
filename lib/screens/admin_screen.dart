import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import '../services/pdf_service.dart';
import '../widgets/kapwa_animations.dart';
import 'login_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    if (app.currentUser?.role != 'admin') {
      return const Scaffold(body: Center(child: Text('Access Denied')));
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kapwa Admin Portal'),
          actions: [
            IconButton(
              tooltip: 'Export PDF',
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () => PdfService().exportReport(app.totalPlatformIncome, app.transactions),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () async {
                await app.logout();
                if (!context.mounted) return;
                Navigator.pushReplacement(context, kapwaRoute(const LoginScreen()));
              },
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.primaryBrown,
            indicatorColor: AppColors.primaryBrown,
            tabs: [Tab(text: 'Users'), Tab(text: 'Jobs'), Tab(text: 'Income')],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(12),
              children: app.users.where((u) => u.role != 'admin').map((u) {
                return Card(
                  color: AppColors.surface,
                  child: ListTile(
                    title: Text('${u.name} (${u.role})'),
                    subtitle: Text('${u.email} • ${u.status} • ${u.isVerified ? "Verified" : "Unverified"}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () => app.toggleVerifyUser(u),
                          child: Text(u.isVerified ? 'Unverify' : 'Verify'),
                        ),
                        TextButton(
                          onPressed: () => app.toggleSuspendUser(u),
                          child: Text(
                            u.status == 'Active' ? 'Suspend' : 'Activate',
                            style: TextStyle(color: u.status == 'Active' ? AppColors.errorBrick : AppColors.successOlive),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            ListView(
              padding: const EdgeInsets.all(12),
              children: app.jobs.where((j) => j.status != 'Removed').map((j) {
                return Card(
                  color: AppColors.surface,
                  child: ListTile(
                    title: Text(j.title),
                    subtitle: Text('₱${j.budget} • ${j.status}'),
                    trailing: IconButton(icon: const Icon(Icons.delete, color: AppColors.errorBrick), onPressed: () => app.removeJob(j)),
                  ),
                );
              }).toList(),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Platform Income: ₱${app.totalPlatformIncome.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryBrown)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      children: app.transactions.map((t) => Card(
                        color: AppColors.surface,
                        child: ListTile(
                          title: Text(t.jobTitle),
                          subtitle: Text('Service Fee: ₱${t.serviceFee} | Comm: ₱${t.commission}'),
                          trailing: Chip(label: Text(t.status)),
                        ),
                      )).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
