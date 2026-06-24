import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/bill.dart';
import '../services/storage_service.dart';
import '../services/money_formatter.dart';
import '../theme/app_theme.dart';
import 'capture_screen.dart';
import 'split_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Bill> _bills = [];

  @override
  void initState() {
    super.initState();
    _loadBills();
  }

  void _loadBills() {
    final bills = StorageService.loadBills()
      ..sort((a, b) => b.date.compareTo(a.date));
    setState(() => _bills = bills);
  }

  Future<void> _startNewBill() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CaptureScreen()),
    );
    _loadBills();
  }

  Future<void> _openBill(Bill bill) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SplitScreen(bill: bill)),
    );
    _loadBills();
  }

  void _deleteBill(Bill bill) {
    StorageService.deleteBill(bill.id);
    _loadBills();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${bill.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('BILLBUDDY')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: _bills.isEmpty ? _buildEmptyState() : _buildBillList(),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startNewBill,
        backgroundColor: AppColors.stamp,
        foregroundColor: AppColors.paper,
        icon: const Icon(Icons.receipt_long_outlined),
        label: const Text('New split'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined,
              size: 64, color: AppColors.faded),
          const SizedBox(height: 16),
          Text(
            'No bills yet',
            style: AppTextStyles.mono.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Snap a receipt or start one by hand to split your\nfirst bill with friends.',
            textAlign: TextAlign.center,
            style: AppTextStyles.sans.copyWith(color: AppColors.faded),
          ),
        ],
      ),
    );
  }

  Widget _buildBillList() {
    final dateFormat = DateFormat('MMM d, yyyy');
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      itemCount: _bills.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final bill = _bills[index];
        return Dismissible(
          key: ValueKey(bill.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            decoration: BoxDecoration(
              color: AppColors.danger,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.delete_outline, color: Colors.white),
          ),
          onDismissed: (_) => _deleteBill(bill),
          child: Material(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(4),
            child: InkWell(
              borderRadius: BorderRadius.circular(4),
              onTap: () => _openBill(bill),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.hairline),
                  borderRadius: BorderRadius.circular(4),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bill.title,
                            style: AppTextStyles.sans.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${dateFormat.format(bill.date)} · ${bill.people.length} people',
                            style: AppTextStyles.sans.copyWith(
                              color: AppColors.faded,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatMoney(bill.grandTotal),
                      style: AppTextStyles.mono.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
