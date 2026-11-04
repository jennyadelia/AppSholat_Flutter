import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jadwal_sholat/page/page_fitur_islami.dart';

void main() {
  testWidgets('halaman fitur Islami menampilkan empat fitur utama', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PageFiturIslami()));
    expect(find.text('Arah Kiblat'), findsOneWidget);
    expect(find.text('Kalender Hijriah'), findsOneWidget);
    expect(find.text('Asmaul Husna'), findsOneWidget);
    expect(find.text('Al-Qur’an'), findsOneWidget);
  });
}
