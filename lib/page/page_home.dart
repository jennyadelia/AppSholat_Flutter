import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:jadwal_sholat/page/page_list_jadwal.dart';
import 'package:jadwal_sholat/page/page_fitur_islami.dart';
import 'package:lottie/lottie.dart';
import '../model/model_adzan.dart';
import '../tools/tools.dart';

var formatter = DateFormat('EEEE, dd MMM yyyy');
var date = DateTime.now();

class PageHome extends StatefulWidget {
  const PageHome({super.key});

  @override
  State<PageHome> createState() => _PageHomeState();
}

class _PageHomeState extends State<PageHome> {
  String strLatLong = 'Belum Mendapatkan Lat dan Long, Silahkan tekan tombol';
  String strAlamat = 'Mencari lokasi...';
  String? strKota, strTimeNow;
  double latitude = 0;
  double longitude = 0;
  String strDate = formatter.format(date);
  Timer? timer;
  Future<ModelAdzan>? prayerFuture;

  void getTime() {
    final DateTime now = DateTime.now();
    final String formattedDateTime = _formatDateTime(now);

    setState(() {
      strTimeNow = formattedDateTime;
    });
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('HH:mm:ss').format(dateTime);
  }

  Future getLocation() async {
    try {
      Position position = await getGeoLocationPosition();
      setState(() {
        strLatLong = '${position.latitude}, ${position.longitude}';
      });
      getAddressFromLongLat(position);
    } catch (e) {
      setState(() {
        strAlamat = 'Gagal mendapatkan lokasi';
      });
    }
  }

  Future<Position> getGeoLocationPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
      return Future.error('Location service Not Enabled');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permission denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Location permission denied forever, we cannot access',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
      ),
    );
  }

  Future getAddressFromLongLat(Position position) async {
    latitude = position.latitude;
    longitude = position.longitude;

    List<Placemark> placemarks = await placemarkFromCoordinates(
      latitude,
      longitude,
    );

    Placemark place = placemarks[0];
    setState(() {
      strAlamat = '${place.subLocality}, ${place.subAdministrativeArea}';
      strKota = '${place.subAdministrativeArea}';
      prayerFuture = getJadwal();
    });
  }

  Future<ModelAdzan> getJadwal() async {
    var url = Uri.parse(
      'https://api.aladhan.com/v1/timingsByCity/${GetDateToday.getDateToday3()}?city=${strKota!}&country=Indonesia&method=5',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      return ModelAdzan.fromJson(data);
    } else {
      throw Exception('Unexpected error occured!');
    }
  }

  @override
  initState() {
    getLocation();
    strTimeNow = _formatDateTime(DateTime.now());
    timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => getTime());
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(
            'assets/images/ic_prayer.png',
            width: 40,
            height: 40,
          ),
        ),
        title: const Text(
          'Jadwal Sholat',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1F1F1F),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Color(0xFF1F1F1F)),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        children: [
          Stack(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 5,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    "assets/images/bg_masjid.jpg",
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned.fill(
                bottom: 100,
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    strTimeNow ?? '--:--:--',
                    style: const TextStyle(
                      fontSize: 64,
                      color: Color(0xFFFFB030),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                top: 140,
                child: Column(
                  children: [
                    Text(
                      strDate,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(color: Colors.white, height: 2, width: 250),
                    const SizedBox(height: 10),
                    Text(
                      VariableGlobal.strInfoTime,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                bottom: 25,
                child: Container(
                  margin: const EdgeInsets.only(top: 220, left: 30, right: 30),
                  height: 20,
                  width: size.width,
                  decoration: const BoxDecoration(
                    color: Color(0x45FFFFFF),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: Row(
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 6),
                        child: Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 14,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 10, right: 10),
                        child: Text(
                          strAlamat,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Card(
            margin: const EdgeInsets.all(14),
            clipBehavior: Clip.antiAlias,
            elevation: 5,
            color: Colors.white,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            // PERBAIKAN 1: SizedBox(height: size.height * 0.55) DIHAPUS
            child: FutureBuilder(
              future: prayerFuture,
              builder: (BuildContext context, snapshot) {
                // PERBAIKAN 2: Logika FutureBuilder dirapikan
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Lottie.asset(
                    'assets/raw/no_connection.json', // Sebaiknya ganti dengan animasi loading
                    width: size.width,
                    height: 200, // Diberi tinggi agar tidak infinite
                  );
                } else if (snapshot.hasError) {
                  return SizedBox(
                    height: 200,
                    child: Center(
                      child: Text(
                        "Ups, Error: ${snapshot.error}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  );
                } else if (!snapshot.hasData) {
                  return const SizedBox(
                    height: 200,
                    child: Center(child: Text("Data tidak ditemukan")),
                  );
                } else {
                  var items = snapshot.data as ModelAdzan;

                  var now = DateTime.now();
                  int dateHours = 0;
                  var formatterHour = DateFormat('HHmm');
                  dateHours = int.parse('1${formatterHour.format(now)}');

                  // Logika pengecekan waktu (bisa juga menggunakan VariableGlobal.updateInfoTime)
                  if (dateHours >=
                          int.parse(
                            '1${items.strImsak.toString().replaceAll(':', '')}',
                          ) &&
                      dateHours <
                          int.parse(
                            '1${items.strSubuh.toString().replaceAll(':', '')}',
                          )) {
                    VariableGlobal.strInfoTime = 'Saatnya Imsak';
                  } else if (dateHours >=
                          int.parse(
                            '1${items.strSubuh.toString().replaceAll(':', '')}',
                          ) &&
                      dateHours <
                          int.parse(
                            '1${items.strFajar.toString().replaceAll(':', '')}',
                          )) {
                    VariableGlobal.strInfoTime = 'Menuju Waktu Subuh';
                  } else if (dateHours >=
                          int.parse(
                            '1${items.strFajar.toString().replaceAll(':', '')}',
                          ) &&
                      dateHours <
                          int.parse(
                            '1${items.strZuhur.toString().replaceAll(':', '')}',
                          )) {
                    VariableGlobal.strInfoTime = 'Menuju Waktu Zuhur';
                  } else if (dateHours >=
                          int.parse(
                            '1${items.strZuhur.toString().replaceAll(':', '')}',
                          ) &&
                      dateHours <
                          int.parse(
                            '1${items.strAshar.toString().replaceAll(':', '')}',
                          )) {
                    VariableGlobal.strInfoTime = 'Menuju Waktu Ashar';
                  } else if (dateHours >=
                          int.parse(
                            '1${items.strAshar.toString().replaceAll(':', '')}',
                          ) &&
                      dateHours <
                          int.parse(
                            '1${items.strMaghrib.toString().replaceAll(':', '')}',
                          )) {
                    VariableGlobal.strInfoTime = 'Menuju Waktu Maghrib';
                  } else if (dateHours >=
                          int.parse(
                            '1${items.strMaghrib.toString().replaceAll(':', '')}',
                          ) &&
                      dateHours <
                          int.parse(
                            '1${items.strIsya.toString().replaceAll(':', '')}',
                          )) {
                    VariableGlobal.strInfoTime = 'Menuju Waktu Isya';
                  } else {
                    VariableGlobal.strInfoTime = "Selamat Beristirahat 😊";
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    // PERBAIKAN 3: mainAxisAlignment: MainAxisAlignment.spaceAround DIHAPUS
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: 20, right: 20, top: 20),
                        child: Text(
                          'Jadwal Sholat Hari ini:',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            color: Color(0xFF1F1F1F),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // PERBAIKAN 4: Expanded DIHAPUS
                      ListView(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        children: [
                          _buildSholatRow(
                            'assets/raw/raw_imsak.json',
                            'Waktu Imsak',
                            items.strImsak.toString(),
                          ),
                          const SizedBox(height: 15),
                          _buildSholatRow(
                            'assets/raw/raw_subuh.json',
                            'Waktu Subuh',
                            items.strSubuh.toString(),
                          ),
                          const SizedBox(height: 15),
                          _buildSholatRow(
                            'assets/raw/raw_terbit.json',
                            'Waktu Fajar',
                            items.strFajar.toString(),
                          ),
                          const SizedBox(height: 15),
                          _buildSholatRow(
                            'assets/raw/raw_zuhur.json',
                            'Waktu Zuhur',
                            items.strZuhur.toString(),
                          ),
                          const SizedBox(height: 15),
                          _buildSholatRow(
                            'assets/raw/raw_ashar.json',
                            'Waktu Ashar',
                            items.strAshar.toString(),
                          ),
                          const SizedBox(height: 15),
                          _buildSholatRow(
                            'assets/raw/raw_maghrib.json',
                            'Waktu Maghrib',
                            items.strMaghrib.toString(),
                          ),
                          const SizedBox(height: 15),
                          _buildSholatRow(
                            'assets/raw/raw_isya.json',
                            'Waktu Isya',
                            items.strIsya.toString(),
                          ),
                          const SizedBox(
                            height: 20,
                          ), // Padding bawah di dalam Card
                        ],
                      ),
                    ],
                  );
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              14,
              0,
              14,
              90,
            ), // Padding 90 agar tidak tertutup FAB
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 8,
                ),
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFEAF0E4),
                  child: Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xFF526B45),
                  ),
                ),
                title: const Text(
                  'Fitur Islami',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Arah kiblat, kalender Hijriah, Asmaul Husna, dan Al-Qur’an',
                ),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PageFiturIslami()),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PageListJadwal()),
          );
        },
        label: const Text(
          'Lihat Semua Jadwal',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        icon: const Icon(
          Icons.align_horizontal_left,
          color: Colors.white,
          size: 12,
        ),
        backgroundColor: Colors.blue,
      ),
    );
  }

  // PERBAIKAN 5: Membuat Widget Helper untuk merapikan kode (DRY - Don't Repeat Yourself)
  Widget _buildSholatRow(String lottiePath, String title, String time) {
    return Row(
      children: [
        Lottie.asset(lottiePath, width: 50, height: 50),
        const SizedBox(width: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, color: Color(0xFF353C4C)),
              textAlign: TextAlign.center,
            ),
            Text(
              time,
              style: const TextStyle(
                fontSize: 16,
                fontWeight:
                    FontWeight.bold, // Dibuat bold agar jam lebih menonjol
                color: Color(0xFF353C4C),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ],
    );
  }
}

class VariableGlobal {
  static String strInfoTime = "Memuat...";

  static void updateInfoTime(int dateHours, dynamic items) {
    if (dateHours >=
            int.parse('1${items.strImsak.toString().replaceAll(':', '')}') &&
        dateHours <
            int.parse('1${items.strSubuh.toString().replaceAll(':', '')}')) {
      strInfoTime = 'Saatnya Imsak';
    } else if (dateHours >=
            int.parse('1${items.strSubuh.toString().replaceAll(':', '')}') &&
        dateHours <
            int.parse('1${items.strFajar.toString().replaceAll(':', '')}')) {
      strInfoTime = 'Menuju Waktu Subuh';
    } else if (dateHours >=
            int.parse('1${items.strFajar.toString().replaceAll(':', '')}') &&
        dateHours <
            int.parse('1${items.strZuhur.toString().replaceAll(':', '')}')) {
      strInfoTime = 'Menuju Waktu Zuhur';
    } else if (dateHours >=
            int.parse('1${items.strZuhur.toString().replaceAll(':', '')}') &&
        dateHours <
            int.parse('1${items.strAshar.toString().replaceAll(':', '')}')) {
      strInfoTime = 'Menuju Waktu Ashar';
    } else if (dateHours >=
            int.parse('1${items.strAshar.toString().replaceAll(':', '')}') &&
        dateHours <
            int.parse('1${items.strMaghrib.toString().replaceAll(':', '')}')) {
      strInfoTime = 'Menuju Waktu Maghrib';
    } else if (dateHours >=
            int.parse('1${items.strMaghrib.toString().replaceAll(':', '')}') &&
        dateHours <
            int.parse('1${items.strIsya.toString().replaceAll(':', '')}')) {
      strInfoTime = 'Menuju Waktu Isya';
    } else {
      strInfoTime = "Selamat Beristirahat 😊";
    }
  }
}

class GetDateToday {
  static String getDateToday3() {
    var now = DateTime.now();
    var formatter = DateFormat('dd-MM-yyyy');
    return formatter.format(now);
  }
}
