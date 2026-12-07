import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../data/nop_repository.dart';
import 'status_badge.dart';

class NopListScreen extends ConsumerStatefulWidget {
  const NopListScreen({super.key});

  @override
  ConsumerState<NopListScreen> createState() => _NopListScreenState();
}

class _NopListScreenState extends ConsumerState<NopListScreen> {
  String _selectedFilter = 'semua';
  String _searchQuery = '';
  final _searchController = TextEditingController();

  static const _filters = [
    ('semua', 'Semua'),
    ('terdaftar', 'Terdaftar'),
    ('menunggu', 'Menunggu'),
    ('ditolak', 'Ditolak'),
    ('disetujui', 'Disetujui'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nopAsync = ref.watch(nopListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Objek Pajak (NOP)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari NOP, alamat, atau nomor pengajuan...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                isDense: true,
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim().toLowerCase()),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final (key, label) = _filters[index];
                final active = _selectedFilter == key;
                final allItems = nopAsync.maybeWhen(data: (l) => l, orElse: () => []);
                final count = key == 'semua'
                    ? allItems.length
                    : allItems.where((e) => e.status.toLowerCase() == key).length;

                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                        decoration: BoxDecoration(
                          color: active ? Colors.white.withValues(alpha: 0.25) : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '$count',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  selected: active,
                  showCheckmark: false,
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  selectedColor: AppTheme.primary,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  side: BorderSide(
                    color: active
                        ? AppTheme.primary
                        : Theme.of(context).colorScheme.outline,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = key),
                );
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(nopListProvider),
              child: nopAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 52,
                          color: AppTheme.statusRejectedText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          error.toString().replaceAll('Exception: ', ''),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(nopListProvider),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (allItems) {
                  var items = _selectedFilter == 'semua'
                      ? allItems
                      : allItems
                          .where(
                            (e) =>
                                e.status.toLowerCase() == _selectedFilter,
                          )
                          .toList();

                  if (_searchQuery.isNotEmpty) {
                    items = items.where((e) {
                      final nopMatch = e.nop?.toLowerCase().contains(_searchQuery) ?? false;
                      final alamatMatch = e.alamat.toLowerCase().contains(_searchQuery);
                      final noPengajuan = e.pengajuanTerakhir?.nomor.toLowerCase().contains(_searchQuery) ?? false;
                      return nopMatch || alamatMatch || noPengajuan;
                    }).toList();
                  }

                  if (items.isEmpty) {
                    return ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(40),
                          child: Column(
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 56,
                                color: isDark
                                    ? AppTheme.textSecondaryDark
                                    : AppTheme.textSecondaryLight,
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Belum ada objek pajak',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _selectedFilter == 'semua'
                                    ? 'Ajukan Objek Baru atau Mutasi melalui tab Beranda.'
                                    : 'Tidak ada objek pajak dengan status ini.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  final totalAktif = allItems
                      .where((e) =>
                          e.status.toLowerCase() == 'terdaftar' ||
                          e.status.toLowerCase() == 'disetujui')
                      .length;
                  final totalLuas = allItems.fold<double>(
                    0.0,
                    (sum, e) => sum + e.luasTanah,
                  );

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.primary.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppTheme.primary.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SummaryStat(
                                label: 'Total Objek',
                                value: '${allItems.length}',
                              ),
                              _SummaryStat(
                                label: 'NOP Aktif',
                                value: '$totalAktif',
                              ),
                              _SummaryStat(
                                label: 'Total Luas',
                                value: '${totalLuas.toStringAsFixed(0)} m²',
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final statusColor = item.status.toLowerCase() == 'ditolak'
                          ? AppTheme.statusRejectedText
                          : item.status.toLowerCase() == 'menunggu'
                              ? AppTheme.statusPendingText
                              : AppTheme.statusApprovedText;

                      return Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Stitch-inspired color-coded top accent strip
                              Container(
                                height: 3.5,
                                color: statusColor,
                              ),
                              Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () => context.push('/nop/detail', extra: item),
                                  splashColor: AppTheme.primary.withValues(alpha: 0.06),
                                  child: Padding(
                                    padding: const EdgeInsets.all(18),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(7),
                                              decoration: BoxDecoration(
                                                color: statusColor.withValues(alpha: 0.1),
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: Icon(
                                                Icons.receipt_rounded,
                                                size: 16,
                                                color: statusColor,
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Flexible(
                                                    child: Text(
                                                      item.nop ?? 'NOP belum terbit',
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        fontWeight: FontWeight.w800,
                                                        letterSpacing: -0.2,
                                                        color: item.nop == null
                                                            ? (isDark
                                                                ? AppTheme.textSecondaryDark
                                                                : AppTheme.textSecondaryLight)
                                                            : Theme.of(context)
                                                                .colorScheme
                                                                .onSurface,
                                                      ),
                                                    ),
                                                  ),
                                                  if (item.nop != null) ...[
                                                    const SizedBox(width: 6),
                                                    InkWell(
                                                      borderRadius: BorderRadius.circular(6),
                                                      onTap: () {
                                                        Clipboard.setData(ClipboardData(text: item.nop!));
                                                        ScaffoldMessenger.of(context).showSnackBar(
                                                          SnackBar(
                                                            content: Text('NOP ${item.nop} disalin.'),
                                                            duration: const Duration(seconds: 2),
                                                            behavior: SnackBarBehavior.floating,
                                                          ),
                                                        );
                                                      },
                                                      child: Padding(
                                                        padding: const EdgeInsets.all(4),
                                                        child: Icon(
                                                          Icons.copy_rounded,
                                                          size: 15,
                                                          color: Theme.of(context).colorScheme.primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            StatusBadge(status: item.status),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Icon(
                                              Icons.location_on_outlined,
                                              size: 16,
                                              color: isDark
                                                  ? AppTheme.textSecondaryDark
                                                  : AppTheme.textSecondaryLight,
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                item.alamat,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (item.status.toLowerCase() == 'menunggu') ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.statusPendingText.withValues(alpha: 0.08),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.hourglass_top_rounded,
                                                  size: 14,
                                                  color: AppTheme.statusPendingText,
                                                ),
                                                const SizedBox(width: 6),
                                                Expanded(
                                                  child: Text(
                                                    item.nop == null || item.nop!.isEmpty
                                                        ? 'Tahap 1: Verifikasi Berkas & Penerbitan NOP'
                                                        : 'Tahap 2: Menunggu Penentuan ZNT',
                                                    style: TextStyle(
                                                      fontSize: 11.5,
                                                      fontWeight: FontWeight.w600,
                                                      color: AppTheme.statusPendingText,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 14),
                                        const Divider(),
                                        const SizedBox(height: 10),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.square_foot_rounded,
                                                  size: 15,
                                                  color: isDark
                                                      ? AppTheme.textSecondaryDark
                                                      : AppTheme.textSecondaryLight,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${item.luasTanah.toStringAsFixed(0)} m²',
                                                  style: TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                if (item.pengajuanTerakhir != null) ...[
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 7,
                                                      vertical: 2,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .outline
                                                          .withValues(alpha: 0.35),
                                                      borderRadius:
                                                          BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      item.pengajuanTerakhir!.nomor,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                        color: Theme.of(context)
                                                            .colorScheme
                                                            .onSurface,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 6),
                                                ],
                                                const Icon(
                                                  Icons.arrow_forward_ios_rounded,
                                                  size: 12,
                                                  color: Colors.grey,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        if (item.status.toLowerCase() == 'terdaftar' ||
                                            item.status.toLowerCase() == 'disetujui') ...[
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: OutlinedButton.icon(
                                                  style: OutlinedButton.styleFrom(
                                                    minimumSize: const Size(0, 36),
                                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                                  ),
                                                  onPressed: () => context.push('/pengajuan/mutasi-sebagian'),
                                                  icon: const Icon(Icons.call_split, size: 15),
                                                  label: const Text('Pecah NOP', style: TextStyle(fontSize: 12)),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: OutlinedButton.icon(
                                                  style: OutlinedButton.styleFrom(
                                                    minimumSize: const Size(0, 36),
                                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                                  ),
                                                  onPressed: () => context.push('/pengajuan/mutasi-penggabungan'),
                                                  icon: const Icon(Icons.merge_type, size: 15),
                                                  label: const Text('Gabung NOP', style: TextStyle(fontSize: 12)),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
        ),
      ],
    );
  }
}
