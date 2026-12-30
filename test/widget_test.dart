import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dirosah/main.dart';

void main() {
  testWidgets('Dirosah mobile viewport (320x800) zero-overflow test across all tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const DirosahApp());

    // 1. Beranda
    expect(find.textContaining('Assalamu\'alaikum'), findsOneWidget);
    expect(find.text('AYAT PILIHAN HARI INI'), findsOneWidget);

    // 2. Sholat & Kiblat
    await tester.tap(find.text('Sholat').last);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Jadwal Sholat & Kiblat'), findsOneWidget);

    // 3. Mutaba'ah
    await tester.tap(find.text('Mutaba\'ah').last);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Mutaba\'ah Yaumiyah'), findsOneWidget);

    // 4. Rencana (Tabungan Umrah & Imsakiyah)
    await tester.tap(find.text('Rencana').last);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Rencana Ibadah & Umrah'), findsOneWidget);
    await tester.tap(find.text('Imsakiyah & Puasa').last);
    await tester.pump(const Duration(milliseconds: 350));

    // 5. Profil
    await tester.tap(find.text('Profil').last);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Profil & Pengaturan Hisab'), findsOneWidget);
  });
}
