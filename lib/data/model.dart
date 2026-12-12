enum Kind { expense, income }

const categories = {
  Kind.expense: [
    'Food & Dining',
    'Shopping',
    'Transportation',
    'Bills & Utilities',
    'Entertainment',
    'Health',
    'Education',
    'Rent',
    'Other',
  ],
  Kind.income: [
    'Salary',
    'Freelance',
    'Business',
    'Investments',
    'Gifts',
    'Other',
  ],
};

DateTime monthOf(DateTime d) => DateTime(d.year, d.month);
String dateKey(DateTime d) => [
  d.year.toString().padLeft(4, '0'),
  d.month.toString().padLeft(2, '0'),
  d.day.toString().padLeft(2, '0'),
].join('-');

int? parseAmount(String value) {
  final s = value.trim();
  if (!RegExp(r'^\d{1,9}(\.\d{1,2})?$').hasMatch(s)) return null;
  final parts = s.split('.');
  final cents =
      int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
  return cents > 0 ? cents : null;
}

class Entry {
  const Entry(
    this.kind,
    this.cents,
    this.category,
    this.note,
    this.date, {
    this.id,
  });
  final Kind kind;
  final int cents;
  final String category, note;
  final DateTime date;
  final int? id;
  Map<String, Object> get fields => {
    'kind': kind.name,
    'cents': cents,
    'category': category,
    'note': note,
    'date': dateKey(date),
  };
  factory Entry.read(Map<String, Object?> r) => Entry(
    Kind.values.byName(r['kind'] as String),
    r['cents'] as int,
    r['category'] as String,
    r['note'] as String,
    DateTime.parse(r['date'] as String),
    id: r['id'] as int,
  );
}

class Totals {
  Totals(Iterable<Entry> rows) {
    for (final row in rows) {
      if (row.kind == Kind.income) {
        income += row.cents;
      } else {
        expense += row.cents;
      }
    }
  }
  int income = 0, expense = 0;
  int get net => income - expense;
}
