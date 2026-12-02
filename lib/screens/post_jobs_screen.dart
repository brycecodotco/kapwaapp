import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';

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
  String _schedule = 'Nov 8, 9 AM';
  String? _photoPath;

  @override
  Widget build(BuildContext context) {
    final categories = ['Cleaning', 'Repairs', 'Delivery', 'Tutoring'];

    return Scaffold(
      appBar: AppBar(title: const Text('Post a job'), backgroundColor: Colors.transparent),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Job title', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(hintText: 'Repaint garage door'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              const Text('Category', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                children: categories.map((c) {
                  return ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    selectedColor: AppColors.primaryTeal.withAlpha(70),
                    onSelected: (_) => setState(() => _category = c),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              const Text('Description', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'Sand and repaint a single garage door. Paint is provided.'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              const Text('Location', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _locCtrl,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined)),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time),
                      label: Text(_schedule),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2027),
                        );
                        if (date != null) setState(() => _schedule = '${date.month}/${date.day}, 9 AM');
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _budgetCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(prefixText: '₱ ', labelText: 'Budget'),
                      validator: (v) => (double.tryParse(v ?? '') == null) ? 'Invalid' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(_photoPath == null ? 'Add a photo' : 'Photo selected'),
                onPressed: () async {
                  final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (img != null) setState(() => _photoPath = img.path);
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentAmber, foregroundColor: Colors.black),
                  onPressed: () async {
  if (!_formKey.currentState!.validate()) return;
  await context.read<AppProvider>().addJob(
    title: _titleCtrl.text.trim(),
    category: _category,
    description: _descCtrl.text.trim(),
    location: _locCtrl.text.trim(),
    schedule: _schedule,
    budget: double.parse(_budgetCtrl.text),
    photoPath: _photoPath,
  );
  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job posted!')));
  widget.onPosted();
},
                  child: const Text('Post job', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}