import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/ledger.dart';
import 'design.dart';

class Addscreen extends StatefulWidget {
  const Addscreen({
    super.key,
    required this.store,
    required this.onSaved,
    this.entry,
    });
    
  final Ledger store;
  final ValueChanged<DateTime> onSaved;
  final Entry? entry;


  @override
  State<Addscreen> createState() => _AddscreenState();
}

class _AddscreenState extends State<Addscreen> {
  
  final form = GlobalKey<FormState>();
  late final amount = TextEditingController(
    text: widget.entry == null
        ? ''
        : money(widget.entry!.cents).replaceAll(',', ''),
  );
  late final note = TextEditingController(text: widget.entry?.note);
  late Kind kind = widget.entry?.kind ?? Kind.expense;
  late String? category = widget.entry?.category;
  late DateTime date = widget.entry?.date ?? DateTime.now();
  bool busy = false, showCategoryError = false;
  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (busy) return;
    setState(() => showCategoryError = category == null);
    if (!form.currentState!.validate() || category == null) return;
    FocusScope.of(context).unfocus();
    setState(() => busy = true);
    try {
      await widget.store.save(
        Entry(
          kind,
          parseAmount(amount.text)!,
          category!,
          note.text.trim(),
          date,
          id: widget.entry?.id,
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.entry == null ? 'Transaction saved' : 'Changes saved',
          ),
        ),
      );
      widget.onSaved(date);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save this transaction. Please try again.'),
          ),
        );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final colors = LedgerPalette.of(context);
    return Form(
      key: form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Heading(
            widget.entry == null ? 'Add transaction' : 'Edit transaction',
          ),
          SegmentedButton<Kind>(
            segments: const [
              ButtonSegment(
                value: Kind.expense,
                label: Text('Expense'),
                icon: Icon(Icons.north_east),
              ),
              ButtonSegment(
                value: Kind.income,
                label: Text('Income'),
                icon: Icon(Icons.south_west),
              ),
            ],
            selected: {kind},
            showSelectedIcon: false,
            onSelectionChanged: busy
                ? null
                : (s) => setState(() {
                    kind = s.first;
                    category = null;
                    showCategoryError = false;
                  }),
          ),
          const SizedBox(height: 18),
          SheetCard(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Amount',
                  style: TextStyle(
                    color: colors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextFormField(
                  controller: amount,
                  enabled: !busy,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: serif.copyWith(fontSize: 36, color: colors.text),
                  maxLength: 12,
                  decoration: const InputDecoration(
                    hintText: '0.00',
                    suffixText: 'PKR',
                    counterText: '',
                    border: InputBorder.none,
                  ),
                  validator: (v) => parseAmount(v ?? '') == null
                      ? 'Enter a positive amount with up to 2 decimal places.'
                      : null,
                ),
              ],
            ),
          ),
          const SectionTitle('Category'),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final c in categories[kind]!)
                ChoiceChip(
                  selected: category == c,
                  label: Text(c),
                  avatar: Icon(icons[c], size: 16),
                  showCheckmark: false,
                  onSelected: busy
                      ? null
                      : (_) => setState(() {
                          category = c;
                          showCategoryError = false;
                        }),
                        
                ),
            ],
          ),
          if (showCategoryError)
            Text('Choose a category.', style: TextStyle(color: colors.clay)),
          const SizedBox(height: 22),
          TextFormField(
            controller: note,
            enabled: !busy,
            maxLength: 250,
            maxLines: 2,
            minLines: 1,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'What was it for?',
              border: OutlineInputBorder(),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Transaction date'),
            subtitle: Text(DateFormat.yMMMMd().format(date)),
            trailing: const Icon(Icons.chevron_right),
            onTap: busy
                ? null
                : () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(1900),
                      lastDate: DateTime.now(),
                    );
                    if (d != null && mounted) setState(() => date = d);
                  },
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: busy ? null : save,
            icon: const Icon(Icons.check),
            label: Text(
              busy
                  ? 'Saving…'
                  : widget.entry == null
                  ? 'Save transaction'
                  : 'Save changes',
            ),
          ),
        ],
      ),
    );
  }
}
