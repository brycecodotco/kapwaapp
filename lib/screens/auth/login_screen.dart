import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/error_messages.dart';
import '../../providers/app_provider.dart';
import '../../widgets/google_logo.dart';
import '../../widgets/kapwa_animations.dart';
import '../../widgets/kapwa_logo.dart';
import 'register_screen.dart';
import '../customer/client_shell.dart';
import '../worker/worker_shell.dart';
import '../admin/admin_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  String? _errorText;
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _goToPortal(String? role) {
    Widget dest;
    if (role == 'admin') {
      dest = const AdminScreen();
    } else if (role == 'customer') {
      dest = const ClientShell();
    } else {
      dest = const WorkerShell();
    }
    Navigator.pushReplacement(context, kapwaRoute(dest));
  }

  Future<void> _handleLogin() async {
    setState(() => _errorText = null);
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      setState(() => _errorText = 'Please enter both your email and password.');
      return;
    }
    if (!email.contains('@')) {
      setState(() => _errorText = 'Please enter a valid email address.');
      return;
    }

    final app = context.read<AppProvider>();
    try {
      final err = await KapwaLoader.run(
        context,
        () => app.login(email, pass),
        message: 'Signing in to Kapwa...',
      );
      if (!mounted) return;
      if (err != null) {
        setState(() => _errorText = err);
        return;
      }
      _goToPortal(app.currentUser?.role);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = FriendlyErrors.fromException(e));
    }
  }

  Future<void> _handleGoogleLogin() async {
    setState(() => _errorText = null);
    final app = context.read<AppProvider>();
    try {
      final res = await KapwaLoader.run(
        context,
        () => app.signInWithGoogle(),
        message: 'Connecting to Google...',
      );
      if (!mounted) return;
      if (res == 'CANCELED') return;

      if (res == 'NEW_GOOGLE_USER') {
        final chosenRole = await showDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Welcome to Kapwa!'),
            content: const Text('How would you like to use Kapwa?'),
            actions: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                icon: const Icon(Icons.work_outline),
                label: const Text('Worker'),
                onPressed: () => Navigator.pop(ctx, 'worker'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.caramel, foregroundColor: Colors.white),
                icon: const Icon(Icons.person_search_outlined),
                label: const Text('Client'),
                onPressed: () => Navigator.pop(ctx, 'customer'),
              ),
            ],
          ),
        );
        if (!mounted || chosenRole == null) return;
        await KapwaLoader.run(
          context,
          () => app.completeGoogleRegistration(chosenRole),
          message: 'Setting up your portal...',
        );
        if (!mounted) return;
        _goToPortal(app.currentUser?.role);
        return;
      }

      if (res != null) {
        setState(() => _errorText = res);
        return;
      }
      _goToPortal(app.currentUser?.role);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorText = FriendlyErrors.fromException(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: AnimatedEntrance(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KapwaLogo(size: 62),
                  const SizedBox(height: 22),
                  const Text('Welcome back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text(
                    'Log in to find trusted help or earn from small jobs nearby.',
                    style: TextStyle(color: AppColors.mutedBrown, fontSize: 14),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Email', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(prefixIcon: Icon(Icons.mail_outline), hintText: 'you@email.com'),
                        ),
                        const SizedBox(height: 16),
                        const Text('Password', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600, fontSize: 13)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _passCtrl,
                          obscureText: _obscure,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.lock_outline),
                            hintText: 'Enter your password',
                            suffixIcon: IconButton(
                              icon: Icon(_obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                              onPressed: () => setState(() => _obscure = !_obscure),
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              try {
                                final err = await KapwaLoader.run(
                                  context,
                                  () => context.read<AppProvider>().resetPassword(_emailCtrl.text),
                                  message: 'Sending reset link...',
                                );
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err ?? 'Password reset link sent! Please check your email.')),
                                );
                              } catch (e) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(FriendlyErrors.fromException(e))),
                                );
                              }
                            },
                            child: const Text('Forgot password?', style: TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        if (_errorText != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.errorBrick.withAlpha(24),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.errorBrick.withAlpha(80)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline, color: AppColors.errorBrick, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(_errorText!, style: const TextStyle(color: AppColors.errorBrick, fontSize: 13))),
                              ],
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                            onPressed: _handleLogin,
                            child: const Text('Log in', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(child: Divider(color: AppColors.border)),
                      Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: AppColors.mutedBrown))),
                      Expanded(child: Divider(color: AppColors.border)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(backgroundColor: AppColors.surface),
                      icon: const GoogleLogoIcon(size: 20),
                      label: const Text('Continue with Google', style: TextStyle(color: AppColors.cocoaText, fontWeight: FontWeight.w600)),
                      onPressed: _handleGoogleLogin,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('New to Kapwa? ', style: TextStyle(color: AppColors.mutedBrown)),
                      GestureDetector(
                        onTap: () => Navigator.push(context, kapwaRoute(const RegisterScreen())),
                        child: const Text('Create account', style: TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}