import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../data/ledger.dart';
import '../data/workbook.dart';
import 'design.dart';
import 'settings.dart';

class Analytics extends StatefulWidget {
  const Analytics({
    super.key,
    required this.store,
    required this.month,
    required this.onMonth,
    required this.onThemeModeChanged,
  });
  final Ledger store;
  final DateTime month;
  final ValueChanged<DateTime> onMonth;
  final Future<void> Function(ThemeMode) onThemeModeChanged;
  @override
  State<Analytics> createState() => _AnalyticsState();
}

class _AnalyticsState extends State<Analytics> {
  bool exporting = false;

  Future<void> _openSettings() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            SettingsScreen(onThemeModeChanged: widget.onThemeModeChanged),
      ),
    );
  }

  Future<void> export(BuildContext anchor) async {
    if (exporting) return;
    final box = anchor.findRenderObject() as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final month = widget.month, rows = widget.store.inMonth(month);
    setState(() => exporting = true);
    try {
      final bytes = await compute(_encode, (month, rows));
      final name = 'Pocket-Ledger-${dateKey(month).substring(0, 7)}.xlsx';
      if (!mounted) return;
      await Share.shareXFiles(
        [
          XFile.fromData(
            bytes,
            mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
          ),
        ],
        fileNameOverrides: [name],
        subject: name,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not export this month. Try again.'),
          ),
        );
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = LedgerPalette.of(context);
    final m = widget.month,
        rows = widget.store.inMonth(m),
        totals = Totals(rows);
    final byCategory = <String, int>{};
    for (final e in rows.where((e) => e.kind == Kind.expense)) {
      byCategory.update(
        e.category,
        (v) => v + e.cents,
        ifAbsent: () => e.cents,
      );
    }
    final sorted = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final months = List.generate(6, (i) => DateTime(m.year, m.month - 5 + i));
    final values = months
        .map((d) => Totals(widget.store.inMonth(d)).expense)
        .toList();
    final peak = values.fold(1, math.max);
    final top = math.max(1, math.max(totals.expense, totals.income));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Row(
          children: [
            const Expanded(child: Heading('Analytics')),
            IconButton(
              tooltip: 'Settings',
              onPressed: _openSettings,
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        SummaryCard(
          totals,
          month: m,
          onMonth: widget.onMonth,
          label: 'Net savings',
        ),
        const SectionTitle('Cash flow'),
        SheetCard(
          Column(
            children: [
              _bar(
                context,
                'Income',
                totals.income,
                totals.income / top,
                colors.jade,
              ),
              const SizedBox(height: 16),
              _bar(
                context,
                'Expenses',
                totals.expense,
                totals.expense / top,
                colors.clay,
              ),
            ],
          ),
        ),
        const SectionTitle('Expense breakdown'),
        SheetCard(
          sorted.isEmpty
              ? const Text('No expenses recorded this month.')
              : Column(
                  children: [
                    for (final e in sorted)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        child: _bar(
                          context,
                          '${e.key} · ${(100 * e.value / totals.expense).toStringAsFixed(0)}%',
                          e.value,
                          e.value / totals.expense,
                          colors.clay,
                        ),
                      ),
                  ],
                ),
        ),
        const SectionTitle('Spending trend'),
        SheetCard(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly expenses · PKR',
                style: TextStyle(color: colors.muted),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 6; i++)
                    Expanded(
                      child: Tooltip(
                        triggerMode: TooltipTriggerMode.tap,
                        message:
                            '${monthName(months[i])} · PKR ${money(values[i])}',
                        child: Semantics(
                          label:
                              '${monthName(months[i])}, expenses ${money(values[i])} rupees',
                          child: Column(
                            children: [
                              SizedBox(
                                height: 92,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    width: 24,
                                    height: values[i] == 0
                                        ? 2
                                        : math.max(3, 92 * values[i] / peak),
                                    decoration: BoxDecoration(
                                      color: i == 5 ? pine : colors.chartBar,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                DateFormat.MMM().format(months[i]),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (values.every((v) => v == 0))
                const Padding(
                  padding: EdgeInsets.only(top: 12),
                  child: Text('No expenses in these six months.'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Builder(
          builder: (anchor) => OutlinedButton.icon(
            onPressed: exporting ? null : () => export(anchor),
            icon: const Icon(Icons.ios_share),
            label: Text(
              exporting
                  ? 'Preparing workbook…'
                  : 'Export ${DateFormat.MMMM().format(m)} to Excel',
            ),
          ),
        ),
      ],
    );
  }

  Widget _bar(
    BuildContext context,
    String label,
    int value,
    double fraction,
    Color color,
  ) => Column(
    children: [
      Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            money(value),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: fraction,
        color: color,
        backgroundColor: LedgerPalette.of(context).background,
        minHeight: 7,
        borderRadius: BorderRadius.circular(4),
      ),
    ],
  );
}

Uint8List _encode((DateTime, List<Entry>) args) =>
    buildWorkbook(args.$1, args.$2);
