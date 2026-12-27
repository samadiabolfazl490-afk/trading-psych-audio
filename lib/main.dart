import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const TradingPsychApp());
}

enum AppThemeMode { light, gray, dark }

class Chapter {
  final String title;
  final int estimatedMinutes;
  final String content;

  const Chapter({
    required this.title,
    required this.estimatedMinutes,
    required this.content,
  });
}

class Book {
  final String id;
  final String title;
  final String author;
  final int estimatedHours;
  final List<Chapter> chapters;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.estimatedHours,
    required this.chapters,
  });
}

const List<Book> booksCatalog = [
  Book(
    id: 'trading_in_the_zone',
    title: 'معامله در منطقه',
    author: 'مارک داگلاس',
    estimatedHours: 8,
    chapters: [
      Chapter(
        title: 'فصل ۱: مسیر موفقیت',
        estimatedMinutes: 25,
        content: 'موفقیت پایدار در بازار از پذیرش احتمال و حذف نیاز به پیش‌بینی قطعی شروع می‌شود.',
      ),
      Chapter(
        title: 'فصل ۲: پذیرش ریسک',
        estimatedMinutes: 30,
        content: 'وقتی ریسک معامله را پیش از ورود بپذیرید، ترس و تردید جای خود را به اجرا می‌دهد.',
      ),
    ],
  ),
  Book(
    id: 'disciplined_trader',
    title: 'معامله‌گر منضبط',
    author: 'مارک داگلاس',
    estimatedHours: 10,
    chapters: [
      Chapter(
        title: 'فصل ۱: شکستن قوانین',
        estimatedMinutes: 35,
        content: 'بیشتر خطاهای معاملاتی از کمبود تحلیل نیست، از تداخل باورهای قدیمی با لحظه ورود است.',
      ),
    ],
  ),
  Book(
    id: 'trading_for_a_living_psych',
    title: 'معامله برای امرار معاش (ذهنیت)',
    author: 'الکساندر الدر',
    estimatedHours: 4,
    chapters: [
      Chapter(
        title: 'فصل ۱: خودکنترلی',
        estimatedMinutes: 20,
        content: 'انضباط در حد ضرر و اندازه پوزیشن، ستون اصلی بقا در نوسانات شدید است.',
      ),
    ],
  ),
  Book(
    id: 'mental_game_of_trading',
    title: 'بازی ذهنی ترید',
    author: 'جرد تندلر',
    estimatedHours: 7,
    chapters: [
      Chapter(
        title: 'فصل ۱: ریشه‌ی تیلت',
        estimatedMinutes: 28,
        content: 'تیلت زمانی اوج می‌گیرد که خطاهای تکنیکال را با هویت شخصی معامله‌گر گره بزنید.',
      ),
    ],
  ),
  Book(
    id: 'best_loser_wins',
    title: 'برنده بهترین بازنده است',
    author: 'تام هوگارد',
    estimatedHours: 6,
    chapters: [
      Chapter(
        title: 'فصل ۱: پذیرش باخت سریع',
        estimatedMinutes: 22,
        content: 'معامله‌گر حرفه‌ای باخت کوچک را به‌عنوان هزینه داده می‌پذیرد و در بردها متوقف نمی‌شود.',
      ),
    ],
  ),
];

class TradingPsychApp extends StatefulWidget {
  const TradingPsychApp({super.key});

  @override
  State<TradingPsychApp> createState() => _TradingPsychAppState();
}

class _TradingPsychAppState extends State<TradingPsychApp> {
  AppThemeMode _themeMode = AppThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final idx = prefs.getInt('theme_mode') ?? AppThemeMode.dark.index;
    if (mounted) {
      setState(() => _themeMode = AppThemeMode.values[idx.clamp(0, 2)]);
    }
  }

  Future<void> _cycleTheme() async {
    final next = AppThemeMode.values[(_themeMode.index + 1) % 3];
    setState(() => _themeMode = next);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_mode', next.index);
  }

  ThemeData _buildTheme() {
    switch (_themeMode) {
      case AppThemeMode.light:
        return ThemeData.light(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        );
      case AppThemeMode.gray:
        return ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: const Color(0xFF25292E),
          cardColor: const Color(0xFF32373E),
        );
      case AppThemeMode.dark:
        return ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: Colors.black,
          cardColor: const Color(0xFF121212),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: LibraryPage(onCycleTheme: _cycleTheme),
      ),
    );
  }
}

class LibraryPage extends StatelessWidget {
  final VoidCallback onCycleTheme;
  const LibraryPage({super.key, required this.onCycleTheme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('کتاب‌های روانشناسی ترید'),
        actions: [
          IconButton(
            onPressed: onCycleTheme,
            icon: const Icon(Icons.contrast),
            tooltip: 'تم',
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: booksCatalog.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final book = booksCatalog[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: const Icon(Icons.menu_book_rounded, size: 36),
              title: Text(book.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${book.author}  •  ~${book.estimatedHours} ساعت'),
              trailing: const Icon(Icons.chevron_left),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: ChaptersPage(book: book),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class ChaptersPage extends StatelessWidget {
  final Book book;
  const ChaptersPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: book.chapters.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final ch = book.chapters[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.play_circle_fill, size: 32),
              title: Text(ch.title),
              subtitle: Text('~${ch.estimatedMinutes} دقیقه'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Directionality(
                      textDirection: TextDirection.rtl,
                      child: PlayerPage(bookTitle: book.title, chapter: ch),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class PlayerPage extends StatefulWidget {
  final String bookTitle;
  final Chapter chapter;
  const PlayerPage({super.key, required this.bookTitle, required this.chapter});

  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  final FlutterTts _tts = FlutterTts();
  bool _playing = false;
  double _rate = 0.5;

  @override
  void initState() {
    super.initState();
    _setup();
  }

  Future<void> _setup() async {
    final prefs = await SharedPreferences.getInstance();
    _rate = prefs.getDouble('tts_rate') ?? 0.5;
    await _tts.setLanguage('fa-IR');
    await _tts.setSpeechRate(_rate);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _playing = false);
    });
    if (mounted) setState(() {});
    await _toggle();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _tts.stop();
      if (mounted) setState(() => _playing = false);
    } else {
      await _tts.setSpeechRate(_rate);
      if (mounted) setState(() => _playing = true);
      await _tts.speak(widget.chapter.content);
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.bookTitle)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              widget.chapter.title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  widget.chapter.content,
                  style: const TextStyle(fontSize: 17, height: 1.9),
                ),
              ),
            ),
            Slider(
              min: 0.3,
              max: 0.85,
              value: _rate,
              onChanged: (v) async {
                setState(() => _rate = v);
                await _tts.setSpeechRate(v);
                final prefs = await SharedPreferences.getInstance();
                await prefs.setDouble('tts_rate', v);
              },
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _toggle,
                icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
                label: Text(_playing ? 'توقف' : 'ادامه خواندن'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
