import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/format.dart';
import '../../core/session_view_model.dart';
import '../../core/validators.dart';
import '../view_models/add_bill_view_model.dart';
import 'bill_category_icon.dart';

/// Route argument that opens [AddBillScreen] in edit mode: the bill and the
/// members who split it now.
typedef EditBillArguments = ({Bill bill, Set<String> memberIds});

/// Form to add rent or a bill to the current house, or to edit one.
///
/// Pops back after saving; the screen that opened it then loads again.
class AddBillScreen extends StatelessWidget {
  const AddBillScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<SessionViewModel>();
    final edited =
        ModalRoute.of(context)!.settings.arguments as EditBillArguments?;

    return ChangeNotifierProvider(
      create: (context) => AddBillViewModel(
        context.read<BillRepository>(),
        houseId: session.house!.id,
        createdBy: session.currentMember!.id,
        editedBill: edited?.bill,
      ),
      child: _AddBillForm(edited: edited),
    );
  }
}

class _AddBillForm extends StatefulWidget {
  const _AddBillForm({this.edited});

  /// Null when adding a new bill.
  final EditBillArguments? edited;

  @override
  State<_AddBillForm> createState() => _AddBillFormState();
}

class _AddBillFormState extends State<_AddBillForm> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  BillCategory _category = BillCategory.electricity;
  DateTime _dueDay = DateUtils.dateOnly(DateTime.now());

  /// Ids of the members who split the bill. Everyone is selected at first.
  late final Set<String> _memberIds;

  @override
  void initState() {
    super.initState();
    final edited = widget.edited;
    if (edited == null) {
      final members = context.read<SessionViewModel>().members;
      _memberIds = {for (final member in members) member.id};
      return;
    }
    // Edit mode: start with the bill as it is now. The amount is filled in
    // by didChangeDependencies, because it needs the language.
    final bill = edited.bill;
    _title.text = bill.title;
    _category = bill.category;
    _dueDay = DateUtils.dateOnly(bill.dueDate.toLocal());
    _memberIds = {...edited.memberIds};
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bill = widget.edited?.bill;
    if (bill != null && !_amountFilled) {
      final locale = Localizations.localeOf(context).languageCode;
      _amount.text = formatKurusForInput(bill.amountKurus, locale);
      _amountFilled = true;
    }
  }

  /// So a later rebuild doesn't overwrite what the user typed.
  bool _amountFilled = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDueDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _dueDay = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final members = context.read<SessionViewModel>().members;
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<AddBillViewModel>().save(
        title: _title.text,
        category: _category,
        amountKurus: parseKurus(_amount.text)!,
        dueDay: _dueDay,
        // Keep the members in house order, not in the order they were ticked.
        memberIds: [
          for (final member in members)
            if (_memberIds.contains(member.id)) member.id,
        ],
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }

  String? _validateAmount(String? value, AppLocalizations l10n) {
    if (requiredField(value, l10n) case final error?) return error;
    final kurus = parseKurus(value!);
    if (kurus == null) return l10n.amountInvalid;
    if (kurus <= 0) return l10n.amountNotPositive;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final members = context.watch<SessionViewModel>().members;
    final isSaving = context.watch<AddBillViewModel>().isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.edited == null ? l10n.addBillTitle : l10n.editBillTitle,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: InputDecoration(
                labelText: l10n.billTitleLabel,
                hintText: l10n.billTitleHint,
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => requiredField(value, l10n),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<BillCategory>(
              initialValue: _category,
              decoration: InputDecoration(labelText: l10n.billCategoryLabel),
              items: [
                for (final category in BillCategory.values)
                  DropdownMenuItem(
                    value: category,
                    child: Row(
                      children: [
                        Icon(billCategoryIcon(category)),
                        const SizedBox(width: 12),
                        Text(billCategoryName(category, l10n)),
                      ],
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amount,
              decoration: InputDecoration(
                labelText: l10n.billAmountLabel,
                hintText: l10n.billAmountHint,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) => _validateAmount(value, l10n),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(l10n.billDueDateLabel),
              subtitle: Text(formatDate(_dueDay.toUtc(), locale)),
              onTap: _pickDueDay,
            ),
            const SizedBox(height: 8),
            // FormField so "nobody selected" is shown like the other errors.
            FormField<Set<String>>(
              validator: (_) =>
                  _memberIds.isEmpty ? l10n.noMemberSelected : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.billSharedByLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  for (final member in members)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(member.name),
                      value: _memberIds.contains(member.id),
                      onChanged: (checked) {
                        setState(() {
                          checked == true
                              ? _memberIds.add(member.id)
                              : _memberIds.remove(member.id);
                        });
                        field.didChange(_memberIds);
                      },
                    ),
                  if (field.errorText case final error?)
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: isSaving ? null : _submit,
              child: Text(l10n.saveButton),
            ),
          ],
        ),
      ),
    );
  }
}
