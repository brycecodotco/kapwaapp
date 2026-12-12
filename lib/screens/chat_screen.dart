import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../models/kapwa_models.dart';
import '../providers/app_provider.dart';
import '../widgets/kapwa_animations.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final chatJobs = app.chatJobs;

    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: chatJobs.isEmpty
          ? const Center(
              child: Text('No active job chats yet.\nApply or book a worker to start chatting!',
                  textAlign: TextAlign.center, style: TextStyle(color: AppColors.mutedBrown)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chatJobs.length,
              itemBuilder: (_, i) {
                final job = chatJobs[i];
                return Card(
                  color: AppColors.surface,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const CircleAvatar(backgroundColor: AppColors.primaryBrown, child: Icon(Icons.chat_rounded, color: Colors.white)),
                    title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${job.assignedWorkerName ?? job.posterName} • ${job.status}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(context, kapwaRoute(JobChatDetailScreen(job: job))),
                  ),
                );
              },
            ),
    );
  }
}

class JobChatDetailScreen extends StatefulWidget {
  final JobPost job;
  const JobChatDetailScreen({super.key, required this.job});

  @override
  State<JobChatDetailScreen> createState() => _JobChatDetailScreenState();
}

class _JobChatDetailScreenState extends State<JobChatDetailScreen> {
  final _msgCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final uid = app.currentUser?.id ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(widget.job.title)),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceTan,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(
              'Booking: ${widget.job.title} • ₱${widget.job.budget.toStringAsFixed(0)} • ${widget.job.schedule}',
              style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: app.jobChatStream(widget.job.id),
              builder: (_, snapshot) {
                final raw = snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
                if (raw == null) {
                  return const Center(child: Text('Say hello to coordinate details!', style: TextStyle(color: AppColors.mutedBrown)));
                }
                final entries = raw.entries.toList()
                  ..sort((a, b) => (a.value['ts'] ?? 0).compareTo(b.value['ts'] ?? 0));

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: entries.length,
                  itemBuilder: (_, i) {
                    final m = Map<dynamic, dynamic>.from(entries[i].value);
                    final isMe = m['senderId'] == uid;
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isMe ? AppColors.primaryBrown : AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: isMe ? AppColors.primaryBrown : AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(m['text'] ?? '', style: TextStyle(color: isMe ? Colors.white : AppColors.cocoaText)),
                            const SizedBox(height: 2),
                            Text(m['time'] ?? '', style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : AppColors.mutedBrown)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _msgCtrl, decoration: const InputDecoration(hintText: 'Type a message...'))),
                const SizedBox(width: 8),
                IconButton.filled(
                  style: IconButton.styleFrom(backgroundColor: AppColors.primaryBrown),
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: () async {
                    if (_msgCtrl.text.trim().isEmpty) return;
                    final ok = await app.sendJobMessage(widget.job.id, _msgCtrl.text.trim());
                    if (!context.mounted) return;
                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('No internet connection. Message failed.')),
                      );
                    } else {
                      _msgCtrl.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}