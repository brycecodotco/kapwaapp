// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final user = app.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Me'), backgroundColor: Colors.transparent),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(radius: 36, backgroundColor: AppColors.primaryTeal, child: Text(user?.initials ?? 'U', style: const TextStyle(fontSize: 24, color: Colors.black))),
            const SizedBox(height: 12),
            Text(user?.name ?? 'User', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('${user?.role.toUpperCase()} • ${user?.address}', style: const TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Simulate Offline Mode (Test NF-005)'),
              value: app.simulateOffline,
              onChanged: (v) => app.setOfflineMode(v),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  app.logout();
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                },
                child: const Text('Log out', style: TextStyle(color: AppColors.errorRed)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}