import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

class PageKalenderHijriah extends StatefulWidget {
  const PageKalenderHijriah({super.key});
  @override
  State<PageKalenderHijriah> createState() => _PageKalenderHijriahState();
}

class _PageKalenderHijriahState extends State<PageKalenderHijriah> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _selected = DateTime.now();

  // Tema Warna
  static const Color primaryGreen = Color(0xFF526B45);
  static const Color bgColor = Color(0xFFF7F8F4);

  static const _days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  static const _months = [
    '',
    'Muharam',
    'Safar',
    'Rabiul Awal',
    'Rabiul Akhir',
    'Jumadil Awal',
    'Jumadil Akhir',
    'Rajab',
    'Syakban',
    'Ramadan',
    'Syawal',
    'Zulkaidah',
    'Zulhijah',
  ];

  HijriCalendar _hijri(DateTime date) => HijriCalendar.fromDate(date);

  String _specialDay(HijriCalendar h) {
    if (h.hMonth == 1 && h.hDay == 1) return 'Tahun Baru Islam';
    if (h.hMonth == 1 && h.hDay == 10) return 'Hari Asyura';
    if (h.hMonth == 3 && h.hDay == 12) return 'Maulid Nabi (perkiraan)';
    if (h.hMonth == 7 && h.hDay == 27) return 'Isra Mikraj (perkiraan)';
    if (h.hMonth == 9 && h.hDay == 1) return 'Awal Ramadan';
    if (h.hMonth == 9 && h.hDay == 17) return 'Nuzulul Qur’an (perkiraan)';
    if (h.hMonth == 10 && h.hDay == 1) return 'Idulfitri';
    if (h.hMonth == 12 && h.hDay == 10) return 'Iduladha';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday % 7;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final selectedHijri = _hijri(_selected);
    final title = DateFormat('MMMM yyyy', 'id_ID').format(_month);

    final specialDay = _specialDay(selectedHijri);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text(
          'Kalender Hijriah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        children: [
          // --- KARTU TANGGAL TERPILIH (MODERN) ---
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
                const Text(
                  'Tanggal Hijriah yang dipilih',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  '${selectedHijri.hDay} ${_months[selectedHijri.hMonth]} ${selectedHijri.hYear} H',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selected),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
                if (specialDay.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star,
                          size: 16,
                          color: Colors.orangeAccent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          specialDay,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // --- NAVIGASI BULAN ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => setState(() {
                    _month = DateTime(_month.year, _month.month - 1);
                  }),
                  icon: const Icon(Icons.chevron_left, color: primaryGreen),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263326),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() {
                    _month = DateTime(_month.year, _month.month + 1);
                  }),
                  icon: const Icon(Icons.chevron_right, color: primaryGreen),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // --- HARI DALAM SEMINGGU ---
          Row(
            children: _days
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          d,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: d == 'Jum'
                                ? primaryGreen
                                : Colors.grey[600], // Highlight hari Jumat
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),

          // --- GRID KALENDER ---
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: firstWeekday + daysInMonth,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.85, // Disesuaikan agar proporsional
            ),
            itemBuilder: (context, index) {
              if (index < firstWeekday) return const SizedBox.shrink();

              final day = index - firstWeekday + 1;
              final date = DateTime(_month.year, _month.month, day);
              final h = _hijri(date);
              final selected =
                  date.year == _selected.year &&
                  date.month == _selected.month &&
                  date.day == _selected.day;
              final today =
                  date.year == DateTime.now().year &&
                  date.month == DateTime.now().month &&
                  date.day == DateTime.now().day;

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() => _selected = date),
                child: Container(
                  margin: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: selected
                        ? primaryGreen
                        : (today ? const Color(0xFFEAF0E4) : Colors.white),
                    borderRadius: BorderRadius.circular(12),
                    border: today && !selected
                        ? Border.all(color: primaryGreen, width: 1.5)
                        : Border.all(
                            color: Colors.transparent,
                          ), // Border transparan agar ukuran konsisten
                    boxShadow: [
                      if (!selected &&
                          !today) // Shadow hanya untuk tanggal biasa
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: selected
                              ? Colors.white
                              : const Color(0xFF263326),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${h.hDay}',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: selected ? Colors.white70 : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // --- CATATAN KAKI (MODERN INFO BOX) ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF0E4).withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFEAF0E4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: primaryGreen),
                    const SizedBox(width: 8),
                    const Text(
                      'Informasi Kalender',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Color(0xFF263326),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Angka besar menunjukkan tanggal Masehi, sedangkan angka kecil di bawahnya menunjukkan tanggal Hijriah.',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Catatan: Hasil konversi kalender dapat berbeda satu hari dari penetapan resmi pemerintah/organisasi Islam setempat karena perbedaan metode rukyat dan hisab.',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}
