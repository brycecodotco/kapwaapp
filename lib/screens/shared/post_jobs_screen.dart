import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/error_messages.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';

class PostJobScreen extends StatefulWidget {
  final VoidCallback onPosted;
  const PostJobScreen({super.key, required this.onPosted});

  @override
  State<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends State<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locCtrl = TextEditingController(text: 'Buhangin, Davao City');
  final _budgetCtrl = TextEditingController(text: '800');
  String _category = 'Repairs';
  String _schedule = 'Nov 8, 9:00 AM';
  String? _photoPath;
  Uint8List? _photoBytes;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _locCtrl.dispose();
    _budgetCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickJobPhoto() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (img == null) return;
    final bytes = await img.readAsBytes();
    if (!mounted) return;
    setState(() {
      _photoPath = img.path;
      _photoBytes = bytes;
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Cleaning', 'Repairs', 'Delivery', 'Tutoring'];

    return Scaffold(
      appBar: AppBar(title: const Text('Post a job')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Job title', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(hintText: 'e.g., Repaint garage door'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter a job title.' : null,
                ),
                const SizedBox(height: 16),
                const Text('Category', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: categories.map((c) {
                    final selected = _category == c;
                    final catColor = AppColors.categoryColor(c);
                    return ChoiceChip(
                      label: Text(c),
                      selected: selected,
                      selectedColor: catColor,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.cocoaText, fontWeight: FontWeight.w600),
                      onSelected: (_) => setState(() => _category = c),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text('Description', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Describe the task, materials provided, etc.'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please describe what needs to be done.' : null,
                ),
                const SizedBox(height: 16),
                const Text('Location', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _locCtrl,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined), hintText: 'Barangay, City'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter the job location.' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(backgroundColor: AppColors.surface),
                          icon: const Icon(Icons.schedule_rounded, size: 18),
                          label: Text(_schedule, overflow: TextOverflow.ellipsis),
                          onPressed: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime.now(),
                              lastDate: DateTime(2028),
                            );
                            if (date != null) setState(() => _schedule = '${date.month}/${date.day}, 9:00 AM');
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _budgetCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(prefixText: '₱ ', labelText: 'Budget'),
                        validator: (v) {
                          final amt = double.tryParse(v ?? '');
                          if (amt == null || amt <= 0) return 'Enter a valid amount.';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _pickJobPhoto,
                  child: Container(
                    width: double.infinity,
                    height: _photoBytes != null ? 150 : 54,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: _photoBytes != null
                        ? Image.memory(_photoBytes!, fit: BoxFit.cover)
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined, color: AppColors.primaryBrown),
                              SizedBox(width: 8),
                              Text('Add a photo (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.goldenTan, foregroundColor: AppColors.cocoaText),
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      try {
                        final err = await KapwaLoader.run(
                          context,
                          () => context.read<AppProvider>().addJob(
                                title: _titleCtrl.text.trim(),
                                category: _category,
                                description: _descCtrl.text.trim(),
                                location: _locCtrl.text.trim(),
                                schedule: _schedule,
                                budget: double.parse(_budgetCtrl.text),
                                photoPath: _photoPath,
                              ),
                          message: 'Posting job...',
                        );
                        if (!mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        _titleCtrl.clear();
                        _descCtrl.clear();
                        setState(() {
                          _photoPath = null;
                          _photoBytes = null;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job posted!')));
                        widget.onPosted();
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(FriendlyErrors.fromException(e))));
                      }
                    },
                    child: const Text('Post job', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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