import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'admin/admin_screen.dart';
import 'customer/client_shell.dart';
import 'worker/worker_shell.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AppProvider>().currentUser?.role;
    if (role == 'admin') return const AdminScreen();
    if (role == 'customer') return const ClientShell();
    return const WorkerShell();
  }
}