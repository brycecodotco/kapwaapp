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
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: () => PdfService().exportReport(app.totalPlatformIncome, app.transactions),
            ),
            IconButton(
              tooltip: 'Log out',
              icon: const Icon(Icons.logout_rounded),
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
              padding: const EdgeInsets.all(14),
              children: app.users.where((u) => u.role != 'admin').map((u) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${u.name} (${u.role})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text('${u.email} • ${u.status} • ${u.isVerified ? "Verified" : "Unverified"}',
                            style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => app.toggleVerifyUser(u),
                              child: Text(u.isVerified ? 'Unverify' : 'Verify'),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () => app.toggleSuspendUser(u),
                              child: Text(
                                u.status == 'Active' ? 'Suspend' : 'Activate',
                                style: TextStyle(color: u.status == 'Active' ? AppColors.errorBrick : AppColors.successOlive),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            ListView(
              padding: const EdgeInsets.all(14),
              children: app.jobs.where((j) => j.status != 'Removed').map((j) {
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(j.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('₱${j.budget.toStringAsFixed(0)} • ${j.status}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.errorBrick),
                      onPressed: () => app.removeJob(j),
                    ),
                  ),
                );
              }).toList(),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Platform Income', style: TextStyle(color: AppColors.mutedBrown, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(
                          '₱${app.totalPlatformIncome.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primaryBrown),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView(
                      children: app.transactions.map((t) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          title: Text(t.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            '${t.method} • Ref: ${t.transactionRef.isEmpty ? "N/A" : t.transactionRef}\nFee: ₱${t.serviceFee} | Comm: ₱${t.commission}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (t.proofUrl != null && t.proofUrl!.isNotEmpty)
                                IconButton(
                                  tooltip: 'View Receipt',
                                  icon: const Icon(Icons.receipt_outlined, color: AppColors.primaryBrown),
                                  onPressed: () => showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: Text('${t.method} Receipt'),
                                      content: Image.network(t.proofUrl!, fit: BoxFit.contain),
                                      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
                                    ),
                                  ),
                                ),
                              Chip(label: Text(t.status)),
                            ],
                          ),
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