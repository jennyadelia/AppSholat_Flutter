import 'dart:convert';
import 'dart:async';

import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' as rootBundle;
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../model/model_kota.dart';

// --- CLASS BANTUAN ---
class GetDateToday2 {
  static String getDateToday2() {
    return DateFormat('yyyy/MM/dd').format(DateTime.now());
  }
}

class PageListJadwal extends StatefulWidget {
  const PageListJadwal({super.key});

  @override
  State<PageListJadwal> createState() => _PageListJadwalState();
}

class _PageListJadwalState extends State<PageListJadwal> {
  // Tema Warna
  static const Color primaryGreen = Color(0xFF526B45);
  static const Color bgColor = Color(0xFFF7F8F4);

  String selectedItems = '';
  String selectedCityName = '';
  Future<Map<String, dynamic>>? _jadwalFuture;

  // Fungsi mengambil API
  Future<Map<String, dynamic>> getListAdzanSearch(String strLokasi) async {
    String strURL =
        'https://api.myquran.com/v2/sholat/jadwal/$strLokasi/${GetDateToday2.getDateToday2()}';
    final response = await http.get(Uri.parse(strURL));

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      return data['data']['jadwal'] as Map<String, dynamic>;
    } else {
      throw Exception('Gagal mengambil data jadwal sholat');
    }
  }

  // --- FUNGSI FORMAT TANGGAL ---
  String _formatTanggal(String rawDate) {
    try {
      // API mengembalikan format "Selasa, 17/11/2026"
      // Kita ubah menjadi "Selasa, 17 November 2026"
      final parts = rawDate.split(', ');
      if (parts.length == 2) {
        final dateParts = parts[1].split('/');
        if (dateParts.length == 3) {
          final date = DateTime(
            int.parse(dateParts[2]),
            int.parse(dateParts[1]),
            int.parse(dateParts[0]),
          );
          return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
        }
      }
      return rawDate;
    } catch (e) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF263326),
        title: const Text(
          "Jadwal Sholat",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // --- 1. DROPDOWN KOTA MODERN ---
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
              child: DropdownSearch<ModelKota>(
                dropdownDecoratorProps: DropDownDecoratorProps(
                  dropdownSearchDecoration: InputDecoration(
                    labelText: "Daftar Kota",
                    labelStyle: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                    hintText: "Silakan pilih kota",
                    hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
                popupProps: PopupProps.menu(
                  showSearchBox: true,
                  fit: FlexFit.loose,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(
                      hintText: "Cari Kota...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      selectedItems = value.id.toString();
                      selectedCityName = value.lokasi ?? '';
                      _jadwalFuture = getListAdzanSearch(selectedItems);
                    });
                  }
                },
                itemAsString: (item) => item.lokasi ?? '',
                asyncItems: (text) async {
                  final jsonData = await rootBundle.rootBundle.loadString(
                    'assets/data/list_kota.json',
                  );
                  final strKota = json.decode(jsonData) as List<dynamic>;
                  return ModelKota.fromJsonList(strKota);
                },
              ),
            ),
          ),

          // --- 2. AREA TAMPILAN JADWAL ---
          Expanded(
            child: _jadwalFuture == null
                ? _buildEmptyState()
                : FutureBuilder<Map<String, dynamic>>(
                    future: _jadwalFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(color: primaryGreen),
                        );
                      } else if (snapshot.hasError) {
                        return Center(child: Text("Error: ${snapshot.error}"));
                      } else if (snapshot.hasData) {
                        final jadwalHariIni = snapshot.data!;
                        return SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          child: _buildModernJadwalCard(jadwalHariIni),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: Empty State ---
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mosque_rounded, size: 100, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Silakan pilih kota terlebih dahulu\nuntuk melihat jadwal sholat.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // --- WIDGET: Card Jadwal Modern ---
  Widget _buildModernJadwalCard(Map<String, dynamic> jadwal) {
    String displayTanggal = _formatTanggal(jadwal['tanggal'].toString());
    String nextPrayer = _getNextPrayer(jadwal);

    // Data Waktu Sholat dengan Ikon dan Warna
    final List<Map<String, dynamic>> waktuSholat = [
      {
        'name': 'Subuh',
        'time': jadwal['subuh'].toString(),
        'icon': Icons.wb_twilight,
        'color': Colors.orange,
      },
      {
        'name': 'Zuhur',
        'time': jadwal['dzuhur'].toString(),
        'icon': Icons.wb_sunny,
        'color': Colors.amber,
      },
      {
        'name': 'Ashar',
        'time': jadwal['ashar'].toString(),
        'icon': Icons.cloud_queue,
        'color': Colors.blue,
      },
      {
        'name': 'Maghrib',
        'time': jadwal['maghrib'].toString(),
        'icon': Icons.brightness_4,
        'color': Colors.deepOrange,
      },
      {
        'name': 'Isya',
        'time': jadwal['isya'].toString(),
        'icon': Icons.dark_mode,
        'color': Colors.indigo,
      },
    ];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryGreen.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // --- HEADER ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF405335),
                  Color(0xFF526B45),
                  Color(0xFF7B9D62),
                ],
                begin: Alignment.bottomLeft,
                end: Alignment.topRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jadwal Hari Ini',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      displayTanggal,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.mosque_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),

          // --- BODY (Tata Letak Seimbang) ---
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Baris 1 (Subuh, Zuhur, Ashar)
                Row(
                  children: [
                    _buildPrayerTile(waktuSholat[0], nextPrayer),
                    _buildPrayerTile(waktuSholat[1], nextPrayer),
                    _buildPrayerTile(waktuSholat[2], nextPrayer),
                  ],
                ),
                const SizedBox(height: 16),

                // Baris 2 (Maghrib, Isya) - Dibuat CENTER agar seimbang
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildPrayerTile(waktuSholat[3], nextPrayer),
                    _buildPrayerTile(waktuSholat[4], nextPrayer),
                    const Spacer(), // Spacer kosong agar posisinya sejajar dengan baris atas
                  ],
                ),
              ],
            ),
          ),

          // --- FOOTER LOKASI ---
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, size: 16, color: Colors.grey),
                const SizedBox(width: 6),
                Text(
                  selectedCityName,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- HELPER: Tile Waktu Sholat ---
  Widget _buildPrayerTile(Map<String, dynamic> waktu, String nextPrayer) {
    bool isNext = waktu['name'] == nextPrayer;

    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: isNext ? primaryGreen : const Color(0xFFF9F9F9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isNext
              ? [
                  BoxShadow(
                    color: primaryGreen.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Column(
          children: [
            Icon(
              waktu['icon'],
              size: 26,
              color: isNext ? Colors.white : waktu['color'],
            ),
            const SizedBox(height: 8),
            Text(
              waktu['name'],
              style: TextStyle(
                fontSize: 12,
                color: isNext ? Colors.white70 : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              waktu['time'],
              style: TextStyle(
                fontSize: 16,
                color: isNext ? Colors.white : const Color(0xFF263326),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIKA: Menentukan Waktu Sholat Selanjutnya ---
  String _getNextPrayer(Map<String, dynamic> jadwal) {
    final now = DateTime.now();
    final currentTime = now.hour * 60 + now.minute;

    int parseTime(String timeStr) {
      try {
        final parts = timeStr.split(':');
        return int.parse(parts[0]) * 60 + int.parse(parts[1]);
      } catch (e) {
        return 0;
      }
    }

    final subuh = parseTime(jadwal['subuh'].toString());
    final dzuhur = parseTime(jadwal['dzuhur'].toString());
    final ashar = parseTime(jadwal['ashar'].toString());
    final maghrib = parseTime(jadwal['maghrib'].toString());
    final isya = parseTime(jadwal['isya'].toString());

    if (currentTime < subuh) return 'Subuh';
    if (currentTime < dzuhur) return 'Zuhur';
    if (currentTime < ashar) return 'Ashar';
    if (currentTime < maghrib) return 'Maghrib';
    if (currentTime < isya) return 'Isya';

    return 'Subuh';
  }
}
