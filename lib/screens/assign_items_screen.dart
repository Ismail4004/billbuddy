import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../models/bill_item.dart';
import '../models/person.dart';
import '../services/money_formatter.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_panel.dart';
import 'split_screen.dart';

class AssignItemsScreen extends StatefulWidget {
  final Bill bill;

  const AssignItemsScreen({super.key, required this.bill});

  @override
  State<AssignItemsScreen> createState() => _AssignItemsScreenState();
}

class _AssignItemsScreenState extends State<AssignItemsScreen> {
  late Bill _bill;

  @override
  void initState() {
    super.initState();
    _bill = widget.bill;
  }

  void _toggle(BillItem item, Person person) {
    setState(() {
      if (item.assignedTo.contains(person.id)) {
        item.assignedTo.remove(person.id);
      } else {
        item.assignedTo.add(person.id);
      }
    });
  }

  void _assignToEveryone(BillItem item) {
    setState(() {
      item.assignedTo = _bill.people.map((p) => p.id).toList();
    });
  }

  void _continue() {
    if (_bill.unassignedItems.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_bill.unassignedItems.length} item${_bill.unassignedItems.length == 1 ? '' : 's'} still need someone assigned.',
          ),
        ),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SplitScreen(bill: _bill)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('WHO HAD WHAT?')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                _buildLegend(),
                Expanded(child: _buildItemList()),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        'Tap a name to add or remove them from an item. Items can be shared.',
        style: AppTextStyles.sans.copyWith(color: AppColors.faded, fontSize: 13),
      ),
    );
  }

  Widget _buildItemList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      itemCount: _bill.items.length,
      itemBuilder: (context, index) {
        final item = _bill.items[index];
        final unassigned = item.assignedTo.isEmpty;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppColors.paper,
            border: Border.all(
              color: unassigned ? AppColors.stamp : AppColors.hairline,
              width: unassigned ? 1.4 : 1,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.quantity > 1
                          ? '${item.name} ×${item.quantity}'
                          : item.name,
                      style: AppTextStyles.sans
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Text(
                    formatMoney(item.total),
                    style: AppTextStyles.mono
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._bill.people.map((person) {
                    final selected = item.assignedTo.contains(person.id);
                    return _PersonChip(
                      label: person.name,
                      selected: selected,
                      onTap: () => _toggle(item, person),
                    );
                  }),
                  ActionChip(
                    label: const Text('Everyone'),
                    labelStyle: AppTextStyles.sans.copyWith(fontSize: 12),
                    backgroundColor: AppColors.paperShade,
                    side: const BorderSide(color: AppColors.hairline),
                    onPressed: () => _assignToEveryone(item),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return ReceiptPanel(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _continue,
              child: const Text('See the split'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PersonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.settled : AppColors.paperShade,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.settled : AppColors.hairline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (selected) ...[
              const Icon(Icons.check, size: 14, color: AppColors.paper),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: AppTextStyles.sans.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.paper : AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
