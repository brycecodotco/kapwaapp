import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';

class RatingScreen extends StatefulWidget {
  final JobPost job;
  const RatingScreen({super.key, required this.job});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _stars = 5;
  final Set<String> _selectedTags = {'On time', 'Thorough'};
  final _commentCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppProvider>();
    final isCustomer = app.currentUser?.role == 'customer';
    final targetName = isCustomer ? (widget.job.assignedWorkerName ?? 'Worker') : widget.job.posterName;
    final tags = ['On time', 'Thorough', 'Friendly', 'Fair price'];
    final total = widget.job.budget + AppProvider.serviceFee;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: AnimatedEntrance(
            child: Column(
              children: [
                const SizedBox(height: 16),
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.surfaceTan,
                  child: Icon(Icons.check_rounded, color: AppColors.successOlive, size: 30),
                ),
                const SizedBox(height: 12),
                const Text('Job completed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text('₱${total.toStringAsFixed(0)} paid • ${widget.job.title}', style: const TextStyle(color: AppColors.mutedBrown)),
                const SizedBox(height: 20),
                CircleAvatar(
                  radius: 30,
                  backgroundColor: AppColors.primaryBrown,
                  child: Text(targetName.isNotEmpty ? targetName[0] : 'K', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 10),
                Text('How was $targetName?', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return IconButton(
                      icon: AnimatedScale(
                        scale: i < _stars ? 1.15 : 1.0,
                        duration: const Duration(milliseconds: 150),
                        child: Icon(Icons.star_rounded, size: 36, color: i < _stars ? AppColors.caramel : AppColors.border),
                      ),
                      onPressed: () => setState(() => _stars = i + 1),
                    );
                  }),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: tags.map((t) {
                    final active = _selectedTags.contains(t);
                    return FilterChip(
                      label: Text(t),
                      selected: active,
                      selectedColor: AppColors.goldenTan,
                      onSelected: (v) => setState(() => v ? _selectedTags.add(t) : _selectedTags.remove(t)),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _commentCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Write a short review...'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.goldenTan, foregroundColor: AppColors.cocoaText),
                    onPressed: () async {
                      await KapwaLoader.run(
                        context,
                        () => app.submitReview(
                          job: widget.job,
                          stars: _stars,
                          tags: _selectedTags.toList(),
                          comment: _commentCtrl.text.trim(),
                        ),
                        message: 'Submitting review...',
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Submitted $_stars-star review!')));
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                    child: const Text('Submit review', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}