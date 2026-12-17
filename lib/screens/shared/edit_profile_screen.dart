import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/error_messages.dart';
import '../../providers/app_provider.dart';
import '../../services/psgc_service.dart';
import '../../widgets/kapwa_animations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _addressCtrl;

  // Small Business controllers (for Workers)
  bool _hasBusiness = false;
  late final TextEditingController _bizNameCtrl;
  late final TextEditingController _bizServicesCtrl;
  late final TextEditingController _bizHoursCtrl;
  late final TextEditingController _bizExpCtrl;

  final _psgc = PsgcService();
  XFile? _pickedImage;
  Uint8List? _previewBytes;

  bool _showPsgcPicker = false;
  List<PsgcUnit> _regions = [];
  List<PsgcUnit> _cities = [];
  List<PsgcUnit> _barangays = [];
  PsgcUnit? _selRegion, _selCity, _selBarangay;

  @override
  void initState() {
    super.initState();
    final user = context.read<AppProvider>().currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
    _addressCtrl = TextEditingController(text: user?.address ?? '');

    _hasBusiness = user?.hasBusiness ?? false;
    _bizNameCtrl = TextEditingController(text: user?.businessName ?? '');
    _bizServicesCtrl = TextEditingController(text: user?.businessServices ?? '');
    _bizHoursCtrl = TextEditingController(text: user?.businessHours ?? '');
    _bizExpCtrl = TextEditingController(text: user?.businessExperience ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _bioCtrl.dispose();
    _addressCtrl.dispose();
    _bizNameCtrl.dispose();
    _bizServicesCtrl.dispose();
    _bizHoursCtrl.dispose();
    _bizExpCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (img == null) return;
    final bytes = await img.readAsBytes();
    if (!mounted) return;
    setState(() {
      _pickedImage = img;
      _previewBytes = bytes;
    });
  }

  Future<void> _togglePsgcPicker() async {
    setState(() => _showPsgcPicker = !_showPsgcPicker);
    if (_showPsgcPicker && _regions.isEmpty) {
      try {
        final list = await KapwaLoader.run(context, () => _psgc.getRegions(), message: 'Loading locations...');
        if (mounted) setState(() => _regions = list);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load Philippine locations right now. You can type your address manually.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppProvider>().currentUser;
    final isWorker = user?.role == 'worker';
    final existingUrl = user?.photoUrl;

    ImageProvider? avatarProvider;
    if (_previewBytes != null) {
      avatarProvider = MemoryImage(_previewBytes!);
    } else if (existingUrl != null && existingUrl.isNotEmpty) {
      avatarProvider = NetworkImage(existingUrl);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickPhoto,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundColor: AppColors.primaryBrown,
                            backgroundImage: avatarProvider,
                            child: avatarProvider == null
                                ? Text(
                                    user?.initials ?? 'K',
                                    style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: AppColors.goldenTan,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.surface, width: 2),
                              ),
                              child: const Icon(Icons.camera_alt_rounded, size: 18, color: AppColors.cocoaText),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _pickPhoto,
                      child: const Text('Change profile photo', style: TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              const Text('Full Name', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), hintText: 'Your full name'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name.' : null,
              ),
              const SizedBox(height: 14),

              const Text('Phone Number', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.phone_outlined), hintText: '09XX XXX XXXX'),
              ),
              const SizedBox(height: 14),

              const Text('Bio / About Me', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _bioCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Share a quick intro about your skills or the help you usually need...',
                ),
              ),
              const SizedBox(height: 14),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Address', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: _togglePsgcPicker,
                    child: Text(
                      _showPsgcPicker ? 'Hide location picker' : 'Select Philippine location',
                      style: const TextStyle(color: AppColors.primaryBrown, fontSize: 12),
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _addressCtrl,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.location_on_outlined), hintText: 'Barangay, City'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your address.' : null,
              ),

              if (_showPsgcPicker) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<PsgcUnit>(
                  isExpanded: true,
                  value: _selRegion,
                  hint: const Text('Select Region'),
                  items: _regions.map((r) => DropdownMenuItem(value: r, child: Text(r.name))).toList(),
                  onChanged: (val) async {
                    setState(() {
                      _selRegion = val;
                      _selCity = null;
                      _selBarangay = null;
                      _cities = [];
                      _barangays = [];
                    });
                    if (val != null) {
                      final c = await KapwaLoader.run(context, () => _psgc.getCitiesByRegion(val.code), message: 'Loading cities...');
                      if (mounted) setState(() => _cities = c);
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PsgcUnit>(
                  isExpanded: true,
                  value: _selCity,
                  hint: const Text('Select City / Municipality'),
                  items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                  onChanged: (val) async {
                    setState(() {
                      _selCity = val;
                      _selBarangay = null;
                      _barangays = [];
                    });
                    if (val != null) {
                      final b = await KapwaLoader.run(context, () => _psgc.getBarangaysByCity(val.code), message: 'Loading barangays...');
                      if (mounted) setState(() => _barangays = b);
                    }
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PsgcUnit>(
                  isExpanded: true,
                  value: _selBarangay,
                  hint: const Text('Select Barangay'),
                  items: _barangays.map((b) => DropdownMenuItem(value: b, child: Text(b.name))).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selBarangay = val;
                      if (val != null && _selCity != null) {
                        _addressCtrl.text = '${val.name}, ${_selCity!.name}';
                      }
                    });
                  },
                ),
              ],

              // Small Business section (Workers only)
              if (isWorker) ...[
                const SizedBox(height: 22),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text('I have a small business', style: TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: const Text('Showcase your shop or service business to clients', style: TextStyle(fontSize: 12, color: AppColors.mutedBrown)),
                        secondary: const Icon(Icons.storefront_rounded, color: AppColors.primaryBrown),
                        activeColor: AppColors.primaryBrown,
                        value: _hasBusiness,
                        onChanged: (v) => setState(() => _hasBusiness = v),
                      ),
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 220),
                        crossFadeState: _hasBusiness ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Divider(color: AppColors.border),
                              const SizedBox(height: 10),
                              const Text('Business / Shop Name', style: TextStyle(color: AppColors.mutedBrown, fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _bizNameCtrl,
                                decoration: const InputDecoration(hintText: "e.g., Mario's Home Repair & Plumbing"),
                                validator: (v) => (_hasBusiness && (v == null || v.trim().isEmpty))
                                    ? 'Please enter your business name.'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              const Text('Services Offered', style: TextStyle(color: AppColors.mutedBrown, fontSize: 13, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _bizServicesCtrl,
                                decoration: const InputDecoration(hintText: 'e.g., Plumbing, Repainting, Aircon Cleaning'),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Operating Hours', style: TextStyle(color: AppColors.mutedBrown, fontSize: 13, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _bizHoursCtrl,
                                          decoration: const InputDecoration(hintText: 'Mon–Sat, 8AM–5PM'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Experience', style: TextStyle(color: AppColors.mutedBrown, fontSize: 13, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _bizExpCtrl,
                                          decoration: const InputDecoration(hintText: 'e.g., 3 years'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBrown,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;
                    try {
                      final err = await KapwaLoader.run(
                        context,
                        () => context.read<AppProvider>().updateProfile(
                              name: _nameCtrl.text,
                              address: _addressCtrl.text,
                              phone: _phoneCtrl.text,
                              bio: _bioCtrl.text,
                              hasBusiness: _hasBusiness,
                              businessName: _bizNameCtrl.text,
                              businessServices: _bizServicesCtrl.text,
                              businessHours: _bizHoursCtrl.text,
                              businessExperience: _bizExpCtrl.text,
                              newPhoto: _pickedImage,
                            ),
                        message: 'Saving your profile...',
                      );
                      if (!context.mounted) return;
                      if (err != null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated!')));
                      Navigator.pop(context);
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(FriendlyErrors.fromException(e))));
                    }
                  },
                  child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}