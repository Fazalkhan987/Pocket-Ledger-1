import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/ledger.dart';

const paper = Color(0xfff6f6ef),
    ink = Color(0xff1f312c),
    pine = Color(0xff184c3b),
    jade = Color(0xff237350),
    clay = Color(0xffa34b3e),
    muted = Color(0xff5c6b63),
    line = Color(0xffdce1d6),
    lime = Color(0xffdbf0aa);

class LedgerPalette {
  const LedgerPalette({
    required this.background,
    required this.surface,
    required this.text,
    required this.muted,
    required this.line,
    required this.pine,
    required this.jade,
    required this.clay,
    required this.lime,
    required this.incomeTint,
    required this.expenseTint,
    required this.chartBar,
  });

  final Color background, surface, text, muted, line, pine, jade, clay, lime;
  final Color incomeTint, expenseTint, chartBar;

  static const light = LedgerPalette(
    background: paper,
    surface: Colors.white,
    text: ink,
    muted: Color(0xff5c6b63),
    line: Color(0xffdce1d6),
    pine: Color(0xff184c3b),
    jade: Color(0xff237350),
    clay: Color(0xffa34b3e),
    lime: Color(0xffdbf0aa),
    incomeTint: Color(0xffe6f0df),
    expenseTint: Color(0xfff3ece4),
    chartBar: Color(0xff9caf9c),
  );

  static const dark = LedgerPalette(
    background: Color(0xff121a16),
    surface: Color(0xff1c2822),
    text: Color(0xffe6eee8),
    muted: Color(0xffadbbb1),
    line: Color(0xff35443b),
    pine: Color(0xff184c3b),
    jade: Color(0xff8fcba5),
    clay: Color(0xffef9d8f),
    lime: Color(0xffdbf0aa),
    incomeTint: Color(0xff263b2e),
    expenseTint: Color(0xff3d2c28),
    chartBar: Color(0xff607b68),
  );

  static LedgerPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

String money(int cents) {
  final abs = cents.abs();
  return '${cents < 0 ? '−' : ''}${NumberFormat.decimalPattern('en_US').format(abs ~/ 100)}.${(abs % 100).toString().padLeft(2, '0')}';
}

String monthName(DateTime m) => DateFormat('MMMM yyyy').format(m);
const icons = <String, IconData>{
  'Food & Dining': Icons.restaurant_outlined,
  'Shopping': Icons.shopping_bag_outlined,
  'Transportation': Icons.directions_bus_outlined,
  'Bills & Utilities': Icons.bolt_outlined,
  'Entertainment': Icons.theaters_outlined,
  'Health': Icons.favorite_border,
  'Education': Icons.school_outlined,
  'Rent': Icons.home_outlined,
  'Other': Icons.more_horiz,
  'Salary': Icons.work_outline,
  'Freelance': Icons.draw_outlined,
  'Business': Icons.storefront,
  'Investments': Icons.show_chart,
  'Gifts': Icons.card_giftcard,
};
const serif = TextStyle(
  fontFamily: 'serif',
  fontWeight: FontWeight.w400,
  height: 1.12,
);

class Heading extends StatelessWidget {
  const Heading(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 18),
    child: Text(
      label,
      style: serif.copyWith(
        fontSize: 38,
        color: LedgerPalette.of(context).text,
      ),
    ),
  );
}

class SheetCard extends StatelessWidget {
  const SheetCard(
    this.child, {
    super.key,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) {
    final colors = LedgerPalette.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final colors = LedgerPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: serif.copyWith(fontSize: 25, color: colors.text),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class MonthPicker extends StatelessWidget {
  const MonthPicker(this.month, this.change, {super.key});
  final DateTime month;
  final ValueChanged<DateTime> change;

  @override
  Widget build(BuildContext context) {
    final now = monthOf(DateTime.now());
    return Tooltip(
      message: 'Select month and year',
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: .45)),
          backgroundColor: Colors.white.withValues(alpha: .08),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          visualDensity: VisualDensity.compact,
        ),
        icon: const Icon(Icons.calendar_month_outlined, size: 17),
        label: Text(DateFormat('MMM yyyy').format(month)),
        onPressed: () async {
          var year = month.year;
          final selectedMonth = await showDialog<DateTime>(
            context: context,
            builder: (dialog) => StatefulBuilder(
              builder: (dialog, update) => AlertDialog(
                title: const Text('Select month and year'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButton<int>(
                        value: year,
                        isExpanded: true,
                        menuMaxHeight: 320,
                        items: [
                          for (var y = now.year; y >= 1900; y--)
                            DropdownMenuItem(
                              value: y,
                              child: Text(y.toString()),
                            ),
                        ],
                        onChanged: (y) {
                          if (y != null) update(() => year = y);
                        },
                      ),
                      Wrap(
                        spacing: 4,
                        children: [
                          for (var i = 1; i <= 12; i++)
                            TextButton(
                              onPressed: DateTime(year, i).isAfter(now)
                                  ? null
                                  : () =>
                                        Navigator.pop(dialog, DateTime(year, i)),
                              child: Text(
                                DateFormat.MMM().format(DateTime(year, i)),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialog),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          );
          if (context.mounted && selectedMonth != null) {
            change(monthOf(selectedMonth));
          }
        },
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard(
    this.totals, {
    super.key,
    required this.month,
    required this.onMonth,
    this.label = 'Monthly balance',
  });
  final Totals totals;
  final DateTime month;
  final ValueChanged<DateTime> onMonth;
  final String label;
  @override
  Widget build(BuildContext context) {
    final colors = LedgerPalette.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.pine,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -53,
            right: -46,
            child: Transform.rotate(
              angle: -.45,
              child: SizedBox(
                width: 160,
                height: 160,
                child: CustomPaint(painter: _Rings()),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    MonthPicker(month, onMonth),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          money(totals.net),
                          style: serif.copyWith(
                            color: Colors.white,
                            fontSize: 46,
                          ),
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 8, bottom: 5),
                      child: Text(
                        'PKR',
                        style: TextStyle(
                          color: lime,
                          letterSpacing: 1.5,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(height: 1, color: Color(0xff507462)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _part(
                        'Income',
                        totals.income,
                        Icons.south_west,
                        lime,
                      ),
                    ),
                    Expanded(
                      child: _part(
                        'Expenses',
                        totals.expense,
                        Icons.north_east,
                        colors.clay,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _part(String label, int value, IconData icon, Color tint) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 14, color: tint),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: tint, fontSize: 13)),
        ],
      ),
      const SizedBox(height: 5),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          money(value),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );
}

class _Rings extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0xff3b6752)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 10; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(s.width * .52, s.height * .54),
          width: 60 + i * 10,
          height: 115 + i * 10,
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Rings oldDelegate) => false;
}
