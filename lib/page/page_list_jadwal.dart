import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart'; // Pastikan package intl ada di pubspec.yaml

class PageListJadwal extends StatefulWidget {
  const PageListJadwal({super.key});

  @override
  State<PageListJadwal> createState() => _PageListJadwalState();
}

class _PageListJadwalState extends State<PageListJadwal> {
  final Color primaryGreen = const Color(0xFF526B45);

  // State Variables
  String selectedKota = 'Jakarta';
  bool isLoading = true;
  String errorMessage = '';
  List<Map<String, dynamic>> jadwalMingguan = [];

  // Daftar kota (Gunakan nama kota dalam bahasa Inggris/umum agar API mengenalinya)
  final List<String> daftarKota = [
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Medan',
    'Semarang',
    'Makassar',
    'Palembang',
    'Denpasar',
    'Yogyakarta',
    'Malang',
    'Bogor',
    'Bekasi',
    'Depok',
    'Tangerang',
    'Pekanbaru',
    'Padang',
    'Banda Aceh',
    'Balikpapan',
    'Samarinda',
    'Banjarmasin',
    'Pontianak',
    'Manado',
    'Jayapura',
    'Mataram',
    'Kupang',
    'Ambon',
    'Bengkulu',
    'Jambi',
    'Bandar Lampung',
    'Batam',
  ];

  @override
  void initState() {
    super.initState();
    // Panggil API saat halaman pertama kali dibuka
    fetchJadwalSholat(selectedKota);
  }

  // Fungsi untuk mengambil data dari API Aladhan
  Future<void> fetchJadwalSholat(String kota) async {
    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      // Mengambil jadwal bulan ini. method=20 adalah metode Kemenag RI.
      final url = Uri.parse(
        'https://api.aladhan.com/v1/calendarByCity?city=$kota&country=Indonesia&method=20&month=${DateTime.now().month}&year=${DateTime.now().year}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List days = data['data'];

        List<Map<String, dynamic>> tempJadwal = [];

        // Ambil 7 hari pertama (atau sesuaikan dengan kebutuhan)
        for (int i = 0; i < 7; i++) {
          final day = days[i];
          final gregorianDate = day['date']['gregorian'];

          // --- INI BAGIAN YANG DIPERBAIKI ---
          // API mengembalikan format dd-MM-yyyy (misal: 25-11-2024)
          // Jadi kita gunakan DateFormat, bukan DateTime.parse bawaan
          DateTime parsedDate = DateFormat(
            'dd-MM-yyyy',
          ).parse(gregorianDate['date']);

          String hari = _getIndonesianDay(parsedDate.weekday);
          String tanggal = DateFormat('d MMM yyyy', 'id_ID').format(parsedDate);

          // Membersihkan teks waktu dari API (misal: "04:40 (WIB)" menjadi "04:40")
          String cleanTime(String time) => time.split(' ')[0];

          tempJadwal.add({
            'hari': hari,
            'tanggal': tanggal,
            'subuh': cleanTime(day['timings']['Fajr']),
            'zuhur': cleanTime(day['timings']['Dhuhr']),
            'ashar': cleanTime(day['timings']['Asr']),
            'maghrib': cleanTime(day['timings']['Maghrib']),
            'isya': cleanTime(day['timings']['Isha']),
            // Cek apakah hari ini sama dengan tanggal di API
            'isToday':
                parsedDate.day == DateTime.now().day &&
                parsedDate.month == DateTime.now().month,
          });
        }

        setState(() {
          jadwalMingguan = tempJadwal;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Gagal mengambil data (Error: ${response.statusCode})';
          isLoading = false;
        });
      }
    } catch (e) {
      // Tampilkan error asli agar mempermudah debugging ke depannya
      debugPrint('Error asli dari API: $e');
      setState(() {
        errorMessage = 'Terjadi kesalahan: $e';
        isLoading = false;
      });
    }
  }

  // Helper untuk mengubah angka hari (1-7) menjadi teks Indonesia
  String _getIndonesianDay(int weekday) {
    switch (weekday) {
      case 1:
        return 'Senin';
      case 2:
        return 'Selasa';
      case 3:
        return 'Rabu';
      case 4:
        return 'Kamis';
      case 5:
        return 'Jumat';
      case 6:
        return 'Sabtu';
      case 7:
        return 'Minggu';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8F4),
      appBar: AppBar(
        title: const Text(
          'Jadwal Sholat',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF263326),
      ),
      body: Column(
        children: [
          // --- DROPDOWN PILIH KOTA ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedKota,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: daftarKota.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value, style: const TextStyle(fontSize: 14)),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    if (newValue != null) {
                      setState(() {
                        selectedKota = newValue;
                      });
                      // Panggil ulang API saat kota diganti
                      fetchJadwalSholat(newValue);
                    }
                  },
                ),
              ),
            ),
          ),

          // --- LIST JADWAL ATAU INDIKATOR LOADING ---
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  // Fungsi untuk menentukan apa yang ditampilkan (Loading, Error, atau List)
  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage.isNotEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.wifi_off, size: 50, color: Colors.grey),
              const SizedBox(height: 16),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => fetchJadwalSholat(selectedKota),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: jadwalMingguan.length,
      itemBuilder: (context, index) {
        final jadwal = jadwalMingguan[index];
        final bool isToday = jadwal['isToday'] ?? false;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isToday ? primaryGreen : Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          jadwal['hari'],
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isToday ? Colors.white : Colors.black87,
                          ),
                        ),
                        if (isToday) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Hari Ini',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      jadwal['tanggal'],
                      style: TextStyle(
                        fontSize: 13,
                        color: isToday ? Colors.white70 : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildWaktuSholat('Subuh', jadwal['subuh'], isToday),
                    _buildWaktuSholat('Zuhur', jadwal['zuhur'], isToday),
                    _buildWaktuSholat('Ashar', jadwal['ashar'], isToday),
                    _buildWaktuSholat('Maghrib', jadwal['maghrib'], isToday),
                    _buildWaktuSholat('Isya', jadwal['isya'], isToday),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaktuSholat(String label, String waktu, bool isToday) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isToday ? Colors.white70 : Colors.grey[500],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            waktu,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isToday ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
