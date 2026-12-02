import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/kapwa_models.dart';
import '../providers/app_provider.dart';

class RatingScreen extends StatefulWidget {
  final JobPost job;
  const RatingScreen({super.key, required this.job});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _stars = 4;
  final Set<String> _selectedTags = {'On time', 'Thorough'};
  final _commentCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final tags = ['On time', 'Thorough', 'Friendly', 'Fair price'];
    final total = widget.job.budget + AppProvider.serviceFee;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              const CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.surface,
                child: Icon(Icons.check, color: AppColors.primaryTeal, size: 28),
              ),
              const SizedBox(height: 12),
              const Text('Job completed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              Text('₱${total.toStringAsFixed(0)} paid • ${widget.job.title}', style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 20),
              const CircleAvatar(radius: 30, backgroundColor: AppColors.primaryTeal, child: Text('MD', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18))),
              const SizedBox(height: 10),
              Text('How was ${widget.job.assignedWorkerName ?? "Mario D."}?', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    icon: Icon(Icons.star, size: 34, color: i < _stars ? AppColors.accentAmber : AppColors.border),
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
                    selectedColor: AppColors.primaryTeal.withAlpha(60),
                    onSelected: (v) => setState(() => v ? _selectedTags.add(t) : _selectedTags.remove(t)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _commentCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Very thorough and left the place spotless.'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black),
                  onPressed: () {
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
    );
  }
}