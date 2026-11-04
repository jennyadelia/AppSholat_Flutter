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
  static const _days = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
  static const _months = ['', 'Muharam', 'Safar', 'Rabiul Awal', 'Rabiul Akhir', 'Jumadil Awal', 'Jumadil Akhir', 'Rajab', 'Syakban', 'Ramadan', 'Syawal', 'Zulkaidah', 'Zulhijah'];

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
    return Scaffold(
      appBar: AppBar(title: const Text('Kalender Hijriah', style: TextStyle(fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
          const Text('Tanggal Hijriah yang dipilih', style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 8),
          Text('${selectedHijri.hDay} ${_months[selectedHijri.hMonth]} ${selectedHijri.hYear} H', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: Color(0xFF526B45))),
          const SizedBox(height: 4),
          Text(DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selected)),
          if (_specialDay(selectedHijri).isNotEmpty) ...[
            const SizedBox(height: 10),
            Chip(avatar: const Icon(Icons.star, size: 16), label: Text(_specialDay(selectedHijri))),
          ],
        ]))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          IconButton(onPressed: () => setState(() { _month = DateTime(_month.year, _month.month - 1); }), icon: const Icon(Icons.chevron_left)),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          IconButton(onPressed: () => setState(() { _month = DateTime(_month.year, _month.month + 1); }), icon: const Icon(Icons.chevron_right)),
        ]),
        Row(children: _days.map((d) => Expanded(child: Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(d, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)))))).toList()),
        GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          itemCount: firstWeekday + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: .82),
          itemBuilder: (context, index) {
            if (index < firstWeekday) return const SizedBox.shrink();
            final day = index - firstWeekday + 1;
            final date = DateTime(_month.year, _month.month, day);
            final h = _hijri(date);
            final selected = date.year == _selected.year && date.month == _selected.month && date.day == _selected.day;
            final today = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => setState(() => _selected = date),
              child: Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: selected ? const Color(0xFF526B45) : (today ? const Color(0xFFEAF0E4) : Colors.white), borderRadius: BorderRadius.circular(12), border: today && !selected ? Border.all(color: const Color(0xFF526B45)) : null),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$day', style: TextStyle(fontWeight: FontWeight.bold, color: selected ? Colors.white : const Color(0xFF263326))),
                  const SizedBox(height: 3),
                  Text('${h.hDay}', style: TextStyle(fontSize: 11, color: selected ? Colors.white70 : Colors.black54)),
                ]),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const Text('Angka besar menunjukkan tanggal Masehi, angka kecil menunjukkan tanggal Hijriah.', style: TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 8),
        const Text('Catatan: hasil konversi kalender dapat berbeda satu hari dari penetapan resmi pemerintah/organisasi Islam setempat karena metode rukyat dan hisab.', style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4)),
      ]),
    );
  }
}
