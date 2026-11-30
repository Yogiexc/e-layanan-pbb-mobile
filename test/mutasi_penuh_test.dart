import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_layanan_pbb_mobile/features/pengajuan/presentation/mutasi_penuh_screen.dart';

void main() {
  testWidgets('MutasiPenuhScreen renders without exception', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: MutasiPenuhScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Screen elements
    expect(find.byType(MutasiPenuhScreen), findsOneWidget);
    expect(find.text('Nomor Objek Pajak (NOP) *'), findsOneWidget);
    expect(find.text('Cek NOP'), findsOneWidget);
  });
}

