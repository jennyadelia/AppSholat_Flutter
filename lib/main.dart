import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:jadwal_sholat/page/page_home.dart'; // Sesuaikan path jika berbeda

Future<void> main() async {
  // Pastikan binding diinisialisasi sebelum memanggil fungsi async
  WidgetsFlutterBinding.ensureInitialized();

  // Setup format tanggal Indonesia
  Intl.defaultLocale = 'id_ID';
  await initializeDateFormatting('id_ID', null);

  // Setup Status Bar (Membuat warna status bar transparan dan ikon berwarna gelap)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Untuk Android
      statusBarBrightness: Brightness.light, // Untuk iOS
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF526B45);

    return MaterialApp(
      title: 'Jadwal Sholat',
      debugShowCheckedModeBanner: false,

      // --- LOKALISASI BAHASA INDONESIA ---
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('id', 'ID')],
      locale: const Locale('id', 'ID'),

      // -----------------------------------
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F4),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F8F4),
          foregroundColor: Color(0xFF263326),
          elevation: 0,
          centerTitle: false,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
      ),
      home: const PageHome(),
    );
  }
}
