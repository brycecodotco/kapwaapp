// lib/screens/admin_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import '../services/pdf_service.dart';
import 'login_screen.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    // NF-002 Security Check
    if (app.currentUser?.role != 'admin') {
      return const Scaffold(body: Center(child: Text('Access Denied')));
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          backgroundColor: AppColors.surface,
          actions: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: () => PdfService().exportReport(app.totalPlatformIncome, app.transactions),
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                app.logout();
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              },
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Users'), Tab(text: 'Jobs'), Tab(text: 'Income')]),
        ),
        body: TabBarView(
          children: [
            ListView(
              children: app.users.where((u) => u.role != 'admin').map((u) {
                return ListTile(
                  title: Text(u.name),
                  subtitle: Text('${u.email} • ${u.status}'),
                  trailing: TextButton(
                    onPressed: () => app.toggleSuspendUser(u),
                    child: Text(u.status == 'Active' ? 'Suspend' : 'Activate'),
                  ),
                );
              }).toList(),
            ),
            ListView(
              children: app.jobs.where((j) => j.status != 'Removed').map((j) {
                return ListTile(
                  title: Text(j.title),
                  subtitle: Text('₱${j.budget} • ${j.status}'),
                  trailing: IconButton(icon: const Icon(Icons.delete, color: AppColors.errorRed), onPressed: () => app.removeJob(j)),
                );
              }).toList(),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Platform Income: ₱${app.totalPlatformIncome.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryTeal)),
                  const SizedBox(height: 12),
                  ...app.transactions.map((t) => ListTile(
                        title: Text(t.jobTitle),
                        subtitle: Text('Service Fee: ₱${t.serviceFee} | Comm: ₱${t.commission}'),
                        trailing: Text(t.status),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}