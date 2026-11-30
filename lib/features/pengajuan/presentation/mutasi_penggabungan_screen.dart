import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../nop/data/nop_repository.dart';
import '../data/pengajuan_models.dart';
import '../data/pengajuan_repository.dart';
import 'widgets/spop_form_scaffold.dart';

class MutasiPenggabunganScreen extends ConsumerStatefulWidget {
  final int? revisiId;
  final Map<String, dynamic>? initialData;
  final Map<String, String> existingBerkas;

  const MutasiPenggabunganScreen({
    super.key,
    this.revisiId,
    this.initialData,
    this.existingBerkas = const {},
  });

  @override
  ConsumerState<MutasiPenggabunganScreen> createState() =>
      _MutasiPenggabunganScreenState();
}

class _MutasiPenggabunganScreenState
    extends ConsumerState<MutasiPenggabunganScreen> {
  final _nopInputController = TextEditingController();
  final List<NopCekResult> _nopList = [];
  bool _isChecking = false;
  bool _deklarasiBersebelahan = false;
  String? _selectedNopInduk;
  Map<String, dynamic>? _populatedForm;

  @override
  void initState() {
    super.initState();
    _populatedForm = widget.initialData;
    if (widget.initialData != null) {
      final list = widget.initialData!['nop_list'];
      if (list is List) {
        for (final item in list) {
          if (item != null) {
            _checkAndAddNop(item.toString(), isInitial: true);
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _nopInputController.dispose();
    super.dispose();
  }

  /// Menentukan NOP paling kecil dari list NOP (secara digit murni/alfanumerik)
  String? _findSmallestNop(List<NopCekResult> list) {
    if (list.isEmpty) return null;
    final sorted = List<NopCekResult>.from(list);
    sorted.sort((a, b) {
      final cleanA = a.nop.replaceAll(RegExp(r'\D'), '');
      final cleanB = b.nop.replaceAll(RegExp(r'\D'), '');
      return cleanA.compareTo(cleanB);
    });
    return sorted.first.nop;
  }

  double get _totalLuasTanah {
    return _nopList.fold<double>(0.0, (sum, item) {
      final luas = (item.detail?['luas_tanah'] as num?)?.toDouble() ?? 0.0;
      return sum + luas;
    });
  }

  int get _totalJumlahBangunan {
    return _nopList.fold<int>(0, (sum, item) {
      final jml = (item.detail?['jumlah_bangunan'] as num?)?.toInt() ?? 0;
      return sum + jml;
    });
  }

  void _recalculateTotalsAndInduk() {
    if (_nopList.isEmpty) {
      _selectedNopInduk = null;
      return;
    }

    // Default NOP induk adalah NOP terkecil sesuai aturan SISMIOP / QA
    final smallest = _findSmallestNop(_nopList);
    _selectedNopInduk = smallest;

    // Ambil info dari NOP Induk untuk mengisi form dasar
    final indukItem = _nopList.firstWhere(
      (e) => e.nop == smallest,
      orElse: () => _nopList.first,
    );
    final detail = indukItem.detail;

    if (detail != null && widget.initialData == null) {
      _populatedForm = {
        'op_nama_jalan': detail['op_nama_jalan'] ?? detail['alamat'] ?? '',
        'op_blok_no': detail['op_blok_no'] ?? detail['kd_blok'] ?? '',
        'op_kecamatan_id': detail['op_kecamatan_id'] ?? '3372${indukItem.kecamatan}',
        'op_kelurahan_id': detail['op_kelurahan_id'] ?? '3372${indukItem.kecamatan}${indukItem.kelurahan}',
        'op_rt': detail['op_rt'] ?? '001',
        'op_rw': detail['op_rw'] ?? '001',
        'luas_tanah': _totalLuasTanah > 0 ? _totalLuasTanah.toStringAsFixed(0) : '100',
        'jenis_tanah': detail['jenis_tanah'] ?? 'tanah_bangunan',
        'no_sertifikat': detail['no_sertifikat'] ?? '-',
        'jumlah_bangunan': _totalJumlahBangunan > 0 ? _totalJumlahBangunan.toString() : '1',
      };
    }
  }

  Future<void> _checkAndAddNop(String rawNop, {bool isInitial = false}) async {
    final nop = rawNop.trim();
    if (nop.isEmpty) return;

    if (_nopList.any((e) =>
        e.nop == nop ||
        e.nop.replaceAll(RegExp(r'\D'), '') == nop.replaceAll(RegExp(r'\D'), ''))) {
      if (!isInitial) _showMsg('NOP sudah ada di dalam daftar penggabungan.');
      return;
    }

    // QA Check: NOP yang digabungkan harus merupakan milik pribadi (terdaftar di akun pengguna)
    final userNopList = ref.read(nopListProvider).asData?.value ?? [];
    if (userNopList.isNotEmpty) {
      final isOwned = userNopList.any((e) =>
          e.nop != null &&
          (e.nop == nop ||
              e.nop!.replaceAll(RegExp(r'\D'), '') == nop.replaceAll(RegExp(r'\D'), '')));
      if (!isOwned && widget.revisiId == null) {
        _showMsg(
          'NOP $nop bukan objek pajak milik akun Anda. Penggabungan hanya dapat dilakukan pada NOP milik sendiri.',
        );
        return;
      }
    }

    setState(() => _isChecking = true);
    final res = await ref.read(pengajuanRepositoryProvider).cekNop(nop);
    if (!mounted) return;
    setState(() => _isChecking = false);

    if (!res.success || res.data == null || !res.data!.exists) {
      _showMsg(res.message ?? 'NOP tidak ditemukan di basis data.');
      return;
    }

    final checked = res.data!;
    if (_nopList.isNotEmpty) {
      final first = _nopList.first;
      if (first.kecamatan != checked.kecamatan ||
          first.kelurahan != checked.kelurahan ||
          first.blok != checked.blok) {
        _showMsg(
          'NOP harus berada pada kecamatan, kelurahan, dan blok yang sama (Kec: ${first.kecamatan}, Kel: ${first.kelurahan}, Blok: ${first.blok}).',
        );
        return;
      }
    }

    setState(() {
      _nopList.add(checked);
      _nopInputController.clear();
      _recalculateTotalsAndInduk();
    });
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFFB91C1C)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nopAsync = ref.watch(nopListProvider);
    final isRevisi = widget.revisiId != null;

    return SpopFormScaffold(
      title: isRevisi ? 'Revisi Penggabungan' : 'Mutasi Penggabungan Objek',
      jenisTransaksiLabel: 'Mutasi Penggabungan Objek Pajak PBB P2',
      jenisSlug: 'mutasi_penggabungan',
      submitEndpoint: isRevisi
          ? '/pengajuan/${widget.revisiId}/revisi'
          : '/pengajuan/mutasi-penggabungan',
      initialData: _populatedForm,
      existingBerkas: widget.existingBerkas,
      showInfoTambahan: true,
      showKodeZnt: true,
      extraValidation: () {
        if (_nopList.length < 2) {
          return 'Tambahkan minimal 2 NOP milik Anda yang akan digabungkan.';
        }
        if (!_deklarasiBersebelahan) {
          return 'Centang deklarasi bahwa lokasi seluruh objek saling bersebelahan.';
        }
        return null;
      },
      extraFields: () => {
        'nop_induk': _selectedNopInduk,
        'nop_list[]': _nopList.map((e) => e.nop).toList(),
        'deklarasi_bersebelahan': _deklarasiBersebelahan,
      },
      topSection: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: Color(0xFF92400E)),
                    SizedBox(width: 6),
                    Text(
                      'Ketentuan Penggabungan Objek Pajak:',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  '1. Objek yang digabungkan adalah objek pajak milik pribadi (minimal 2 NOP).\n'
                  '2. Terletak pada Kecamatan, Kelurahan, dan Blok yang sama serta saling bersebelahan.\n'
                  '3. NOP yang dipertahankan sebagai NOP Induk adalah NOP dengan nomor urut terkecil.',
                  style: TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Pilihan Cepat dari Daftar NOP Akun
          nopAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (userNops) {
              final available = userNops.where((un) =>
                  un.nop != null &&
                  un.nop!.isNotEmpty &&
                  !_nopList.any((added) =>
                      added.nop == un.nop ||
                      added.nop.replaceAll(RegExp(r'\D'), '') ==
                          un.nop!.replaceAll(RegExp(r'\D'), ''))).toList();

              if (available.isEmpty) return const SizedBox.shrink();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih Cepat dari NOP Milik Anda:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: available.map((un) {
                      return ActionChip(
                        avatar: const Icon(Icons.add, size: 16),
                        label: Text(un.nop!, style: const TextStyle(fontSize: 12)),
                        onPressed: _isChecking
                            ? null
                            : () => _checkAndAddNop(un.nop!),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            },
          ),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _nopInputController,
                  decoration: const InputDecoration(
                    labelText: 'Atau Masukkan NOP Milik Anda',
                    hintText: 'Contoh: 33.72.010.005.005-0130.0',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(110, 48),
                  ),
                  onPressed: _isChecking
                      ? null
                      : () => _checkAndAddNop(_nopInputController.text),
                  icon: _isChecking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.add, size: 18),
                  label: const Text('Tambah'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Daftar NOP yang ditambahkan
          if (_nopList.isNotEmpty) ...[
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Column(
                children: _nopList.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final isInduk = item.nop == _selectedNopInduk;
                  final luas = (item.detail?['luas_tanah'] as num?)?.toDouble() ?? 0.0;
                  final bgn = (item.detail?['jumlah_bangunan'] as num?)?.toInt() ?? 0;

                  return Container(
                    decoration: BoxDecoration(
                      color: isInduk ? Colors.green.shade50 : Colors.white,
                      border: Border(
                        bottom: idx < _nopList.length - 1
                            ? BorderSide(color: Colors.grey.shade200)
                            : BorderSide.none,
                      ),
                    ),
                    child: ListTile(
                      dense: true,
                      leading: Icon(
                        isInduk ? Icons.stars : Icons.crop_landscape,
                        color: isInduk ? Colors.green.shade700 : Colors.grey.shade600,
                      ),
                      title: Row(
                        children: [
                          Text(
                            item.nop,
                            style: TextStyle(
                              fontWeight: isInduk ? FontWeight.bold : FontWeight.w600,
                              color: isInduk ? Colors.green.shade900 : Colors.black87,
                            ),
                          ),
                          if (isInduk) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.green.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'NOP INDUK (Terkecil)',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF065F46),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text(
                        'Kec. ${item.kecamatan} · Kel. ${item.kelurahan} · Blok ${item.blok}'
                        '${luas > 0 ? " | Luas: ${luas.toStringAsFixed(0)} m²" : ""}'
                        '${bgn > 0 ? " | Bgn: $bgn" : ""}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus NOP',
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          setState(() {
                            _nopList.removeAt(idx);
                            _recalculateTotalsAndInduk();
                          });
                        },
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),

            // Ringkasan Akumulasi Gabungan
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'NOP Induk yang Ditetapkan:',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        _selectedNopInduk ?? '-',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Luas Tanah Gabungan:', style: TextStyle(fontSize: 12)),
                      Text(
                        '${_totalLuasTanah.toStringAsFixed(0)} m²',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Jumlah Bangunan:', style: TextStyle(fontSize: 12)),
                      Text(
                        '$_totalJumlahBangunan bangunan',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: CheckboxListTile(
              value: _deklarasiBersebelahan,
              onChanged: (v) =>
                  setState(() => _deklarasiBersebelahan = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Saya menyatakan dengan sebenarnya bahwa seluruh objek pajak pada daftar NOP di atas lokasinya saling bersebelahan secara fisik dan merupakan milik pribadi.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
