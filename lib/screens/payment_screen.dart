import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../models/kapwa_models.dart';
import '../providers/app_provider.dart';

class PaymentScreen extends StatefulWidget {
  final JobPost job;
  const PaymentScreen({super.key, required this.job});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _method = 'GCash';

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final total = widget.job.budget + AppProvider.serviceFee;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              color: AppColors.surface,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryTeal,
                  child: Text('MD', style: TextStyle(color: Colors.black)),
                ),
                title: Text(
                  widget.job.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${widget.job.assignedWorkerName ?? "Mario D."} • ${widget.job.schedule}',
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pay with',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            ...['GCash', 'Maya', 'Debit or credit card'].map(
              (m) => Card(
                color: AppColors.surface,
                child: RadioListTile<String>(
                  title: Text(m),
                  value: m,
                  groupValue: _method,
                  activeColor: AppColors.primaryTeal,
                  onChanged: (v) => setState(() => _method = v!),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Job fee',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        Text('₱${widget.job.budget.toStringAsFixed(2)}'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Service fee',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                        Text('₱${AppProvider.serviceFee.toStringAsFixed(2)}'),
                      ],
                    ),
                    const Divider(color: AppColors.border, height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '₱${total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.primaryTeal,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(
                  Icons.verified_user_outlined,
                  color: AppColors.primaryTeal,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your payment is held safely and released only after you confirm the job is done.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                  ),
                ),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryTeal,
                  foregroundColor: Colors.black,
                ),
                onPressed: () async {
                  final ok = await app.holdPayment(widget.job, _method);
                  if (!mounted) return;
                  if (!ok) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Connection error or already paid. No duplicate charge made.',
                        ),
                      ),
                    );
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Paid ₱${total.toStringAsFixed(2)} via $_method (Status: Held)',
                      ),
                    ),
                  );
                  Navigator.pop(context);
                },
                child: Text(
                  'Pay ₱${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
