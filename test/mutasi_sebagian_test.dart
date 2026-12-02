import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:e_layanan_pbb_mobile/core/theme/app_theme.dart';
import 'package:e_layanan_pbb_mobile/features/pengajuan/presentation/mutasi_sebagian_screen.dart';

void main() {
  testWidgets('MutasiSebagianScreen renders with AppTheme without layout exception', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const MutasiSebagianScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MutasiSebagianScreen), findsOneWidget);
    expect(find.text('Tambah Bidang'), findsOneWidget);
    expect(find.text('Lampiran Berkas Bidang 1'), findsOneWidget);
    expect(find.text('Lampiran KTP'), findsWidgets);
  });
}
