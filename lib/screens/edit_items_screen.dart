import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../models/bill_item.dart';
import '../services/money_formatter.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_panel.dart';
import 'add_people_screen.dart';

class EditItemsScreen extends StatefulWidget {
  final Bill bill;
  final String? scanNotice;

  const EditItemsScreen({super.key, required this.bill, this.scanNotice});

  @override
  State<EditItemsScreen> createState() => _EditItemsScreenState();
}

class _EditItemsScreenState extends State<EditItemsScreen> {
  late Bill _bill;
  final _taxController = TextEditingController();
  final _tipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bill = widget.bill;
    _taxController.text = _bill.tax == 0 ? '' : _bill.tax.toStringAsFixed(2);
    _tipController.text = _bill.tip == 0 ? '' : _bill.tip.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _taxController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  void _addItem() {
    setState(() {
      _bill.items.add(BillItem(name: '', price: 0));
    });
  }

  void _removeItem(BillItem item) {
    setState(() => _bill.items.remove(item));
  }

  void _continue() {
    _bill.tax = double.tryParse(_taxController.text) ?? 0;
    _bill.tip = double.tryParse(_tipController.text) ?? 0;

    final validItems =
        _bill.items.where((i) => i.name.trim().isNotEmpty && i.price > 0);
    if (validItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Add at least one item with a name and price.')),
      );
      return;
    }
    _bill.items = validItems.toList();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => AddPeopleScreen(bill: _bill)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('REVIEW ITEMS')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                if (widget.scanNotice != null) _buildNotice(),
                Expanded(child: _buildItemList()),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotice() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.faded),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.scanNotice!,
              style: AppTextStyles.sans.copyWith(
                  color: AppColors.faded, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemList() {
    if (_bill.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No items yet. Tap "Add item" below to get started.',
            textAlign: TextAlign.center,
            style: AppTextStyles.sans.copyWith(color: AppColors.faded),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      itemCount: _bill.items.length,
      itemBuilder: (context, index) {
        final item = _bill.items[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _ItemRow(
            key: ValueKey(item.id),
            item: item,
            onChanged: () => setState(() {}),
            onRemove: () => _removeItem(item),
          ),
        );
      },
    );
  }

  Widget _buildFooter() {
    return ReceiptPanel(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: _addItem,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add item'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MoneyField(
                  label: 'Tax',
                  controller: _taxController,
                  onChanged: () => setState(() {}),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MoneyField(
                  label: 'Tip',
                  controller: _tipController,
                  onChanged: () => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const DashedDivider(),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TOTAL',
                  style: AppTextStyles.mono.copyWith(
                      fontWeight: FontWeight.w600, letterSpacing: 1)),
              Text(
                formatMoney(_bill.subtotal +
                    (double.tryParse(_taxController.text) ?? 0) +
                    (double.tryParse(_tipController.text) ?? 0)),
                style: AppTextStyles.mono.copyWith(
                    fontWeight: FontWeight.w700, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _continue,
              child: const Text('Continue to people'),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;

  const _MoneyField({
    required this.label,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(labelText: label, hintText: '0.00'),
      style: AppTextStyles.mono,
    );
  }
}

class _ItemRow extends StatefulWidget {
  final BillItem item;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  const _ItemRow({
    super.key,
    required this.item,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _qtyController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.item.name);
    _priceController = TextEditingController(
        text: widget.item.price == 0 ? '' : widget.item.price.toStringAsFixed(2));
    _qtyController = TextEditingController(text: '${widget.item.quantity}');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Item',
                isDense: true,
              ),
              onChanged: (v) {
                widget.item.name = v;
                widget.onChanged();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 1,
            child: TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Qty', isDense: true),
              style: AppTextStyles.mono,
              onChanged: (v) {
                widget.item.quantity = int.tryParse(v) ?? 1;
                widget.onChanged();
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'Price', isDense: true),
              style: AppTextStyles.mono,
              onChanged: (v) {
                widget.item.price = double.tryParse(v) ?? 0;
                widget.onChanged();
              },
            ),
          ),
          IconButton(
            onPressed: widget.onRemove,
            icon: const Icon(Icons.close, size: 18, color: AppColors.faded),
            tooltip: 'Remove item',
          ),
        ],
      ),
    );
  }
}
