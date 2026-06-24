import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../services/money_formatter.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_panel.dart';
import 'home_screen.dart';

class SplitScreen extends StatefulWidget {
  final Bill bill;

  const SplitScreen({super.key, required this.bill});

  @override
  State<SplitScreen> createState() => _SplitScreenState();
}

class _SplitScreenState extends State<SplitScreen> {
  late Bill _bill;
  final Set<String> _settled = {};

  @override
  void initState() {
    super.initState();
    _bill = widget.bill;
    StorageService.saveBill(_bill);
  }

  void _toggleSettled(String personId) {
    setState(() {
      if (_settled.contains(personId)) {
        _settled.remove(personId);
      } else {
        _settled.add(personId);
      }
    });
  }

  void _editTitle() {
    final controller = TextEditingController(text: _bill.title);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bill name'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _bill.title =
                    controller.text.trim().isEmpty ? 'Untitled bill' : controller.text.trim();
              });
              StorageService.saveBill(_bill);
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _done() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final taxTipMode = _bill.taxTipMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('THE SPLIT'),
        actions: [
          IconButton(
            onPressed: _editTitle,
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Rename bill',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildReceiptSummary(),
                  const SizedBox(height: 16),
                  if (_bill.splitMode == SplitMode.itemized &&
                      (_bill.tax > 0 || _bill.tip > 0))
                    _buildTaxTipModeToggle(taxTipMode),
                  const SizedBox(height: 16),
                  _buildPeopleShares(),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _done,
                      child: const Text('Done'),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptSummary() {
    return ReceiptPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _bill.title.toUpperCase(),
            style: AppTextStyles.mono.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 14),
          if (_bill.splitMode == SplitMode.itemized) ...[
            ..._bill.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.quantity > 1
                              ? '${item.name} ×${item.quantity}'
                              : item.name,
                          style: AppTextStyles.sans.copyWith(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        formatMoney(item.total),
                        style: AppTextStyles.mono.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 8),
            const DashedDivider(),
            const SizedBox(height: 8),
            _totalRow('Subtotal', _bill.subtotal),
          ] else
            _totalRow('Subtotal', _bill.subtotal),
          if (_bill.tax > 0) _totalRow('Tax', _bill.tax),
          if (_bill.tip > 0) _totalRow('Tip', _bill.tip),
          const SizedBox(height: 6),
          const DashedDivider(),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TOTAL',
                  style: AppTextStyles.mono
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 16)),
              Text(
                formatMoney(_bill.grandTotal),
                style: AppTextStyles.mono
                    .copyWith(fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _totalRow(String label, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.sans.copyWith(color: AppColors.faded)),
          Text(formatMoney(value), style: AppTextStyles.mono),
        ],
      ),
    );
  }

  Widget _buildTaxTipModeToggle(TaxTipMode mode) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _ToggleButton(
              label: 'Tax/tip by share',
              selected: mode == TaxTipMode.proportional,
              onTap: () => setState(
                  () => _bill.taxTipMode = TaxTipMode.proportional),
            ),
          ),
          Expanded(
            child: _ToggleButton(
              label: 'Tax/tip evenly',
              selected: mode == TaxTipMode.even,
              onTap: () => setState(() => _bill.taxTipMode = TaxTipMode.even),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeopleShares() {
    return Column(
      children: _bill.people.map((person) {
        final amount = _bill.amountOwedBy(person.id);
        final isSettled = _settled.contains(person.id);
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: isSettled
                ? AppColors.settled.withValues(alpha: 0.08)
                : AppColors.paper,
            border: Border.all(
              color: isSettled ? AppColors.settled : AppColors.hairline,
              width: isSettled ? 1.4 : 1,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor:
                    isSettled ? AppColors.settled : AppColors.paperShade,
                foregroundColor:
                    isSettled ? AppColors.paper : AppColors.ink,
                child: Text(person.name.isNotEmpty
                    ? person.name[0].toUpperCase()
                    : '?'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  person.name,
                  style: AppTextStyles.sans.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    decoration:
                        isSettled ? TextDecoration.lineThrough : null,
                    decorationColor: AppColors.faded,
                  ),
                ),
              ),
              Text(
                formatMoney(amount),
                style: AppTextStyles.mono.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: isSettled ? AppColors.settled : AppColors.ink,
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () => _toggleSettled(person.id),
                icon: Icon(
                  isSettled
                      ? Icons.check_circle
                      : Icons.radio_button_unchecked,
                  color: isSettled ? AppColors.settled : AppColors.faded,
                ),
                tooltip: isSettled ? 'Mark as unpaid' : 'Mark as paid',
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(3),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.stamp : Colors.transparent,
          borderRadius: BorderRadius.circular(3),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTextStyles.sans.copyWith(
            color: selected ? AppColors.paper : AppColors.ink,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
