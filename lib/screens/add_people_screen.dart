import 'package:flutter/material.dart';
import '../models/bill.dart';
import '../models/person.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_panel.dart';
import 'assign_items_screen.dart';
import 'split_screen.dart';

class AddPeopleScreen extends StatefulWidget {
  final Bill bill;

  const AddPeopleScreen({super.key, required this.bill});

  @override
  State<AddPeopleScreen> createState() => _AddPeopleScreenState();
}

class _AddPeopleScreenState extends State<AddPeopleScreen> {
  late Bill _bill;
  final _nameController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _bill = widget.bill;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addPerson() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _bill.people.add(Person(name: name));
      _nameController.clear();
    });
    _focusNode.requestFocus();
  }

  void _removePerson(Person person) {
    setState(() {
      _bill.people.remove(person);
      for (final item in _bill.items) {
        item.assignedTo.remove(person.id);
      }
    });
  }

  void _continue() {
    if (_bill.people.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least 2 people to split with.')),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _bill.splitMode == SplitMode.itemized
            ? AssignItemsScreen(bill: _bill)
            : SplitScreen(bill: _bill),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("WHO'S SPLITTING?")),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildSplitModeToggle(),
                  const SizedBox(height: 20),
                  ReceiptPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _nameController,
                                focusNode: _focusNode,
                                autofocus: true,
                                decoration: const InputDecoration(
                                  hintText: 'Type a name…',
                                ),
                                onSubmitted: (_) => _addPerson(),
                                textInputAction: TextInputAction.done,
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton(
                              onPressed: _addPerson,
                              child: const Icon(Icons.add, size: 20),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        if (_bill.people.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text(
                              'No one added yet.',
                              style: AppTextStyles.sans
                                  .copyWith(color: AppColors.faded),
                            ),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _bill.people.map((person) {
                              return Chip(
                                label: Text(person.name,
                                    style: AppTextStyles.sans),
                                backgroundColor: AppColors.paperShade,
                                side: const BorderSide(
                                    color: AppColors.hairline),
                                deleteIcon: const Icon(Icons.close, size: 16),
                                onDeleted: () => _removePerson(person),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _continue,
                      child: Text(_bill.splitMode == SplitMode.itemized
                          ? 'Continue to assign items'
                          : 'See the split'),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSplitModeToggle() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.hairline),
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: 'Itemized split',
              selected: _bill.splitMode == SplitMode.itemized,
              onTap: () =>
                  setState(() => _bill.splitMode = SplitMode.itemized),
            ),
          ),
          Expanded(
            child: _ModeButton(
              label: 'Split evenly',
              selected: _bill.splitMode == SplitMode.even,
              onTap: () => setState(() => _bill.splitMode = SplitMode.even),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeButton({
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
        padding: const EdgeInsets.symmetric(vertical: 10),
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
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
