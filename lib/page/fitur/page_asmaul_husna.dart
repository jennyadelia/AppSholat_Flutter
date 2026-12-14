import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // <-- TAMBAHKAN IMPORT INI

class PageAsmaulHusna extends StatefulWidget {
  const PageAsmaulHusna({super.key});
  @override
  State<PageAsmaulHusna> createState() => _PageAsmaulHusnaState();
}

class _PageAsmaulHusnaState extends State<PageAsmaulHusna> {
  String query = '';
  final Color primaryGreen = const Color(0xFF526B45);

  static const names = <_Name>[
    _Name('الرَّحْمَنُ', 'Ar-Rahman', 'Maha Pengasih'),
    _Name('الرَّحِيمُ', 'Ar-Rahim', 'Maha Penyayang'),
    _Name('الْمَلِكُ', 'Al-Malik', 'Maha Merajai'),
    _Name('الْقُدُّوسُ', 'Al-Quddus', 'Maha Suci'),
    _Name('السَّلَامُ', 'As-Salam', 'Maha Pemberi Keselamatan'),
    _Name('الْمُؤْمِنُ', 'Al-Mu’min', 'Maha Pemberi Keamanan'),
    _Name('الْمُهَيْمِنُ', 'Al-Muhaimin', 'Maha Memelihara'),
    _Name('الْعَزِيزُ', 'Al-Aziz', 'Maha Perkasa'),
    _Name('الْجَبَّارُ', 'Al-Jabbar', 'Maha Kuasa'),
    _Name('الْمُتَكَبِّرُ', 'Al-Mutakabbir', 'Maha Megah'),
    _Name('الْخَالِقُ', 'Al-Khaliq', 'Maha Pencipta'),
    _Name('الْبَارِئُ', 'Al-Bari’', 'Maha Mengadakan'),
    _Name('الْمُصَوِّرُ', 'Al-Mushawwir', 'Maha Membentuk Rupa'),
    _Name('الْغَفَّارُ', 'Al-Ghaffar', 'Maha Pengampun'),
    _Name('الْقَهَّارُ', 'Al-Qahhar', 'Maha Menundukkan'),
    _Name('الْوَهَّابُ', 'Al-Wahhab', 'Maha Pemberi Karunia'),
    _Name('الرَّزَّاقُ', 'Ar-Razzaq', 'Maha Pemberi Rezeki'),
    _Name('الْفَتَّاحُ', 'Al-Fattah', 'Maha Pembuka Rahmat'),
    _Name('اَلْعَلِيْمُ', 'Al-Alim', 'Maha Mengetahui'),
    _Name('الْقَابِضُ', 'Al-Qabid', 'Maha Menyempitkan'),
    _Name('الْبَاسِطُ', 'Al-Basit', 'Maha Melapangkan'),
    _Name('الْخَافِضُ', 'Al-Khafid', 'Maha Merendahkan'),
    _Name('الرَّافِعُ', 'Ar-Rafi’', 'Maha Meninggikan'),
    _Name('الْمُعِزُّ', 'Al-Mu’izz', 'Maha Memuliakan'),
    _Name('المُذِلُّ', 'Al-Mudzil', 'Maha Menghinakan'),
    _Name('السَّمِيعُ', 'As-Sami’', 'Maha Mendengar'),
    _Name('الْبَصِيرُ', 'Al-Bashir', 'Maha Melihat'),
    _Name('الْحَكَمُ', 'Al-Hakam', 'Maha Menetapkan'),
    _Name('الْعَدْلُ', 'Al-Adl', 'Maha Adil'),
    _Name('اللَّطِيفُ', 'Al-Latif', 'Maha Lembut'),
    _Name('الْخَبِيرُ', 'Al-Khabir', 'Maha Mengenal'),
    _Name('الْحَلِيمُ', 'Al-Halim', 'Maha Penyantun'),
    _Name('الْعَظِيمُ', 'Al-Azhim', 'Maha Agung'),
    _Name('الْغَفُورُ', 'Al-Ghafur', 'Maha Pengampun'),
    _Name('الشَّكُورُ', 'Asy-Syakur', 'Maha Menghargai'),
    _Name('الْعَلِيُّ', 'Al-Aliyy', 'Maha Tinggi'),
    _Name('الْكَبِيرُ', 'Al-Kabir', 'Maha Besar'),
    _Name('الْحَفِيظُ', 'Al-Hafizh', 'Maha Memelihara'),
    _Name('المُقيِت', 'Al-Muqit', 'Maha Pemberi Kecukupan'),
    _Name('الْحَسِيبُ', 'Al-Hasib', 'Maha Membuat Perhitungan'),
    _Name('الْجَلِيلُ', 'Al-Jalil', 'Maha Luhur'),
    _Name('الْكَرِيمُ', 'Al-Karim', 'Maha Pemurah'),
    _Name('الرَّقِيبُ', 'Ar-Raqib', 'Maha Mengawasi'),
    _Name('الْمُجِيبُ', 'Al-Mujib', 'Maha Mengabulkan'),
    _Name('الْوَاسِعُ', 'Al-Wasi’', 'Maha Luas'),
    _Name('الْحَكِيمُ', 'Al-Hakim', 'Maha Bijaksana'),
    _Name('الْوَدُودُ', 'Al-Wadud', 'Maha Mengasihi'),
    _Name('الْمَجِيدُ', 'Al-Majid', 'Maha Mulia'),
    _Name('الْبَاعِثُ', 'Al-Ba’its', 'Maha Membangkitkan'),
    _Name('الشَّهِيدُ', 'Asy-Syahid', 'Maha Menyaksikan'),
    _Name('الْحَقُّ', 'Al-Haqq', 'Maha Benar'),
    _Name('الْوَكِيلُ', 'Al-Wakil', 'Maha Memelihara'),
    _Name('الْقَوِيُّ', 'Al-Qawiyy', 'Maha Kuat'),
    _Name('الْمَتِينُ', 'Al-Matin', 'Maha Kokoh'),
    _Name('الْوَلِيُّ', 'Al-Waliyy', 'Maha Melindungi'),
    _Name('الْحَمِيدُ', 'Al-Hamid', 'Maha Terpuji'),
    _Name('الْمُحْصِي', 'Al-Muhshi', 'Maha Menghitung'),
    _Name('الْمُبْدِئُ', 'Al-Mubdi’', 'Maha Memulai'),
    _Name('الْمُعِيدُ', 'Al-Mu’id', 'Maha Mengembalikan'),
    _Name('الْمُحْيِي', 'Al-Muhyi', 'Maha Menghidupkan'),
    _Name('الْمُمِيتُ', 'Al-Mumit', 'Maha Mematikan'),
    _Name('الْحَيُّ', 'Al-Hayy', 'Maha Hidup'),
    _Name('الْقَيُّومُ', 'Al-Qayyum', 'Maha Mandiri'),
    _Name('الْوَاجِدُ', 'Al-Wajid', 'Maha Menemukan'),
    _Name('الْمَاجِدُ', 'Al-Majid', 'Maha Mulia'),
    _Name('الْوَاحِدُ', 'Al-Wahid', 'Maha Tunggal'),
    _Name('الأَحَدُ', 'Al-Ahad', 'Maha Esa'),
    _Name('الصَّمَدُ', 'Ash-Shamad', 'Maha Dibutuhkan'),
    _Name('الْقَادِرُ', 'Al-Qadir', 'Maha Menentukan'),
    _Name('الْمُقْتَدِرُ', 'Al-Muqtadir', 'Maha Berkuasa'),
    _Name('الْمُقَدِّمُ', 'Al-Muqaddim', 'Maha Mendahulukan'),
    _Name('الْمُؤَخِّرُ', 'Al-Mu’akhkhir', 'Maha Mengakhirkan'),
    _Name('الأَوَّلُ', 'Al-Awwal', 'Maha Awal'),
    _Name('الآخِرُ', 'Al-Akhir', 'Maha Akhir'),
    _Name('الظَّاهِرُ', 'Az-Zahir', 'Maha Nyata'),
    _Name('الْبَاطِنُ', 'Al-Batin', 'Maha Tersembunyi'),
    _Name('الْوَالِي', 'Al-Wali', 'Maha Memerintah'),
    _Name('الْمُتَعَالِي', 'Al-Muta’ali', 'Maha Tinggi'),
    _Name('الْبَرُّ', 'Al-Barr', 'Maha Dermawan'),
    _Name('التَّوَّابُ', 'At-Tawwab', 'Maha Penerima Tobat'),
    _Name('الْمُنْتَقِمُ', 'Al-Muntaqim', 'Maha Pemberi Balasan'),
    _Name('العَفُوُّ', 'Al-Afuww', 'Maha Pemaaf'),
    _Name('الرَّؤُوفُ', 'Ar-Ra’uf', 'Maha Pengasih'),
    _Name('مَالِكُ الْمُلْكِ', 'Malikul Mulk', 'Maha Penguasa Kerajaan'),
    _Name(
      'ذُو الْجَلَالِ وَالإِكْرَامِ',
      'Dzul Jalali wal Ikram',
      'Maha Pemilik Kebesaran dan Kemuliaan',
    ),
    _Name('الْمُقْسِطُ', 'Al-Muqsith', 'Maha Adil'),
    _Name('الْجَامِعُ', 'Al-Jami’', 'Maha Mengumpulkan'),
    _Name('الْغَنِيُّ', 'Al-Ghaniyy', 'Maha Kaya'),
    _Name('الْمُغْنِي', 'Al-Mughni', 'Maha Pemberi Kekayaan'),
    _Name('الْمَانِعُ', 'Al-Mani’', 'Maha Mencegah'),
    _Name('الضَّارُّ', 'Ad-Darr', 'Maha Menimpakan Kemudaratan'),
    _Name('النَّافِعُ', 'An-Nafi’', 'Maha Memberi Manfaat'),
    _Name('النُّورُ', 'An-Nur', 'Maha Bercahaya'),
    _Name('الْهَادِي', 'Al-Hadi', 'Maha Pemberi Petunjuk'),
    _Name('الْبَدِيعُ', 'Al-Badi’', 'Maha Pencipta yang Tiada Banding'),
    _Name('الْبَاقِي', 'Al-Baqi', 'Maha Kekal'),
    _Name('الْوَارِثُ', 'Al-Warith', 'Maha Pewaris'),
    _Name('الرَّشِيدُ', 'Ar-Rasyid', 'Maha Membimbing'),
    _Name('الصَّبُورُ', 'As-Sabur', 'Maha Sabar'),
  ];

  @override
  Widget build(BuildContext context) {
    final filtered = names
        .where(
          (n) => ('${n.arabic} ${n.latin} ${n.meaning}').toLowerCase().contains(
            query.toLowerCase(),
          ),
        )
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4),
      appBar: AppBar(
        title: const Text(
          'Asmaul Husna',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
      ),
      body: Column(
        children: [
          // --- SEARCH BAR MODERN ---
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
                  hintText: 'Cari nama atau arti...',
                  hintStyle: TextStyle(color: Colors.grey[500], fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ),

          // --- LIST ASMAUL HUSNA MODERN ---
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = filtered[index];
                final number = names.indexOf(item) + 1;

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
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            // Nomor Asmaul Husna
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF0E4),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Center(
                                child: Text(
                                  '$number',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: primaryGreen,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),

                            // Nama Latin & Arti
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.latin,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Color(0xFF1F1F1F),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.meaning,
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 13,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Teks Arab (Diperbarui menggunakan Google Fonts)
                            Flexible(
                              child: Text(
                                item.arabic,
                                textDirection: TextDirection.rtl,
                                textAlign: TextAlign.right,
                                style: GoogleFonts.amiri(
                                  // <-- MENGGUNAKAN GOOGLE FONTS
                                  fontSize: 30,
                                  color: primaryGreen,
                                  height: 1.8,
                                ),
                              ),
                            ),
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
      ),
    );
  }
}

class _Name {
  final String arabic, latin, meaning;
  const _Name(this.arabic, this.latin, this.meaning);
}
