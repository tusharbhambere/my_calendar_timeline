import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Calendar Timeline',
    theme: ThemeData(colorSchemeSeed: Colors.teal),
    darkTheme: ThemeData(
      colorSchemeSeed: Colors.teal,
      brightness: Brightness.dark,
    ),
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('en'), Locale('es'), Locale('ar')],
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final DateTime _today;
  late DateTime _selectedDate;
  late final List<DateTime> _events;
  bool _showYears = true;
  bool _compact = false;
  int _resetRevision = 0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _today = DateTime(now.year, now.month, now.day);
    _selectedDate = _today;
    _events = [
      _today,
      DateTime(now.year, now.month, now.day + 2),
      DateTime(now.year, now.month, now.day + 2),
      DateTime(now.year, now.month, now.day + 4),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Scaffold(
      appBar: AppBar(title: const Text('Calendar Timeline')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Choose a date', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  const Text(
                    'Browse months and years, then select a day. Dots mark dates with events.',
                  ),
                  const SizedBox(height: 24),
                  CalendarTimeline(
                    key: ValueKey(_resetRevision),
                    initialDate: _selectedDate,
                    firstDate: DateTime(_today.year - 1),
                    lastDate: DateTime(_today.year + 4, 12, 31),
                    onDateSelected: (date) =>
                        setState(() => _selectedDate = date),
                    isContainDots: _events,
                    showYears: _showYears,
                    shrink: _compact,
                    locale: locale,
                    backIcon: const BackButtonIcon(),
                    forwardIcon: const Icon(Icons.arrow_forward),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      DateFormat.yMMMMEEEEd(locale).format(_selectedDate),
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonalIcon(
                    onPressed: () => setState(() {
                      _selectedDate = _today;
                      _resetRevision++;
                    }),
                    icon: const Icon(Icons.today),
                    label: const Text('Back to today'),
                  ),
                  const SizedBox(height: 24),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show years'),
                    value: _showYears,
                    onChanged: (value) => setState(() => _showYears = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Compact calendar'),
                    value: _compact,
                    onChanged: (value) => setState(() => _compact = value),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
