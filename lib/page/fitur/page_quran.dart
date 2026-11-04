import 'package:flutter/material.dart';
import 'package:quran/quran.dart' as quran;

class PageQuran extends StatefulWidget {
  const PageQuran({super.key});
  @override
  State<PageQuran> createState() => _PageQuranState();
}

class _PageQuranState extends State<PageQuran> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final surahs = List<int>.generate(quran.totalSurahCount, (i) => i + 1).where((number) {
      final name = quran.getSurahName(number).toLowerCase();
      final english = quran.getSurahNameEnglish(number).toLowerCase();
      return name.contains(query.toLowerCase()) || english.contains(query.toLowerCase()) || '$number'.contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Al-Qur’an dan Terjemahan', style: TextStyle(fontWeight: FontWeight.bold))),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: TextField(
          onChanged: (v) => setState(() => query = v),
          decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Cari nama atau nomor surah...', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
        )),
        Expanded(child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          itemCount: surahs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 7),
          itemBuilder: (context, index) {
            final number = surahs[index];
            return Card(child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFEAF0E4), foregroundColor: const Color(0xFF526B45), child: Text('$number')),
              title: Text(quran.getSurahName(number), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${quran.getSurahNameEnglish(number)} • ${quran.getVerseCount(number)} ayat • ${quran.getPlaceOfRevelation(number)}'),
              trailing: Text(quran.getSurahNameArabic(number), textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 20, color: Color(0xFF526B45))),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _SurahDetailPage(surahNumber: number))),
            ));
          },
        )),
      ]),
    );
  }
}

class _SurahDetailPage extends StatelessWidget {
  final int surahNumber;
  const _SurahDetailPage({required this.surahNumber});

  @override
  Widget build(BuildContext context) {
    final name = quran.getSurahName(surahNumber);
    final count = quran.getVerseCount(surahNumber);
    return Scaffold(
      appBar: AppBar(title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), color: const Color(0xFF526B45)),
            child: Column(children: [
              Text(quran.getSurahNameArabic(surahNumber), style: const TextStyle(color: Colors.white, fontSize: 30, fontFamily: 'serif')),
              const SizedBox(height: 6),
              Text('$name • ${quran.getSurahNameEnglish(surahNumber)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Text('$count ayat • ${quran.getPlaceOfRevelation(surahNumber)}', style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          if (surahNumber != 1 && surahNumber != 9) ...[
            const SizedBox(height: 18),
            const Center(child: Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textDirection: TextDirection.rtl, style: TextStyle(fontSize: 27, height: 1.8, fontFamily: 'serif'))),
          ],
          const SizedBox(height: 12),
          for (var ayah = 1; ayah <= count; ayah++)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  CircleAvatar(radius: 15, backgroundColor: const Color(0xFFEAF0E4), foregroundColor: const Color(0xFF526B45), child: Text('$ayah', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold))),
                  const Spacer(),
                  Text('Juz ${quran.getJuzNumber(surahNumber, ayah)}', style: const TextStyle(fontSize: 11, color: Colors.black45)),
                ]),
                const SizedBox(height: 14),
                Text(quran.getVerse(surahNumber, ayah, verseEndSymbol: true), textAlign: TextAlign.right, textDirection: TextDirection.rtl, style: const TextStyle(fontSize: 27, height: 2, color: Color(0xFF263326), fontFamily: 'serif')),
                const SizedBox(height: 12),
                Text(quran.getVerseTranslation(surahNumber, ayah, translation: quran.Translation.indonesian), style: const TextStyle(fontSize: 14, height: 1.6, color: Colors.black87)),
              ])),
            ),
        ],
      ),
    );
  }
}
