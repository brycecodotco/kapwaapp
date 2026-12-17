import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/kapwa_models.dart';
import '../../providers/app_provider.dart';
import '../../services/pdf_service.dart';
import '../../widgets/kapwa_animations.dart';
import '../../widgets/kapwa_logo.dart';
import '../auth/login_screen.dart';
import '../shared/user_profile_screen.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _selectedPage = 0;

  String _userSearch = '';
  String _userRoleFilter = 'All';
  String _jobStatusFilter = 'All';
  final _newCatCtrl = TextEditingController();
  String _txStatusFilter = 'All';
  DateTimeRange? _reportRange;
  bool _reportGenerated = false;

  // Earnings & Tax settings controllers
  final _feeCtrl = TextEditingController();
  final _commCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  final _gcashCtrl = TextEditingController();
  final _mayaCtrl = TextEditingController();
  bool _settingsLoaded = false;

  static const _pageTitles = [
    'Dashboard',
    'Manage Users',
    'Manage Jobs',
    'Categories',
    'Transactions & Disputes',
    'Earnings & Tax',
    'Reports',
  ];

  @override
  void dispose() {
    _newCatCtrl.dispose();
    _feeCtrl.dispose();
    _commCtrl.dispose();
    _taxCtrl.dispose();
    _gcashCtrl.dispose();
    _mayaCtrl.dispose();
    super.dispose();
  }

  void _syncSettingsFields(AppProvider app) {
    if (_settingsLoaded) return;
    _feeCtrl.text = app.liveServiceFee.toStringAsFixed(0);
    _commCtrl.text = (app.liveCommissionRate * 100).toStringAsFixed(0);
    _taxCtrl.text = (app.liveTaxRate * 100).toStringAsFixed(0);
    _gcashCtrl.text = app.adminGcash;
    _mayaCtrl.text = app.adminMaya;
    _settingsLoaded = true;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    _syncSettingsFields(app);

    if (app.currentUser?.role != 'admin') {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock_outline_rounded, size: 48, color: AppColors.errorBrick),
              const SizedBox(height: 10),
              const Text('Access Denied', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => Navigator.pushReplacement(context, kapwaRoute(const LoginScreen())),
                child: const Text('Return to Login'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_pageTitles[_selectedPage]),
        actions: [
          IconButton(
            tooltip: 'Refresh Data',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: app.refreshJobs,
          ),
        ],
      ),
      drawer: _buildSidebar(context, app),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(_selectedPage),
          child: _buildCurrentPage(context, app),
        ),
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, AppProvider app) {
    final items = const [
      (Icons.dashboard_rounded, 'Dashboard'),
      (Icons.people_alt_rounded, 'Users'),
      (Icons.work_outline_rounded, 'Jobs'),
      (Icons.category_outlined, 'Categories'),
      (Icons.receipt_long_rounded, 'Transactions'),
      (Icons.account_balance_wallet_rounded, 'Earnings & Tax'),
      (Icons.bar_chart_rounded, 'Reports'),
    ];

    return Drawer(
      backgroundColor: AppColors.background,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primaryBrown, AppColors.caramel],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KapwaLogo(size: 48),
                  const SizedBox(height: 12),
                  const Text('Kapwa Admin', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
                  Text(app.currentUser?.email ?? 'admin@kapwa.ph', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final selected = _selectedPage == i;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                    child: ListTile(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      tileColor: selected ? AppColors.surfaceTan : null,
                      leading: Icon(items[i].$1, color: selected ? AppColors.primaryBrown : AppColors.mutedBrown),
                      title: Text(
                        items[i].$2,
                        style: TextStyle(
                          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                          color: selected ? AppColors.primaryBrown : AppColors.cocoaText,
                        ),
                      ),
                      onTap: () {
                        setState(() => _selectedPage = i);
                        Navigator.pop(context);
                      },
                    ),
                  );
                },
              ),
            ),
            const Divider(color: AppColors.border),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.errorBrick),
              title: const Text('Log out', style: TextStyle(color: AppColors.errorBrick, fontWeight: FontWeight.bold)),
              onTap: () async {
                Navigator.pop(context);
                await KapwaLoader.run(context, () => app.logout(), message: 'Logging out...');
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(context, kapwaRoute(const LoginScreen()), (_) => false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentPage(BuildContext context, AppProvider app) {
    switch (_selectedPage) {
      case 0:
        return _buildDashboardPage(app);
      case 1:
        return _buildUsersPage(context, app);
      case 2:
        return _buildJobsPage(context, app);
      case 3:
        return _buildCategoriesPage(context, app);
      case 4:
        return _buildTransactionsPage(context, app);
      case 5:
        return _buildEarningsAndTaxPage(context, app);
      default:
        return _buildReportsPage(context, app);
    }
  }

  // ==================== 1. DASHBOARD ====================
  Widget _buildDashboardPage(AppProvider app) {
    final totalUsers = app.users.where((u) => u.role != 'admin').length;
    final openJobs = app.jobs.where((j) => j.status == 'Open').length;
    final completedJobs = app.jobs.where((j) => j.status == 'Completed').length;
    final disputes = app.transactions.where((t) => t.status == 'Disputed').length;

    return RefreshIndicator(
      onRefresh: app.refreshJobs,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.primaryBrown, AppColors.caramel]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Net Platform Earnings (Fees + Commissions)', style: TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Text(
                  '₱${app.totalPlatformIncome.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fees: ₱${app.totalServiceFees.toStringAsFixed(0)} • Comm: ₱${app.totalCommissions.toStringAsFixed(0)} • Tax Reserve: ₱${app.totalTaxCollected.toStringAsFixed(0)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _statTile(Icons.people_alt_rounded, 'Users', '$totalUsers', AppColors.primaryBrown, () => setState(() => _selectedPage = 1)),
              const SizedBox(width: 10),
              _statTile(Icons.work_outline_rounded, 'Open Jobs', '$openJobs', AppColors.infoTeal, () => setState(() => _selectedPage = 2)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _statTile(Icons.check_circle_rounded, 'Completed', '$completedJobs', AppColors.successOlive, () => setState(() => _selectedPage = 2)),
              const SizedBox(width: 10),
              _statTile(Icons.gavel_rounded, 'Disputes', '$disputes', AppColors.errorBrick, () => setState(() => _selectedPage = 4)),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Quick Actions', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.successOlive),
                  title: const Text('Withdraw Earnings & Set Tax / Commission'),
                  subtitle: Text('Available to withdraw: ₱${app.availableAdminBalance.toStringAsFixed(2)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => setState(() => _selectedPage = 5),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined, color: AppColors.primaryBrown),
                  title: const Text('Verify or Suspend Accounts'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => setState(() => _selectedPage = 1),
                ),
                const Divider(height: 1, color: AppColors.border),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined, color: AppColors.caramel),
                  title: const Text('Generate & Export PDF Report'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => setState(() => _selectedPage = 6),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statTile(IconData icon, String label, String value, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withAlpha(28), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text(label, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12), overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== 2. USERS ====================
  Widget _buildUsersPage(BuildContext context, AppProvider app) {
    final list = app.users.where((u) {
      if (u.role == 'admin') return false;
      final q = _userSearch.toLowerCase();
      final matchesSearch = q.isEmpty || u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q);
      bool matchesRole = true;
      if (_userRoleFilter == 'Worker') matchesRole = u.role == 'worker';
      if (_userRoleFilter == 'Client') matchesRole = u.role == 'customer';
      if (_userRoleFilter == 'Suspended') matchesRole = u.status == 'Suspended';
      return matchesSearch && matchesRole;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            children: [
              TextField(
                onChanged: (v) => setState(() => _userSearch = v),
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Search users by name or email...'),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ['All', 'Worker', 'Client', 'Suspended'].map((f) {
                    final sel = _userRoleFilter == f;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: sel,
                        selectedColor: AppColors.primaryBrown,
                        labelStyle: TextStyle(color: sel ? Colors.white : AppColors.cocoaText),
                        onSelected: (_) => setState(() => _userRoleFilter = f),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No users match your search.', style: TextStyle(color: AppColors.mutedBrown)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final u = list[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => Navigator.push(
                          context,
                          kapwaRoute(UserProfileScreen(userId: u.id, fallbackName: u.name, forceRole: u.role)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: AppColors.primaryBrown,
                                    backgroundImage: (u.photoUrl != null && u.photoUrl!.isNotEmpty) ? NetworkImage(u.photoUrl!) : null,
                                    child: (u.photoUrl == null || u.photoUrl!.isEmpty)
                                        ? Text(u.initials, style: const TextStyle(color: Colors.white))
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(child: Text(u.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), overflow: TextOverflow.ellipsis)),
                                            if (u.isVerified) ...[
                                              const SizedBox(width: 5),
                                              const Icon(Icons.verified_rounded, size: 15, color: AppColors.successOlive),
                                            ],
                                          ],
                                        ),
                                        Text('${u.email} • ${u.role == "customer" ? "Client" : "Worker"}',
                                            style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12), overflow: TextOverflow.ellipsis),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: AppColors.statusColor(u.status).withAlpha(28), borderRadius: BorderRadius.circular(10)),
                                    child: Text(u.status, style: TextStyle(color: AppColors.statusColor(u.status), fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(onPressed: () => app.toggleVerifyUser(u), child: Text(u.isVerified ? 'Unverify' : 'Verify')),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    onPressed: () => app.toggleSuspendUser(u),
                                    child: Text(
                                      u.status == 'Active' ? 'Suspend' : 'Activate',
                                      style: TextStyle(color: u.status == 'Active' ? AppColors.errorBrick : AppColors.successOlive),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== 3. JOBS ====================
  Widget _buildJobsPage(BuildContext context, AppProvider app) {
    final list = app.jobs.where((j) {
      if (j.status == 'Removed') return false;
      if (_jobStatusFilter == 'All') return true;
      return j.status == _jobStatusFilter;
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: ['All', 'Open', 'Accepted', 'In Progress', 'Completed'].map((s) {
              final sel = _jobStatusFilter == s;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s),
                  selected: sel,
                  selectedColor: AppColors.primaryBrown,
                  labelStyle: TextStyle(color: sel ? Colors.white : AppColors.cocoaText),
                  onSelected: (_) => setState(() => _jobStatusFilter = s),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No job posts found.', style: TextStyle(color: AppColors.mutedBrown)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final j = list[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        title: Text(j.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${j.category} • By ${j.posterName} • ₱${j.budget.toStringAsFixed(0)} • ${j.status}',
                            style: const TextStyle(fontSize: 12, color: AppColors.mutedBrown)),
                        trailing: IconButton(
                          tooltip: 'Remove inappropriate post',
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.errorBrick),
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                backgroundColor: AppColors.surface,
                                title: const Text('Remove Job Post?'),
                                content: Text('Are you sure you want to remove "${j.title}"? The poster will be notified.'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorBrick, foregroundColor: Colors.white),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Remove'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              await app.removeJob(j);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job post removed and poster notified.')));
                            }
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== 4. CATEGORIES ====================
  Widget _buildCategoriesPage(BuildContext context, AppProvider app) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TextField(controller: _newCatCtrl, decoration: const InputDecoration(hintText: 'Add a new category (e.g., Errands, Laundry)'))),
              const SizedBox(width: 10),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                  onPressed: () async {
                    if (_newCatCtrl.text.trim().isEmpty) return;
                    await app.addCategory(_newCatCtrl.text);
                    _newCatCtrl.clear();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category added!')));
                  },
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Active Categories (${app.categories.length})', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: app.categories.length,
              itemBuilder: (_, i) {
                final cat = app.categories[i];
                final count = app.jobs.where((j) => j.category == cat && j.status != 'Removed').length;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.label_outline_rounded, color: AppColors.primaryBrown),
                    title: Text(cat, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$count job post(s)'),
                    trailing: app.categories.length > 1
                        ? IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.errorBrick), onPressed: () => app.deleteCategory(cat))
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==================== 5. TRANSACTIONS & DISPUTES ====================
  Widget _buildTransactionsPage(BuildContext context, AppProvider app) {
    final list = app.transactions.where((t) {
      if (_txStatusFilter == 'All') return true;
      return t.status == _txStatusFilter;
    }).toList();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: ['All', 'Held', 'Released', 'Disputed', 'Refunded'].map((s) {
              final sel = _txStatusFilter == s;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(s),
                  selected: sel,
                  selectedColor: AppColors.primaryBrown,
                  labelStyle: TextStyle(color: sel ? Colors.white : AppColors.cocoaText),
                  onSelected: (_) => setState(() => _txStatusFilter = s),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No transactions under this filter.', style: TextStyle(color: AppColors.mutedBrown)))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final t = list[i];
                    final stColor = AppColors.statusColor(t.status);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        onTap: () => _openTransactionDialog(context, app, t),
                        title: Text(t.jobTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '${t.method} • Ref: ${t.transactionRef.isEmpty ? "N/A" : t.transactionRef}\nFee: ₱${t.serviceFee.toStringAsFixed(0)} | Comm: ₱${t.commission.toStringAsFixed(0)} | Tax: ₱${t.taxAmount.toStringAsFixed(0)}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        isThreeLine: true,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: stColor.withAlpha(28), borderRadius: BorderRadius.circular(12)),
                          child: Text(t.status, style: TextStyle(color: stColor, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _openTransactionDialog(BuildContext context, AppProvider app, PaymentTx t) {
    final noteCtrl = TextEditingController(text: t.disputeNote);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: Text(t.jobTitle),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Method: ${t.method}'),
              Text('Reference #: ${t.transactionRef.isEmpty ? "N/A" : t.transactionRef}'),
              const Divider(color: AppColors.border),
              Text('Job Fee: ₱${t.jobFee.toStringAsFixed(2)}'),
              Text('Service Fee (Admin): ₱${t.serviceFee.toStringAsFixed(2)}'),
              Text('Commission (Admin): ₱${t.commission.toStringAsFixed(2)}'),
              Text('Tax Collected (Reserve): ₱${t.taxAmount.toStringAsFixed(2)}'),
              Text('Total Paid by Client: ₱${t.totalPaid.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Worker Payout: ₱${t.workerAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.successOlive)),
              const SizedBox(height: 10),
              if (t.proofUrl != null && t.proofUrl!.isNotEmpty) ...[
                const Text('Receipt Screenshot:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(t.proofUrl!, height: 150, width: double.infinity, fit: BoxFit.cover),
                ),
                const SizedBox(height: 10),
              ],
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Dispute / Admin Note', hintText: 'Optional note...')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await app.updateTransactionStatus(t, 'Disputed', disputeNote: noteCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Flag Dispute', style: TextStyle(color: AppColors.caramel)),
          ),
          TextButton(
            onPressed: () async {
              await app.updateTransactionStatus(t, 'Refunded', disputeNote: noteCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Refund', style: TextStyle(color: AppColors.errorBrick)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.successOlive, foregroundColor: Colors.white),
            onPressed: () async {
              await app.updateTransactionStatus(t, 'Released', disputeNote: noteCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Release Pay'),
          ),
        ],
      ),
    );
  }

  // ==================== 6. EARNINGS, COMMISSION & TAX PAGE ====================
  Widget _buildEarningsAndTaxPage(BuildContext context, AppProvider app) {
    final df = DateFormat('MMM d, y • h:mm a');
    final sampleJob = 500.0;
    final sampleComm = sampleJob * app.liveCommissionRate;
    final sampleTax = sampleJob * app.liveTaxRate;
    final sampleTotalClient = sampleJob + app.liveServiceFee + sampleTax;
    final sampleWorker = sampleJob - sampleComm;
    final sampleAdminNet = app.liveServiceFee + sampleComm;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        // Admin Wallet Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.primaryBrown, AppColors.caramel]),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Available Admin Balance (Ready to Withdraw)', style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              Text(
                '₱${app.availableAdminBalance.toStringAsFixed(2)}',
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.surface, foregroundColor: AppColors.primaryBrown),
                  icon: const Icon(Icons.outbox_rounded, size: 18),
                  label: const Text('Withdraw Earnings', style: TextStyle(fontWeight: FontWeight.bold)),
                  onPressed: () => _openWithdrawDialog(context, app),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Escrow vs Tax Reserve Cards
        Row(
          children: [
            _moneyCard('Held in Escrow', '₱${app.heldEscrowTotal.toStringAsFixed(2)}', Icons.lock_clock_outlined, AppColors.infoTeal),
            const SizedBox(width: 10),
            _moneyCard('Tax Reserve', '₱${app.releasedTaxReserve.toStringAsFixed(2)}', Icons.account_balance_rounded, AppColors.caramel),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _moneyCard('Total Earned', '₱${app.releasedAdminNetEarnings.toStringAsFixed(2)}', Icons.trending_up_rounded, AppColors.successOlive),
            const SizedBox(width: 10),
            _moneyCard('Withdrawn', '₱${app.totalWithdrawn.toStringAsFixed(2)}', Icons.check_circle_outline, AppColors.primaryBrown),
          ],
        ),
        const SizedBox(height: 20),

        // Live Example Split Breakdown
        const Text('How Admin Earns Per Payment (Example: ₱500 Job)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                _reportRow('Client Pays (Job + Fee + Tax)', '₱${sampleTotalClient.toStringAsFixed(2)}'),
                _reportRow('Worker Receives (Job − ${(app.liveCommissionRate * 100).toStringAsFixed(0)}% Comm)', '₱${sampleWorker.toStringAsFixed(2)}'),
                const Divider(color: AppColors.border),
                _reportRow('Admin Service Fee', '+ ₱${app.liveServiceFee.toStringAsFixed(2)}'),
                _reportRow('Admin Commission (${(app.liveCommissionRate * 100).toStringAsFixed(0)}%)', '+ ₱${sampleComm.toStringAsFixed(2)}'),
                _reportRow('Net Admin Profit', '₱${sampleAdminNet.toStringAsFixed(2)}'),
                _reportRow('Tax Reserve (${(app.liveTaxRate * 100).toStringAsFixed(0)}% VAT)', '₱${sampleTax.toStringAsFixed(2)}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Configure Rates & Escrow Accounts
        const Text('Configure Rates & Escrow Accounts', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _feeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Service Fee (₱)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _commCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Commission (%)'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _taxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Tax (%)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _gcashCtrl,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.account_balance_wallet_outlined), labelText: 'Admin GCash Escrow Number'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _mayaCtrl,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.payments_outlined), labelText: 'Admin Maya Escrow Number'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                    onPressed: () async {
                      final sf = double.tryParse(_feeCtrl.text);
                      final cm = double.tryParse(_commCtrl.text);
                      final tx = double.tryParse(_taxCtrl.text);
                      if (sf == null || cm == null || tx == null || sf < 0 || cm < 0 || tx < 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter valid positive numbers for fee, commission, and tax.')),
                        );
                        return;
                      }
                      await KapwaLoader.run(
                        context,
                        () => app.updateAdminSettings(
                          serviceFeeAmount: sf,
                          commissionPercent: cm,
                          taxPercent: tx,
                          gcash: _gcashCtrl.text,
                          maya: _mayaCtrl.text,
                        ),
                        message: 'Updating rates...',
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rates & escrow accounts updated!')));
                    },
                    child: const Text('Save Rates & Accounts', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Withdrawal History
        Text('Withdrawal History (${app.adminPayouts.length})', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (app.adminPayouts.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(child: Text('No withdrawals recorded yet.', style: TextStyle(color: AppColors.mutedBrown))),
            ),
          )
        else
          ...app.adminPayouts.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(backgroundColor: AppColors.surfaceTan, child: Icon(Icons.outbox_rounded, color: AppColors.primaryBrown)),
                  title: Text('₱${p.amount.toStringAsFixed(2)} via ${p.method}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${p.accountNumber} • ${p.ts > 0 ? df.format(DateTime.fromMillisecondsSinceEpoch(p.ts)) : ""}'),
                ),
              )),
      ],
    );
  }

  Widget _moneyCard(String label, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(label, style: const TextStyle(color: AppColors.mutedBrown, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  void _openWithdrawDialog(BuildContext context, AppProvider app) {
    final amtCtrl = TextEditingController(text: app.availableAdminBalance.toStringAsFixed(2));
    final acctCtrl = TextEditingController(text: app.adminGcash);
    String method = 'GCash';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Withdraw Admin Earnings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Available: ₱${app.availableAdminBalance.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.successOlive, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: method,
                decoration: const InputDecoration(labelText: 'Destination'),
                items: ['GCash', 'Maya', 'Bank Transfer'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                onChanged: (v) => setDlgState(() => method = v!),
              ),
              const SizedBox(height: 10),
              TextField(controller: acctCtrl, decoration: const InputDecoration(labelText: 'Account Number')),
              const SizedBox(height: 10),
              TextField(controller: amtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(prefixText: '₱ ', labelText: 'Amount')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
              onPressed: () async {
                final amt = double.tryParse(amtCtrl.text) ?? 0;
                final err = await app.withdrawAdminEarnings(amount: amt, method: method, accountNumber: acctCtrl.text);
                if (!ctx.mounted) return;
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                  return;
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Withdrew ₱${amt.toStringAsFixed(2)} to $method!')));
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== 7. REPORTS ====================
  Widget _buildReportsPage(BuildContext context, AppProvider app) {
    final df = DateFormat('MMM d, y');
    final rangeLabel = _reportRange == null ? 'All Time' : '${df.format(_reportRange!.start)} – ${df.format(_reportRange!.end)}';

    final filteredTxs = app.transactions.where((t) {
      if (_reportRange == null || t.createdAt == 0) return true;
      final dt = DateTime.fromMillisecondsSinceEpoch(t.createdAt);
      return !dt.isBefore(_reportRange!.start) && dt.isBefore(_reportRange!.end.add(const Duration(days: 1)));
    }).toList();

    final valid = filteredTxs.where((t) => t.status != 'Refunded').toList();
    final fees = valid.fold(0.0, (s, t) => s + t.serviceFee);
    final comm = valid.fold(0.0, (s, t) => s + t.commission);
    final tax = valid.fold(0.0, (s, t) => s + t.taxAmount);
    final netIncome = fees + comm;
    final totalUsers = app.users.where((u) => u.role != 'admin').length;
    final totalJobs = app.jobs.where((j) => j.status != 'Removed').length;
    final completedJobs = app.jobs.where((j) => j.status == 'Completed').length;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Income, Tax & Activity Reports', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Select a date range, generate the summary, and export as PDF.',
            style: TextStyle(color: AppColors.mutedBrown, fontSize: 13)),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date Range', style: TextStyle(color: AppColors.mutedBrown, fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range_rounded, size: 18),
                        label: Text(rangeLabel, overflow: TextOverflow.ellipsis),
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2028),
                            initialDateRange: _reportRange,
                          );
                          if (picked != null) setState(() => _reportRange = picked);
                        },
                      ),
                    ),
                    if (_reportRange != null) ...[
                      const SizedBox(width: 8),
                      TextButton(onPressed: () => setState(() => _reportRange = null), child: const Text('All Time')),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryBrown, foregroundColor: Colors.white),
                    icon: const Icon(Icons.analytics_outlined),
                    label: const Text('Generate Report', style: TextStyle(fontWeight: FontWeight.bold)),
                    onPressed: () => setState(() => _reportGenerated = true),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_reportGenerated) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Report Summary ($rangeLabel)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const Divider(color: AppColors.border, height: 20),
                  _reportRow('Total Registered Users', '$totalUsers'),
                  _reportRow('Total Jobs Posted', '$totalJobs'),
                  _reportRow('Completed Jobs', '$completedJobs'),
                  _reportRow('Transactions Count', '${filteredTxs.length}'),
                  _reportRow('Service Fees', '₱${fees.toStringAsFixed(2)}'),
                  _reportRow('Worker Commissions', '₱${comm.toStringAsFixed(2)}'),
                  _reportRow('Tax Collected (Reserve)', '₱${tax.toStringAsFixed(2)}'),
                  const Divider(color: AppColors.border, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Net Admin Earnings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('₱${netIncome.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primaryBrown)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.goldenTan, foregroundColor: AppColors.cocoaText),
                      icon: const Icon(Icons.picture_as_pdf_rounded),
                      label: const Text('Export as PDF', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      onPressed: () => KapwaLoader.run(
                        context,
                        () => PdfService().exportDetailedReport(
                          dateRangeLabel: rangeLabel,
                          totalUsers: totalUsers,
                          totalJobs: totalJobs,
                          completedJobs: completedJobs,
                          transactions: filteredTxs,
                        ),
                        message: 'Generating PDF report...',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.mutedBrown)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}