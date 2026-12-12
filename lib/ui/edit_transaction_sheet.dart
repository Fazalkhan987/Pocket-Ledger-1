import 'package:flutter/material.dart';

import '../data/ledger.dart';
import 'design.dart';
import 'transaction_form.dart';

class EditTransactionSheet extends StatelessWidget {
  const EditTransactionSheet({
    super.key,
    required this.store,
    required this.entry,
  });

  final Ledger store;
  final Entry entry;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = (media.size.height - media.viewInsets.bottom) * .9;
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: height,
        child: Material(
          color: LedgerPalette.of(context).surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: LedgerPalette.of(context).muted,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Expanded(
                child: TransactionForm(
                  store: store,
                  entry: entry,
                  onSaved: (date) => Navigator.of(context).pop(date),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
