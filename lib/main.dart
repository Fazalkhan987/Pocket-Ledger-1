import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/ledger.dart';
import 'ui/analytics.dart';
import 'ui/dashboard.dart';
import 'ui/design.dart';
import 'ui/edit_transaction_sheet.dart';
import 'ui/editor.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PocketLedger());
}

class PocketLedger extends StatefulWidget {
  const PocketLedger({super.key});
  @override
  State<PocketLedger> createState() => _PocketLedgerState();
}

class _PocketLedgerState extends State<PocketLedger> {
  static const _themePreferenceKey = 'theme_mode';
  ThemeMode themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedMode = preferences.getString(_themePreferenceKey);
      if (!mounted) return;
      setState(() {
        themeMode = savedMode == 'dark' ? ThemeMode.dark : ThemeMode.light;
      });
    } catch (error) {
      debugPrint('Could not load the saved theme preference: $error');
    }
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _themePreferenceKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
    if (!saved) throw StateError('The theme preference could not be saved.');
    if (mounted) setState(() => themeMode = mode);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pocket Ledger',
    debugShowCheckedModeBanner: false,
    themeMode: themeMode,
    theme: _buildTheme(Brightness.light),
    darkTheme: _buildTheme(Brightness.dark),
    home: _Startup(onThemeModeChanged: _setThemeMode),
  );

  ThemeData _buildTheme(Brightness brightness) {
    final colors = brightness == Brightness.dark
        ? LedgerPalette.dark
        : LedgerPalette.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: pine,
        brightness: brightness,
        primary: colors.pine,
        secondary: colors.jade,
        surface: colors.background,
        onSurface: colors.text,
        error: colors.clay,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      dividerTheme: DividerThemeData(color: colors.line),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: brightness == Brightness.dark
            ? const Color(0xff354b3c)
            : lime,
        side: BorderSide(color: colors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        indicatorColor: brightness == Brightness.dark
            ? const Color(0xff354b3c)
            : const Color(0xffe6efdd),
      ),
    );
  }
}

class _Startup extends StatefulWidget {
  const _Startup({required this.onThemeModeChanged});
  final Future<void> Function(ThemeMode) onThemeModeChanged;
  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late Future<Ledger> opening = Ledger.open();
  @override
  Widget build(BuildContext context) => FutureBuilder<Ledger>(
    future: opening,
    builder: (context, s) {
      if (s.hasData) {
        return LedgerHome(
          store: s.requireData,
          onThemeModeChanged: widget.onThemeModeChanged,
        );
      }
      return Scaffold(
        body: Center(
          child: s.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Your ledger could not be opened.'),
                    TextButton(
                      onPressed: () => setState(() => opening = Ledger.open()),
                      child: const Text('Try again'),
                    ),
                  ],
                )
              : const CircularProgressIndicator(),
        ),
      );
    },
  );
}

class LedgerHome extends StatefulWidget {
  const LedgerHome({
    super.key,
    required this.store,
    required this.onThemeModeChanged,
  });
  final Ledger store;
  final Future<void> Function(ThemeMode) onThemeModeChanged;
  @override
  State<LedgerHome> createState() => _LedgerHomeState();
}

class _LedgerHomeState extends State<LedgerHome> {
  int page = 0, formVersion = 0;
  DateTime month = monthOf(DateTime.now());
  void afterSave(DateTime date) => setState(() {
    month = monthOf(date);
    page = 0;
    formVersion++;
  });
  void selectMonth(DateTime m) => setState(() => month = m);
  _titleForPage() {
    switch (page) {
      case 0:
        return 'Pocket Ledger';
      case 1:
        return 'Add Transaction';
      case 2:
        return 'Analytics';
      default:
        throw StateError('Unknown page index: $page');
    }
  }
  
  Future<void> edit(Entry e) async {
    final date = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditTransactionSheet(
        store: widget.store,
        entry: e,
        ),
    );
    if (date != null && mounted) selectMonth(monthOf(date));
  }

  Future<void> remove(Entry e) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: Text(
          'Remove the PKR ${money(e.cents)} ${e.category.toLowerCase()} entry from your ledger?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep transaction'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: clay),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await widget.store.remove(e.id!);
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Transaction deleted')));
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not delete this transaction. Try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: pine,
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.menu_book_rounded,
                        size: 20,
                        color: lime,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Text(
                      _titleForPage(),
                      style: TextStyle(
                        color: LedgerPalette.of(context).text,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -.5,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: LedgerPalette.of(context).line),
              Expanded(
                child: ListenableBuilder(
                  listenable: widget.store,
                  builder: (_, __) => IndexedStack(
                    index: page,
                    children: [
                      Dashboard(
                        rows: widget.store.inMonth(month),
                        month: month,
                        onMonth: selectMonth,
                        onAdd: () => setState(() => page = 1),
                        onEdit: edit,
                        onDelete: remove,
                      ),
                      Editor(
                        key: ValueKey(formVersion),
                        store: widget.store,
                        onSaved: afterSave,
                      ),
                      Analytics(
                        store: widget.store,
                        month: month,
                        onMonth: selectMonth,
                        onThemeModeChanged: widget.onThemeModeChanged,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: LedgerPalette.of(context).line)),
      ),
      child: NavigationBar(
        selectedIndex: page,
        onDestinationSelected: (i) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => page = i);
        },
        backgroundColor: LedgerPalette.of(context).surface,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: pine,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
            label: 'Add Transaction',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Analytics',
          ),
        ],
      ),
    ),
  );
}
