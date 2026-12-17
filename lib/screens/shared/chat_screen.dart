import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';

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
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.lock_clock_outlined, size: 46, color: AppColors.placeholderBrown),
                    SizedBox(height: 10),
                    Text(
                      'No approved job chats yet.\nChats open once a worker is approved by the client.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.mutedBrown),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chatJobs.length,
              itemBuilder: (_, i) {
                final job = chatJobs[i];
                final stColor = AppColors.statusColor(job.status);
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.primaryBrown,
                      child: Icon(Icons.chat_rounded, color: Colors.white, size: 20),
                    ),
                    title: Text(job.title, style: const TextStyle(fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${job.assignedWorkerName ?? job.posterName} • ${job.status}',
                      style: TextStyle(color: stColor, fontSize: 12, fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right, color: AppColors.mutedBrown),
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
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final uid = app.currentUser?.id ?? '';
    final liveJob = app.jobs.firstWhere((j) => j.id == widget.job.id, orElse: () => widget.job);
    final isApproved = liveJob.status != 'Open' &&
        liveJob.status != 'Removed' &&
        (liveJob.customerId == uid || liveJob.assignedWorkerId == uid);
    final maxBubbleWidth = MediaQuery.of(context).size.width * 0.74;

    return Scaffold(
      appBar: AppBar(title: Text(liveJob.title)),
      body: SafeArea(
        child: !isApproved
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 48, color: AppColors.caramel),
                      SizedBox(height: 12),
                      Text(
                        'Chat Locked',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Chat only opens once the worker has been approved for this job.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.mutedBrown),
                      ),
                    ],
                  ),
                ),
              )
            : Column(
                children: [
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceTan,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'Booking: ${liveJob.title} • ₱${liveJob.budget.toStringAsFixed(0)} • ${liveJob.schedule}',
                      style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<DatabaseEvent>(
                      stream: app.jobChatStream(liveJob.id),
                      builder: (_, snapshot) {
                        final raw = snapshot.data?.snapshot.value as Map<dynamic, dynamic>?;
                        if (raw == null) {
                          return const Center(
                            child: Text('Say hello to coordinate details!', style: TextStyle(color: AppColors.mutedBrown)),
                          );
                        }
                        final entries = raw.entries.toList()
                          ..sort((a, b) => (a.value['ts'] ?? 0).compareTo(b.value['ts'] ?? 0));

                        return ListView.builder(
                          padding: const EdgeInsets.all(14),
                          itemCount: entries.length,
                          itemBuilder: (_, i) {
                            final m = Map<dynamic, dynamic>.from(entries[i].value);
                            final isMe = m['senderId'] == uid;
                            return Align(
                              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: maxBubbleWidth),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isMe ? AppColors.primaryBrown : AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: isMe ? AppColors.primaryBrown : AppColors.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                                    children: [
                                      Text(m['text'] ?? '', style: TextStyle(color: isMe ? Colors.white : AppColors.cocoaText)),
                                      const SizedBox(height: 3),
                                      Text(
                                        m['time'] ?? '',
                                        style: TextStyle(fontSize: 10, color: isMe ? Colors.white70 : AppColors.mutedBrown),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(controller: _msgCtrl, decoration: const InputDecoration(hintText: 'Type a message...')),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          style: IconButton.styleFrom(backgroundColor: AppColors.primaryBrown, minimumSize: const Size(48, 48)),
                          icon: const Icon(Icons.send_rounded, color: Colors.white),
                          onPressed: () async {
                            if (_msgCtrl.text.trim().isEmpty) return;
                            final ok = await app.sendJobMessage(liveJob.id, _msgCtrl.text.trim());
                            if (!context.mounted) return;
                            if (!ok) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Unable to send message. Please check your internet connection.')),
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
      ),
    );
  }
}