import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';
import '../../../domain/models/member.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/format.dart';
import '../../../utils/money.dart';
import '../../core/session_view_model.dart';
import '../../core/validators.dart';
import '../view_models/add_bill_view_model.dart';
import 'bill_category_icon.dart';

/// Route argument that opens [AddBillScreen] in edit mode: the bill and its
/// shares now (who splits it, and how much each member pays).
typedef EditBillArguments = ({Bill bill, List<BillShare> shares});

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

  /// True if the bill comes back every month (rent, internet...).
  bool _repeatMonthly = false;

  /// False: the bill is split evenly. True: every selected member's amount
  /// is typed in, e.g. when the bigger room pays more rent.
  bool _customSplit = false;

  /// The amount fields of the custom split, one per member, made when first
  /// needed. A member who is unticked keeps what was typed, in case they are
  /// ticked again.
  final _shareAmounts = <String, TextEditingController>{};

  TextEditingController _shareAmount(String memberId) =>
      _shareAmounts.putIfAbsent(memberId, TextEditingController.new);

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
    _repeatMonthly = bill.repeatsMonthly;
    _memberIds = {for (final share in edited.shares) share.memberId};
    // If the shares are not what an even split gives, the bill was split
    // with custom amounts; they are filled in by didChangeDependencies.
    final amounts = [for (final share in edited.shares) share.amountKurus];
    final even = splitEvenly(bill.amountKurus, amounts.length);
    _customSplit = !listEquals(amounts, even);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bill = widget.edited?.bill;
    if (bill != null && !_amountFilled) {
      final locale = Localizations.localeOf(context).languageCode;
      _amount.text = formatKurusForInput(bill.amountKurus, locale);
      if (_customSplit) {
        for (final share in widget.edited!.shares) {
          _shareAmount(share.memberId).text = formatKurusForInput(
            share.amountKurus,
            locale,
          );
        }
      }
      _amountFilled = true;
    }
  }

  /// So a later rebuild doesn't overwrite what the user typed.
  bool _amountFilled = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final controller in _shareAmounts.values) {
      controller.dispose();
    }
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

  /// Ids of the ticked members in house order, not in the order they were
  /// ticked.
  List<String> _selectedIds(List<Member> members) => [
    for (final member in members)
      if (_memberIds.contains(member.id)) member.id,
  ];

  /// Switches between an even and a custom split. When switching to custom
  /// for the first time, the fields start with the even split, so only the
  /// amounts that differ have to be changed.
  void _setCustomSplit(bool custom) {
    setState(() => _customSplit = custom);
    final total = parseKurus(_amount.text);
    final ids = _selectedIds(context.read<SessionViewModel>().members);
    final empty = ids.every((id) => _shareAmount(id).text.isEmpty);
    if (!custom || total == null || total <= 0 || ids.isEmpty || !empty) {
      return;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final amounts = splitEvenly(total, ids.length);
    for (var i = 0; i < ids.length; i++) {
      _shareAmount(ids[i]).text = formatKurusForInput(amounts[i], locale);
    }
  }

  /// The typed custom amounts of the ticked members, or null while one of
  /// them is empty or not a number.
  List<int>? _typedShareAmounts(List<String> ids) {
    final amounts = [for (final id in ids) parseKurus(_shareAmount(id).text)];
    if (amounts.contains(null)) return null;
    return amounts.cast<int>();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final members = context.read<SessionViewModel>().members;
    final l10n = AppLocalizations.of(context);
    final ids = _selectedIds(members);
    try {
      await context.read<AddBillViewModel>().save(
        title: _title.text,
        category: _category,
        amountKurus: parseKurus(_amount.text)!,
        dueDay: _dueDay,
        memberIds: ids,
        // The form checked that they add up to the bill.
        amountsKurus: _customSplit ? _typedShareAmounts(ids) : null,
        repeatMonthly: _repeatMonthly,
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

  /// One amount field per ticked member, and below them how much of the bill
  /// is still not shared. Saving is only allowed when that is zero.
  List<Widget> _customSplitFields(
    List<Member> members,
    AppLocalizations l10n,
    String locale,
  ) {
    final ids = _selectedIds(members);
    final total = parseKurus(_amount.text);
    final typed = _typedShareAmounts(ids);
    // Null while the total or a share can't be read yet.
    final left = (total == null || typed == null)
        ? null
        : total - sumKurus(typed);

    return [
      for (final member in members)
        if (_memberIds.contains(member.id))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextFormField(
              key: ValueKey('share-${member.id}'),
              controller: _shareAmount(member.id),
              decoration: InputDecoration(labelText: member.name),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) => _validateAmount(value, l10n),
              onChanged: (_) => setState(() {}),
            ),
          ),
      const SizedBox(height: 8),
      // FormField so a wrong total is shown like the other errors.
      FormField<void>(
        validator: (_) => (left == null || left == 0)
            ? null
            : l10n.shareAmountsMismatch(
                formatKurus(sumKurus(typed!), locale),
                formatKurus(total!, locale),
              ),
        builder: (field) {
          final theme = Theme.of(context);
          final String? text;
          if (field.errorText != null) {
            text = field.errorText;
          } else if (left == null || left == 0) {
            text = null;
          } else if (left > 0) {
            text = l10n.shareAmountsLeft(formatKurus(left, locale));
          } else {
            text = l10n.shareAmountsOver(formatKurus(-left, locale));
          }
          if (text == null) return const SizedBox.shrink();
          return Text(
            text,
            style: TextStyle(
              color: field.hasError
                  ? theme.colorScheme.error
                  : theme.colorScheme.onSurfaceVariant,
            ),
          );
        },
      ),
    ];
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
              // The custom split shows how much is left to share.
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event),
              title: Text(l10n.billDueDateLabel),
              subtitle: Text(formatDate(_dueDay.toUtc(), locale)),
              onTap: _pickDueDay,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.repeat),
              title: Text(l10n.repeatMonthlyLabel),
              subtitle: Text(l10n.repeatMonthlyHint),
              value: _repeatMonthly,
              onChanged: (value) => setState(() => _repeatMonthly = value),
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
            const SizedBox(height: 16),
            Text(
              l10n.billSplitLabel,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.billSplitEqual)),
                ButtonSegment(value: true, label: Text(l10n.billSplitCustom)),
              ],
              selected: {_customSplit},
              onSelectionChanged: (selection) =>
                  _setCustomSplit(selection.single),
            ),
            if (_customSplit) ..._customSplitFields(members, l10n, locale),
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
