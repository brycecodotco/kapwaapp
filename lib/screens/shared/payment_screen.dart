import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/error_messages.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/kapwa_animations.dart';

class PaymentScreen extends StatefulWidget {
  final JobPost job;
  const PaymentScreen({super.key, required this.job});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _refCtrl = TextEditingController();
  String _method = 'GCash';
  XFile? _proofImage;
  Uint8List? _proofBytes;

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickProof() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (img == null) return;
    final bytes = await img.readAsBytes();
    if (!mounted) return;
    setState(() {
      _proofImage = img;
      _proofBytes = bytes;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final serviceFee = app.liveServiceFee;
    final taxPercent = (app.liveTaxRate * 100).toStringAsFixed(0);
    final commPercent = (app.liveCommissionRate * 100).toStringAsFixed(0);
    final taxAmount = widget.job.budget * app.liveTaxRate;
    final total = widget.job.budget + serviceFee + taxAmount;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Job Summary
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.primaryBrown,
                        child: Icon(Icons.work_rounded, color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.job.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.job.assignedWorkerName ?? "Worker"} • ${widget.job.schedule}',
                              style: const TextStyle(color: AppColors.mutedBrown, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // E-Wallets (Live Admin Numbers)
                const Text('Pay to Kapwa Escrow', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 10),
                _walletOption(
                  title: 'GCash',
                  subtitle: 'Account: ${app.adminGcash} (Kapwa Escrow)',
                  color: const Color(0xFF007DFE),
                  icon: Icons.account_balance_wallet_rounded,
                ),
                const SizedBox(height: 8),
                _walletOption(
                  title: 'Maya',
                  subtitle: 'Account: ${app.adminMaya} (Kapwa Escrow)',
                  color: const Color(0xFF1DB954),
                  icon: Icons.payments_rounded,
                ),
                const SizedBox(height: 20),

                // Required Transaction Number
                const Text('Transaction / Reference Number *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _refCtrl,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.receipt_long_outlined),
                    hintText: 'e.g., 100234567890',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().length < 6) {
                      return 'Please enter a valid transaction reference number.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Receipt Screenshot
                const Text('Payment Receipt Screenshot *', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _pickProof,
                  child: Container(
                    width: double.infinity,
                    height: _proofBytes != null ? 180 : 120,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _proofBytes != null ? AppColors.primaryBrown : AppColors.border,
                        width: 1.5,
                      ),
                    ),
                    child: _proofBytes != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.memory(_proofBytes!, fit: BoxFit.cover),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: AppColors.cocoaText.withAlpha(200),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.edit, size: 14, color: Colors.white),
                                      SizedBox(width: 4),
                                      Text('Change photo', style: TextStyle(color: Colors.white, fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_photo_alternate_outlined, size: 34, color: AppColors.caramel),
                              SizedBox(height: 8),
                              Text('Upload screenshot of your payment', style: TextStyle(fontWeight: FontWeight.w600)),
                              SizedBox(height: 2),
                              Text('Tap to select image from gallery', style: TextStyle(color: AppColors.placeholderBrown, fontSize: 12)),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 20),

                // Detailed Breakdown including Service Fee & Tax
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _row('Job fee', '₱${widget.job.budget.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _row('Platform service fee', '₱${serviceFee.toStringAsFixed(2)}'),
                      const SizedBox(height: 8),
                      _row('Tax ($taxPercent% VAT)', '₱${taxAmount.toStringAsFixed(2)}'),
                      const Divider(color: AppColors.border, height: 22),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        const Text('Total to Pay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text(
                          '₱${total.toStringAsFixed(2)}',
                          style: const TextStyle(color: AppColors.primaryBrown, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ]),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTan.withAlpha(140),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.shield_outlined, color: AppColors.successOlive, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Held safely in Kapwa Escrow. On completion, the worker receives the job fee minus $commPercent% platform commission.',
                          style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      if (_proofImage == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please attach a screenshot of your payment receipt.')),
                        );
                        return;
                      }
                      try {
                        final err = await KapwaLoader.run(
                          context,
                          () => app.holdPayment(
                            widget.job,
                            _method,
                            transactionRef: _refCtrl.text,
                            proofImage: _proofImage,
                          ),
                          message: 'Submitting payment proof...',
                        );
                        if (!mounted) return;
                        if (err != null) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                          return;
                        }
                        await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            content: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.check_circle_rounded, color: AppColors.successOlive, size: 58),
                                const SizedBox(height: 12),
                                const Text('Payment Submitted!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(
                                  '₱${total.toStringAsFixed(2)} via $_method\nRef: ${_refCtrl.text.trim()}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: AppColors.mutedBrown, fontSize: 13),
                                ),
                              ],
                            ),
                            actions: [
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Done'),
                              ),
                            ],
                          ),
                        );
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(FriendlyErrors.fromException(e))),
                        );
                      }
                    },
                    child: Text(
                      'Submit Payment • ₱${total.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.mutedBrown)),
        Text(val, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _walletOption({
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    final selected = _method == title;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _method = title),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? AppColors.primaryBrown : AppColors.border, width: selected ? 1.8 : 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withAlpha(28), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  Text(subtitle, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
                ],
              ),
            ),
            Radio<String>(
              value: title,
              groupValue: _method,
              activeColor: AppColors.primaryBrown,
              onChanged: (v) => setState(() => _method = v!),
            ),
          ],
        ),
      ),
    );
  }
}