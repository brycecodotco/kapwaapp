import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import '../services/psgc_service.dart';
import 'main_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _psgc = PsgcService();
  String _role = 'worker';

  List<PsgcUnit> _regions = [];
  List<PsgcUnit> _cities = [];
  List<PsgcUnit> _barangays = [];
  PsgcUnit? _selRegion, _selCity, _selBarangay;

  @override
  void initState() {
    super.initState();
    _loadRegions();
  }

  Future<void> _loadRegions() async {
    try {
      final list = await _psgc.getRegions();
      if (mounted) setState(() => _regions = list);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'I want to join as:',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('Worker'),
                  selected: _role == 'worker',
                  onSelected: (_) => setState(() => _role = 'worker'),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text('Customer'),
                  selected: _role == 'customer',
                  onSelected: (_) => setState(() => _role = 'customer'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailCtrl,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 16),
            const Text(
              'Address (PSGC API)',
              style: TextStyle(color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<PsgcUnit>(
              isExpanded: true,
              value: _selRegion,
              hint: const Text('Select Region'),
              items: _regions
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.name)))
                  .toList(),
              onChanged: (val) async {
                setState(() {
                  _selRegion = val;
                  _selCity = null;
                  _selBarangay = null;
                  _cities = [];
                  _barangays = [];
                });
                if (val != null) {
                  final c = await _psgc.getCitiesByRegion(val.code);
                  if (mounted) setState(() => _cities = c);
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PsgcUnit>(
              isExpanded: true,
              value: _selCity,
              hint: const Text('Select City / Municipality'),
              items: _cities
                  .map((c) => DropdownMenuItem(value: c, child: Text(c.name)))
                  .toList(),
              onChanged: (val) async {
                setState(() {
                  _selCity = val;
                  _selBarangay = null;
                  _barangays = [];
                });
                if (val != null) {
                  final b = await _psgc.getBarangaysByCity(val.code);
                  if (mounted) setState(() => _barangays = b);
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<PsgcUnit>(
              isExpanded: true,
              value: _selBarangay,
              hint: const Text('Select Barangay'),
              items: _barangays
                  .map((b) => DropdownMenuItem(value: b, child: Text(b.name)))
                  .toList(),
              onChanged: (val) => setState(() => _selBarangay = val),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.black,
                ),
                onPressed: () async {
                  if (_nameCtrl.text.isEmpty ||
                      _emailCtrl.text.isEmpty ||
                      _passCtrl.text.length < 6) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Fill all fields (password min 6 chars)'),
                      ),
                    );
                    return;
                  }
                  final addr =
                      '${_selBarangay?.name ?? 'Matina'}, ${_selCity?.name ?? 'Davao City'}';
                  final err = await context.read<AppProvider>().register(
                    _nameCtrl.text,
                    _emailCtrl.text,
                    _passCtrl.text,
                    _role,
                    addr,
                  );
                  if (!mounted) return;
                  if (err != null) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(err)));
                    return;
                  }
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const MainShell()),
                    (_) => false,
                  );
                },
                child: const Text(
                  'Create account',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
