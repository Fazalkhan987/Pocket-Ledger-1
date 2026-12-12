import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/ledger.dart';
import 'design.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({
    super.key,
    required this.rows,
    required this.month,
    required this.onMonth,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });
  final List<Entry> rows;
  final DateTime month;
  final ValueChanged<DateTime> onMonth;
  final VoidCallback onAdd;
  final ValueChanged<Entry> onEdit, onDelete;
  @override
  Widget build(BuildContext context) {
    final colors = LedgerPalette.of(context);
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      itemCount: 1 + (rows.isEmpty ? 1 : rows.length),
      itemBuilder: (context, i) {
        if (i == 0)
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SummaryCard(Totals(rows), month: month, onMonth: onMonth),
              SizedBox(height: 10),
              Row(
                children: [
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Transactions',
                      style: TextStyle(
                        fontSize: 16,
                        color: colors.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text('${rows.length}', style: TextStyle(color: colors.muted)),
                ],
              ),
            ],
          );
        if (rows.isEmpty)
          return SheetCard(
            Column(
              children: [
                CircleAvatar(
                  backgroundColor: colors.background,
                  child: Icon(Icons.receipt_long_outlined, color: colors.pine),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your ledger is clear',
                  style: serif.copyWith(fontSize: 22),
                ),
                const SizedBox(height: 6),
                Text(
                  'No transactions in ${DateFormat.MMMM().format(month)}.',
                  textAlign: TextAlign.center,
                ),
                TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add transaction'),
                ),
              ],
            ),
          );
        final r = rows[i - 1], income = r.kind == Kind.income;
        final newDay = i == 1 || dateKey(rows[i - 2].date) != dateKey(r.date);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (newDay)
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 12, 0, 8),
                child: Text(
                  DateFormat('EEEE, d MMMM').format(r.date),
                  style: TextStyle(
                    color: colors.muted,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            Material(
              color: colors.surface,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => onEdit(r),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: income
                            ? colors.incomeTint
                            : colors.expenseTint,
                        child: Icon(
                          icons[r.category],
                          color: income ? colors.jade : colors.clay,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              r.note.isEmpty ? r.category : r.note,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              r.note.isEmpty
                                  ? (income ? 'Income' : 'Expense')
                                  : r.category,
                              style: TextStyle(
                                color: colors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${income ? '+' : '−'}${money(r.cents)}',
                              style: TextStyle(
                                color: income ? colors.jade : colors.clay,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Transaction options',
                        onSelected: (s) =>
                            s == 'edit' ? onEdit(r) : onDelete(r),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
        );
      },
    );
  }
}
