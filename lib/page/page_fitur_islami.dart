import 'package:flutter/material.dart';
import 'fitur/page_kiblat.dart';
import 'fitur/page_kalender_hijriah.dart';
import 'fitur/page_asmaul_husna.dart';
import 'fitur/page_quran.dart';

class PageFiturIslami extends StatelessWidget {
  const PageFiturIslami({super.key});

  static const _items = <_FeatureItem>[
    _FeatureItem(
      'Arah Kiblat',
      'Temukan arah Ka’bah dari lokasimu',
      Icons.explore_rounded,
      PageKiblat(),
    ),
    _FeatureItem(
      'Kalender Hijriah',
      'Tanggal dan hari penting Islam',
      Icons.calendar_month_rounded,
      PageKalenderHijriah(),
    ),
    _FeatureItem(
      'Asmaul Husna',
      '99 nama Allah beserta artinya',
      Icons.auto_awesome_rounded,
      PageAsmaulHusna(),
    ),
    _FeatureItem(
      'Al-Qur’an',
      '114 surah dengan terjemahan Indonesia',
      Icons.menu_book_rounded,
      PageQuran(),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Warna utama aplikasi
    const primaryGreen = Color(0xFF526B45);

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4), // Background krem terang
      appBar: AppBar(
        title: const Text(
          'Fitur Islami',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          // --- 1. BANNER ATAS ---
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF526B45), Color(0xFF7B9D62)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              // Tambahan: Shadow hijau agar banner terlihat melayang
              boxShadow: [
                BoxShadow(
                  color: primaryGreen.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.mosque_rounded, color: Colors.white, size: 38),
                SizedBox(height: 16),
                Text(
                  'Lengkapi ibadah harianmu',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Akses fitur Islami kapan saja. Asmaul Husna dan Al-Qur’an tersedia tanpa internet.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- 2. GRID MENU ---
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            // Aspect ratio disesuaikan sedikit agar teks tidak terpotong
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.95,
            ),
            itemBuilder: (context, index) {
              final item = _items[index];

              // Menggunakan Container untuk Shadow, Material untuk efek klik
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  // Shadow halus menggantikan border
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => item.page),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Ikon dengan bentuk kotak melengkung (Squircle)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF0E4),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              item.icon,
                              color: primaryGreen,
                              size: 26,
                            ),
                          ),
                          const Spacer(), // Mendorong teks ke bawah
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF263326),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 30), // Spasi bawah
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
