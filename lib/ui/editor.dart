import 'package:flutter/material.dart';

import '../data/ledger.dart';
import 'transaction_form.dart';

class Editor extends StatelessWidget {
  const Editor({super.key, required this.store, required this.onSaved});

  final Ledger store;
  final ValueChanged<DateTime> onSaved;

  @override
  Widget build(BuildContext context) => TransactionForm(
    store: store,
    onSaved: onSaved,
  );
}
