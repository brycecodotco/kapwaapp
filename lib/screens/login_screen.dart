import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_colors.dart';
import '../providers/app_provider.dart';
import 'register_screen.dart';
import 'main_shell.dart';
import 'admin_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController(text: 'ana@email.com');
  final _passCtrl = TextEditingController(text: '123456');
  String? _errorText;

 Future<void> _handleLogin() async {
  final app = context.read<AppProvider>();
  final err = await app.login(_emailCtrl.text, _passCtrl.text);
  if (!mounted) return;
  if (err != null) {
    setState(() => _errorText = err);
    return;
  }
  final role = app.currentUser?.role;
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => role == 'admin' ? const AdminScreen() : const MainShell(),
    ),
  );
}

Future<void> _handleGoogleLogin() async {
  final app = context.read<AppProvider>();
  final err = await app.signInWithGoogle();
  if (!mounted) return;
  if (err != null) {
    setState(() => _errorText = err);
    return;
  }
  final role = app.currentUser?.role;
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => role == 'admin' ? const AdminScreen() : const MainShell(),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primaryTeal,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: const Text('K', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
              const SizedBox(height: 20),
              const Text('Welcome back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              const Text('Log in to find or post small jobs.', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 28),
              const Text('Email', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 8),
              TextField(
                controller: _emailCtrl,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.mail_outline), hintText: 'ana@email.com'),
              ),
              const SizedBox(height: 16),
              const Text('Password', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 8),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline)),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Forgot password?', style: TextStyle(color: AppColors.primaryTeal)),
                ),
              ),
              if (_errorText != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(_errorText!, style: const TextStyle(color: AppColors.errorRed)),
                ),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _handleLogin,
                  child: const Text('Log in', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 16),
              const Center(child: Text('or', style: TextStyle(color: AppColors.textMuted))),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Text('G', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.blueAccent)),
                  label: const Text('Continue with Google', style: TextStyle(color: Colors.white)),
                  onPressed: _handleGoogleLogin,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('New to Kapwa? ', style: TextStyle(color: AppColors.textMuted)),
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                    child: const Text('Create account', style: TextStyle(color: AppColors.primaryTeal, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Demo logins: ana@email.com (Customer) | mario@email.com (Worker) | admin@kapwa.ph',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}