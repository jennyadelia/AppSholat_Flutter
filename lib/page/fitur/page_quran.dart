import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';

class PageQuran extends StatefulWidget {
  const PageQuran({super.key});
  @override
  State<PageQuran> createState() => _PageQuranState();
}

class _PageQuranState extends State<PageQuran>
    with SingleTickerProviderStateMixin {
  String query = '';
  final Color primaryGreen = const Color(0xFF526B45);
  late TabController _tabController;

  // Status Download
  Set<int> _downloadedSurahs = {};
  Set<int> _downloadedJuzs = {};
  late SharedPreferences _prefs;

  // Data Bookmark
  List<BookmarkModel> _bookmarks = [];

  // Kamus Data Nama Surah
  static const List<String> namaSurah = [
    'Al-Fatihah',
    'Al-Baqarah',
    'Ali \'Imran',
    'An-Nisa\'',
    'Al-Ma\'idah',
    'Al-An\'am',
    'Al-A\'raf',
    'Al-Anfal',
    'At-Taubah',
    'Yunus',
    'Hud',
    'Yusuf',
    'Ar-Ra\'d',
    'Ibrahim',
    'Al-Hijr',
    'An-Nahl',
    'Al-Isra\'',
    'Al-Kahf',
    'Maryam',
    'Ta-Ha',
    'Al-Anbiya\'',
    'Al-Hajj',
    'Al-Mu\'minun',
    'An-Nur',
    'Al-Furqan',
    'Asy-Syu\'ara\'',
    'An-Naml',
    'Al-Qasas',
    'Al-\'Ankabut',
    'Ar-Rum',
    'Luqman',
    'As-Sajdah',
    'Al-Ahzab',
    'Saba\'',
    'Fatir',
    'Yasin',
    'As-Saffat',
    'Sad',
    'Az-Zumar',
    'Ghafir',
    'Fussilat',
    'Asy-Syura',
    'Az-Zukhruf',
    'Ad-Dukhan',
    'Al-Jasiyah',
    'Al-Ahqaf',
    'Muhammad',
    'Al-Fath',
    'Al-Hujurat',
    'Qaf',
    'Az-Zariyat',
    'At-Tur',
    'An-Najm',
    'Al-Qamar',
    'Ar-Rahman',
    'Al-Waqi\'ah',
    'Al-Hadid',
    'Al-Mujadilah',
    'Al-Hasyr',
    'Al-Mumtahanah',
    'As-Saff',
    'Al-Jumu\'ah',
    'Al-Munafiqun',
    'At-Tagabun',
    'At-Talaq',
    'At-Tahrim',
    'Al-Mulk',
    'Al-Qalam',
    'Al-Haqqah',
    'Al-Ma\'arij',
    'Nuh',
    'Al-Jinn',
    'Al-Muzzammil',
    'Al-Muddassir',
    'Al-Qiyamah',
    'Al-Insan',
    'Al-Mursalat',
    'An-Naba\'',
    'An-Nazi\'at',
    '\'Abasa',
    'At-Takwir',
    'Al-Infitar',
    'Al-Mutaffifin',
    'Al-Insyiqaq',
    'Al-Buruj',
    'At-Tariq',
    'Al-A\'la',
    'Al-Gasyiyah',
    'Al-Fajr',
    'Al-Balad',
    'Asy-Syams',
    'Al-Lail',
    'Ad-Duha',
    'Asy-Syarh',
    'At-Tin',
    'Al-\'Alaq',
    'Al-Qadr',
    'Al-Bayyinah',
    'Az-Zalzalah',
    'Al-\'Adiyat',
    'Al-Qari\'ah',
    'At-Takasur',
    'Al-\'Asr',
    'Al-Humazah',
    'Al-Fil',
    'Quraisy',
    'Al-Ma\'un',
    'Al-Kausar',
    'Al-Kafirun',
    'An-Nasr',
    'Al-Lahab',
    'Al-Ikhlas',
    'Al-Falaq',
    'An-Nas',
  ];

  static const List<String> namaSurahArab = [
    'الفاتحة',
    'البقرة',
    'آل عمران',
    'النساء',
    'المائدة',
    'الأنعام',
    'الأعراف',
    'الأنفال',
    'التوبة',
    'يونس',
    'هود',
    'يوسف',
    'الرعد',
    'إبراهيم',
    'الحجر',
    'النحل',
    'الإسراء',
    'الكهف',
    'مريم',
    'طه',
    'الأنبياء',
    'الحج',
    'المؤمنون',
    'النور',
    'الفرقان',
    'الشعراء',
    'النمل',
    'القصص',
    'العنكبوت',
    'الروم',
    'لقمان',
    'السجدة',
    'الأحزاب',
    'سبأ',
    'فاطر',
    'يس',
    'الصافات',
    'ص',
    'الزمر',
    'غافر',
    'فصلت',
    'الشورى',
    'الزخرف',
    'الدخان',
    'الجاثية',
    'الأحقاف',
    'محمد',
    'الفتح',
    'الحجرات',
    'ق',
    'الذاريات',
    'الطور',
    'النجم',
    'القمر',
    'الرحمن',
    'الواقعة',
    'الحديد',
    'المجادلة',
    'الحشر',
    'الممتحنة',
    'الصف',
    'الجمعة',
    'المنافقون',
    'التغابن',
    'الطلاق',
    'التحريم',
    'الملك',
    'القلم',
    'الحاقة',
    'المعارج',
    'نوح',
    'الجن',
    'المزمل',
    'المدثر',
    'القيامة',
    'الإنسان',
    'المرسلات',
    'النبأ',
    'النازعات',
    'عبس',
    'التكوير',
    'الانفطار',
    'المطففين',
    'الانشقاق',
    'البروج',
    'الطارق',
    'الأعلى',
    'الغاشية',
    'الفجر',
    'البلد',
    'الشمس',
    'الليل',
    'الضحى',
    'الشرح',
    'التين',
    'العلق',
    'القدر',
    'البينة',
    'الزلزلة',
    'العاديات',
    'القارعة',
    'التكاثر',
    'العصر',
    'الهمزة',
    'الفيل',
    'قريش',
    'الماعون',
    'الكوثر',
    'الكافرون',
    'النصر',
    'اللهب',
    'الإخلاص',
    'الفلق',
    'الناس',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    _prefs = await SharedPreferences.getInstance();
    await _loadDownloadedState();
    await _loadBookmarks();
  }

  Future<void> _loadDownloadedState() async {
    setState(() {
      List<String>? savedSurahs = _prefs.getStringList('downloaded_surahs');
      List<String>? savedJuzs = _prefs.getStringList('downloaded_juzs');

      if (savedSurahs != null) {
        _downloadedSurahs = savedSurahs.map((e) => int.parse(e)).toSet();
      }
      if (savedJuzs != null) {
        _downloadedJuzs = savedJuzs.map((e) => int.parse(e)).toSet();
      }
    });
  }

  Future<void> _loadBookmarks() async {
    final data = await BookmarkHelper.getBookmarks();
    setState(() {
      _bookmarks = data;
    });
  }

  Future<void> _saveDownloadedState() async {
    List<String> listSurahs = _downloadedSurahs
        .map((e) => e.toString())
        .toList();
    List<String> listJuzs = _downloadedJuzs.map((e) => e.toString()).toList();
    await _prefs.setStringList('downloaded_surahs', listSurahs);
    await _prefs.setStringList('downloaded_juzs', listJuzs);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4),
      appBar: AppBar(
        title: const Text(
          'Baca Al-Qur’an',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: primaryGreen,
          indicatorWeight: 3,
          labelColor: primaryGreen,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
          tabs: const [
            Tab(text: 'SURAH'),
            Tab(text: 'JUZ'),
            Tab(text: 'BOOKMARK'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildSurahTab(), _buildJuzTab(), _buildBookmarkTab()],
      ),
    );
  }

  // ==========================================
  // TAB 1: DAFTAR SURAH
  // ==========================================
  Widget _buildSurahTab() {
    final surahs = List<int>.generate(quran.totalSurahCount, (i) => i + 1)
        .where((number) {
          final name = namaSurah[number - 1].toLowerCase();
          final english = quran.getSurahNameEnglish(number).toLowerCase();
          return name.contains(query.toLowerCase()) ||
              english.contains(query.toLowerCase()) ||
              '$number'.contains(query);
        })
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
                hintText: 'Cari nama atau nomor surah...',
                hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            itemCount: surahs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final number = surahs[index];
              final isDownloaded = _downloadedSurahs.contains(number);

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => _SurahDetailPage(surahNumber: number),
                        ),
                      );
                      // Refresh bookmark tab setelah kembali dari baca
                      _loadBookmarks();
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          _buildStarNumber(number),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  namaSurah[number - 1],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Color(0xFF1F1F1F),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${quran.getSurahNameEnglish(number)} • ${quran.getVerseCount(number)} ayat • ${quran.getPlaceOfRevelation(number)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            namaSurahArab[number - 1],
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.amiri(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (!isDownloaded)
                            IconButton(
                              icon: Icon(
                                Icons.download_rounded,
                                color: primaryGreen.withOpacity(0.7),
                              ),
                              onPressed: () async {
                                setState(() {
                                  _downloadedSurahs.add(number);
                                });
                                await _saveDownloadedState();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Surah ${namaSurah[number - 1]} disimpan.',
                                      ),
                                      backgroundColor: primaryGreen,
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                }
                              },
                            )
                          else
                            const SizedBox(width: 48),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==========================================
  // TAB 2: DAFTAR JUZ
  // ==========================================
  Widget _buildJuzTab() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      itemCount: 30,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final juzNumber = index + 1;
        final isDownloaded = _downloadedJuzs.contains(juzNumber);

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _JuzDetailPage(juzNumber: juzNumber),
                  ),
                );
                _loadBookmarks();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    _buildStarNumber(juzNumber),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Juz $juzNumber',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1F1F1F),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Buka Juz $juzNumber',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isDownloaded)
                      IconButton(
                        icon: Icon(
                          Icons.download_rounded,
                          color: primaryGreen.withOpacity(0.7),
                        ),
                        onPressed: () async {
                          setState(() {
                            _downloadedJuzs.add(juzNumber);
                          });
                          await _saveDownloadedState();

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Juz $juzNumber disimpan.'),
                                backgroundColor: primaryGreen,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          }
                        },
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // TAB 3: BOOKMARK
  // ==========================================
  Widget _buildBookmarkTab() {
    if (_bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada bookmark tersimpan.',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: _bookmarks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = _bookmarks[index];
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0E4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.bookmark, color: primaryGreen),
            ),
            title: Text(
              'Surah ${item.surahName}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            subtitle: Text('Ayat ${item.ayahNumber}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                await BookmarkHelper.removeBookmark(
                  item.surahId,
                  item.ayahNumber,
                );
                _loadBookmarks();
              },
            ),
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _SurahDetailPage(surahNumber: item.surahId),
                ),
              );
              _loadBookmarks();
            },
          ),
        );
      },
    );
  }

  Widget _buildStarNumber(int number) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                border: Border.all(
                  color: primaryGreen.withOpacity(0.5),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              border: Border.all(
                color: primaryGreen.withOpacity(0.5),
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          Text(
            '$number',
            style: TextStyle(
              color: primaryGreen,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN DETAIL SURAH (UBAH JADI STATEFUL)
// ==========================================
class _SurahDetailPage extends StatefulWidget {
  final int surahNumber;
  const _SurahDetailPage({required this.surahNumber});

  @override
  State<_SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<_SurahDetailPage> {
  final Color primaryGreen = const Color(0xFF526B45);
  List<BookmarkModel> _localBookmarks = [];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final data = await BookmarkHelper.getBookmarks();
    setState(() {
      _localBookmarks = data;
    });
  }

  bool _isBookmarked(int surah, int ayah) {
    return _localBookmarks.any(
      (b) => b.surahId == surah && b.ayahNumber == ayah,
    );
  }

  Future<void> _toggleBookmark(int surah, int ayah) async {
    if (_isBookmarked(surah, ayah)) {
      await BookmarkHelper.removeBookmark(surah, ayah);
    } else {
      await BookmarkHelper.addBookmark(
        BookmarkModel(
          surahId: surah,
          surahName: _PageQuranState.namaSurah[surah - 1],
          ayahNumber: ayah,
        ),
      );
    }
    _loadBookmarks(); // Refresh state ikon
  }

  @override
  Widget build(BuildContext context) {
    final name = _PageQuranState.namaSurah[widget.surahNumber - 1];
    final count = quran.getVerseCount(widget.surahNumber);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4),
      appBar: AppBar(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF526B45), Color(0xFF7B9D62)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  _PageQuranState.namaSurahArab[widget.surahNumber - 1],
                  style: GoogleFonts.amiri(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                const SizedBox(height: 12),
                Text(
                  '$name • ${quran.getSurahNameEnglish(widget.surahNumber)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count ayat • ${quran.getPlaceOfRevelation(widget.surahNumber)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          if (widget.surahNumber != 1 && widget.surahNumber != 9) ...[
            const SizedBox(height: 24),
            Center(
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textDirection: TextDirection.rtl,
                style: GoogleFonts.amiri(
                  fontSize: 30,
                  height: 2.0,
                  color: const Color(0xFF263326),
                ),
              ),
            ),
          ],

          const SizedBox(height: 24),

          for (var ayah = 1; ayah <= count; ayah++)
            _buildAyahCard(
              widget.surahNumber,
              ayah,
              primaryGreen,
              isBookmarked: _isBookmarked(widget.surahNumber, ayah),
              onToggleBookmark: () => _toggleBookmark(widget.surahNumber, ayah),
            ),
        ],
      ),
    );
  }
}

// ==========================================
// HALAMAN DETAIL JUZ (UBAH JADI STATEFUL)
// ==========================================
class _JuzDetailPage extends StatefulWidget {
  final int juzNumber;
  const _JuzDetailPage({required this.juzNumber});

  @override
  State<_JuzDetailPage> createState() => _JuzDetailPageState();
}

class _JuzDetailPageState extends State<_JuzDetailPage> {
  final Color primaryGreen = const Color(0xFF526B45);
  List<BookmarkModel> _localBookmarks = [];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    final data = await BookmarkHelper.getBookmarks();
    setState(() {
      _localBookmarks = data;
    });
  }

  bool _isBookmarked(int surah, int ayah) {
    return _localBookmarks.any(
      (b) => b.surahId == surah && b.ayahNumber == ayah,
    );
  }

  Future<void> _toggleBookmark(int surah, int ayah) async {
    if (_isBookmarked(surah, ayah)) {
      await BookmarkHelper.removeBookmark(surah, ayah);
    } else {
      await BookmarkHelper.addBookmark(
        BookmarkModel(
          surahId: surah,
          surahName: _PageQuranState.namaSurah[surah - 1],
          ayahNumber: ayah,
        ),
      );
    }
    _loadBookmarks();
  }

  @override
  Widget build(BuildContext context) {
    // Mengumpulkan semua ayat yang ada di Juz ini
    List<Map<String, int>> ayatJuz = [];
    for (int s = 1; s <= quran.totalSurahCount; s++) {
      int count = quran.getVerseCount(s);
      for (int a = 1; a <= count; a++) {
        if (quran.getJuzNumber(s, a) == widget.juzNumber) {
          ayatJuz.add({'surah': s, 'ayah': a});
        }
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4),
      appBar: AppBar(
        title: Text(
          'Juz ${widget.juzNumber}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        itemCount: ayatJuz.length,
        itemBuilder: (context, index) {
          final data = ayatJuz[index];
          final s = data['surah']!;
          final a = data['ayah']!;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (a == 1)
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 16,
                    ),
                    decoration: BoxDecoration(
                      color: primaryGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Surah ${_PageQuranState.namaSurah[s - 1]}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              _buildAyahCard(
                s,
                a,
                primaryGreen,
                isBookmarked: _isBookmarked(s, a),
                onToggleBookmark: () => _toggleBookmark(s, a),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ==========================================
// WIDGET BANTUAN: Card Ayat (Ditambah Tombol Bookmark)
// ==========================================
Widget _buildAyahCard(
  int surahNumber,
  int ayah,
  Color primaryGreen, {
  required bool isBookmarked,
  required VoidCallback onToggleBookmark,
}) {
  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.03),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF0E4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Ayat $ayah',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryGreen,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Juz ${quran.getJuzNumber(surahNumber, ayah)}',
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
              const SizedBox(width: 8),
              // --- TOMBOL BOOKMARK ---
              InkWell(
                onTap: onToggleBookmark,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked ? primaryGreen : Colors.grey[400],
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Text(
            quran.getVerse(surahNumber, ayah, verseEndSymbol: true),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.amiri(
              fontSize: 30,
              height: 2.2,
              color: const Color(0xFF1F1F1F),
            ),
          ),

          const SizedBox(height: 20),
          Divider(color: Colors.grey[200], thickness: 1),
          const SizedBox(height: 16),
          Text(
            quran.getVerseTranslation(
              surahNumber,
              ayah,
              translation: quran.Translation.indonesian,
            ),
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.grey[800],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    ),
  );
}

// ==========================================
// MODEL & HELPER UNTUK BOOKMARK
// ==========================================
class BookmarkModel {
  final int surahId;
  final String surahName;
  final int ayahNumber;

  BookmarkModel({
    required this.surahId,
    required this.surahName,
    required this.ayahNumber,
  });

  Map<String, dynamic> toJson() => {
    'surahId': surahId,
    'surahName': surahName,
    'ayahNumber': ayahNumber,
  };

  factory BookmarkModel.fromJson(Map<String, dynamic> json) => BookmarkModel(
    surahId: json['surahId'],
    surahName: json['surahName'],
    ayahNumber: json['ayahNumber'],
  );
}

class BookmarkHelper {
  static const String _key = 'user_bookmarks';

  static Future<List<BookmarkModel>> getBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? bookmarksString = prefs.getString(_key);
    if (bookmarksString == null) return [];

    final List<dynamic> jsonList = jsonDecode(bookmarksString);
    return jsonList.map((json) => BookmarkModel.fromJson(json)).toList();
  }

  static Future<void> addBookmark(BookmarkModel bookmark) async {
    final prefs = await SharedPreferences.getInstance();
    final List<BookmarkModel> currentBookmarks = await getBookmarks();

    bool isExist = currentBookmarks.any(
      (b) =>
          b.surahId == bookmark.surahId && b.ayahNumber == bookmark.ayahNumber,
    );

    if (!isExist) {
      currentBookmarks.add(bookmark);
      final String jsonString = jsonEncode(
        currentBookmarks.map((b) => b.toJson()).toList(),
      );
      await prefs.setString(_key, jsonString);
    }
  }

  static Future<void> removeBookmark(int surahId, int ayahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final List<BookmarkModel> currentBookmarks = await getBookmarks();

    currentBookmarks.removeWhere(
      (b) => b.surahId == surahId && b.ayahNumber == ayahNumber,
    );

    final String jsonString = jsonEncode(
      currentBookmarks.map((b) => b.toJson()).toList(),
    );
    await prefs.setString(_key, jsonString);
  }
}
