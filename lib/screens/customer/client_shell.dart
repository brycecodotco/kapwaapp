import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'client_jobs_screen.dart';
import '../shared/post_jobs_screen.dart';
import '../shared/chat_screen.dart';
import '../shared/profile_screen.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({super.key});

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      ClientJobsScreen(),
      PostJobScreen(onPosted: () => setState(() => _index = 0)),
      const ChatScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(duration: const Duration(milliseconds: 220), child: screens[_index]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        selectedItemColor: AppColors.primaryBrown,
        unselectedItemColor: AppColors.mutedBrown,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined), label: 'My Jobs'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Post Job'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Chats'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Me'),
        ],
      ),
    );
  }
}