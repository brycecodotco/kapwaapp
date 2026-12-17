import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/error_messages.dart';
import '../../providers/app_provider.dart';
import '../../services/psgc_service.dart';
import '../../widgets/kapwa_animations.dart';
import '../customer/client_shell.dart';
import '../worker/worker_shell.dart';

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
  bool _obscure = true;

  List<PsgcUnit> _regions = [];
  List<PsgcUnit> _cities = [];
  List<PsgcUnit> _barangays = [];
  PsgcUnit? _selRegion, _selCity, _selBarangay;

  @override
  void initState() {
    super.initState();
    _loadRegions();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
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
      appBar: AppBar(title: const Text('Create account', style: TextStyle(fontWeight: FontWeight.bold))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: AnimatedEntrance(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Select your portal:', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Worker (Find Jobs)')),
                      selected: _role == 'worker',
                      selectedColor: AppColors.goldenTan,
                      onSelected: (_) => setState(() => _role = 'worker'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Client (Hire Help)')),
                      selected: _role == 'customer',
                      selectedColor: AppColors.goldenTan,
                      onSelected: (_) => setState(() => _role = 'customer'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.mail_outline), labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passCtrl,
                obscureText: _obscure,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  labelText: 'Password (min 6 characters)',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text('Philippine Address', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DropdownButtonFormField<PsgcUnit>(
                isExpanded: true,
                value: _selRegion,
                hint: const Text('Select Region'),
                items: _regions.map((r) => DropdownMenuItem(value: r, child: Text(r.name, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) async {
                  setState(() {
                    _selRegion = val;
                    _selCity = null;
                    _selBarangay = null;
                    _cities = [];
                    _barangays = [];
                  });
                  if (val != null) {
                    try {
                      final c = await KapwaLoader.run(
                        context,
                        () => _psgc.getCitiesByRegion(val.code),
                        message: 'Loading cities...',
                      );
                      if (mounted) setState(() => _cities = c);
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(FriendlyErrors.fromException(e, fallback: 'Could not load cities right now.'))),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PsgcUnit>(
                isExpanded: true,
                value: _selCity,
                hint: const Text('Select City / Municipality'),
                items: _cities.map((c) => DropdownMenuItem(value: c, child: Text(c.name, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) async {
                  setState(() {
                    _selCity = val;
                    _selBarangay = null;
                    _barangays = [];
                  });
                  if (val != null) {
                    try {
                      final b = await KapwaLoader.run(
                        context,
                        () => _psgc.getBarangaysByCity(val.code),
                        message: 'Loading barangays...',
                      );
                      if (mounted) setState(() => _barangays = b);
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(FriendlyErrors.fromException(e, fallback: 'Could not load barangays right now.'))),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<PsgcUnit>(
                isExpanded: true,
                value: _selBarangay,
                hint: const Text('Select Barangay'),
                items: _barangays.map((b) => DropdownMenuItem(value: b, child: Text(b.name, overflow: TextOverflow.ellipsis))).toList(),
                onChanged: (val) => setState(() => _selBarangay = val),
              ),
              const SizedBox(height: 24),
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
                    final name = _nameCtrl.text.trim();
                    final email = _emailCtrl.text.trim();
                    final pass = _passCtrl.text;

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter your full name.')),
                      );
                      return;
                    }
                    if (!email.contains('@')) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid email address.')),
                      );
                      return;
                    }
                    if (pass.length < 6) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Password must be at least 6 characters.')),
                      );
                      return;
                    }

                    final addr = '${_selBarangay?.name ?? 'Matina'}, ${_selCity?.name ?? 'Davao City'}';
                    try {
                      final err = await KapwaLoader.run(
                        context,
                        () => context.read<AppProvider>().register(name, email, pass, _role, addr),
                        message: 'Creating your account...',
                      );
                      if (!mounted) return;
                      if (err != null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                        return;
                      }
                      Navigator.pushAndRemoveUntil(
                        context,
                        kapwaRoute(_role == 'customer' ? const ClientShell() : const WorkerShell()),
                        (_) => false,
                      );
                    } catch (e) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(FriendlyErrors.fromException(e))),
                      );
                    }
                  },
                  child: const Text('Create account', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}