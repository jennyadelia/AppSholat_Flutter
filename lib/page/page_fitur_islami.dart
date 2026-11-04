import 'package:flutter/material.dart';
import 'fitur/page_kiblat.dart';
import 'fitur/page_kalender_hijriah.dart';
import 'fitur/page_asmaul_husna.dart';
import 'fitur/page_quran.dart';

class PageFiturIslami extends StatelessWidget {
  const PageFiturIslami({super.key});

  static const _items = <_FeatureItem>[
    _FeatureItem('Arah Kiblat', 'Temukan arah Ka’bah dari lokasimu', Icons.explore_rounded, PageKiblat()),
    _FeatureItem('Kalender Hijriah', 'Tanggal dan hari penting Islam', Icons.calendar_month_rounded, PageKalenderHijriah()),
    _FeatureItem('Asmaul Husna', '99 nama Allah beserta artinya', Icons.auto_awesome_rounded, PageAsmaulHusna()),
    _FeatureItem('Al-Qur’an', '114 surah dengan terjemahan Indonesia', Icons.menu_book_rounded, PageQuran()),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fitur Islami', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [Color(0xFF526B45), Color(0xFF82966B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.mosque_rounded, color: Colors.white, size: 34),
              SizedBox(height: 12),
              Text('Lengkapi ibadah harianmu', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 5),
              Text('Akses fitur Islami kapan saja. Asmaul Husna dan Al-Qur’an tersedia tanpa internet.', style: TextStyle(color: Colors.white70, height: 1.4)),
            ]),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.03),
            itemBuilder: (context, index) {
              final item = _items[index];
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => item.page)),
                child: Ink(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7EBDD))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    CircleAvatar(backgroundColor: const Color(0xFFEAF0E4), foregroundColor: const Color(0xFF526B45), child: Icon(item.icon)),
                    const SizedBox(height: 14),
                    Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF263326))),
                    const SizedBox(height: 5),
                    Text(item.subtitle, style: const TextStyle(fontSize: 12, color: Colors.black54, height: 1.3)),
                  ]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FeatureItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget page;
  const _FeatureItem(this.title, this.subtitle, this.icon, this.page);
}
