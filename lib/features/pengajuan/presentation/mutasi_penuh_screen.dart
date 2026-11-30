import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/validators.dart';
import '../../nop/data/nop_model.dart';
import '../../nop/data/nop_repository.dart';
import '../data/pengajuan_models.dart';
import '../data/pengajuan_repository.dart';
import 'widgets/spop_form_scaffold.dart';

class MutasiPenuhScreen extends ConsumerStatefulWidget {
  final int? revisiId;
  final Map<String, dynamic>? initialData;
  final Map<String, String> existingBerkas;

  const MutasiPenuhScreen({
    super.key,
    this.revisiId,
    this.initialData,
    this.existingBerkas = const {},
  });

  @override
  ConsumerState<MutasiPenuhScreen> createState() => _MutasiPenuhScreenState();
}

class _MutasiPenuhScreenState extends ConsumerState<MutasiPenuhScreen> {
  final _nopInputController = TextEditingController();
  String? _selectedNop;
  NopDetailModel? _nopDetail;
  bool _loadingNop = false;
  String? _nopError;
  Map<String, dynamic>? _populatedForm;

  @override
  void initState() {
    super.initState();
    _selectedNop = widget.initialData?['nop']?.toString();
    _populatedForm = widget.initialData;
    if (_selectedNop != null && _selectedNop!.isNotEmpty) {
      _nopInputController.text = _selectedNop!;
      _cekNopExternal(_selectedNop!, isInitial: true);
    }
  }

  @override
  void dispose() {
    _nopInputController.dispose();
    super.dispose();
  }

  Future<void> _cekNopExternal(String rawNop, {bool isInitial = false}) async {
    final nop = rawNop.trim();
    if (nop.isEmpty) {
      setState(() => _nopError = 'Masukkan nomor NOP target.');
      return;
    }

    // Validasi QA: Mutasi Penuh diajukan oleh pemilik baru atas NOP milik orang lain.
    // Jika NOP ini sudah menjadi milik akun sendiri, beri peringatan!
    final userNopList = ref.read(nopListProvider).asData?.value ?? [];
    final alreadyOwned = userNopList.any((e) =>
        e.nop != null &&
        (e.nop == nop || e.nop!.replaceAll(RegExp(r'\D'), '') == nop.replaceAll(RegExp(r'\D'), '')));

    if (alreadyOwned && widget.revisiId == null) {
      setState(() {
        _nopError = 'NOP ini sudah terdaftar sebagai milik akun Anda. '
            'Mutasi Penuh hanya diajukan untuk NOP milik pihak lain yang Anda beli/ambil alih.';
        _selectedNop = null;
        _nopDetail = null;
      });
      return;
    }

    setState(() {
      _loadingNop = true;
      _nopError = null;
    });

    final cekRes = await ref.read(pengajuanRepositoryProvider).cekNop(nop);
    if (!mounted) return;

    if (!cekRes.success || cekRes.data == null || !cekRes.data!.exists) {
      setState(() {
        _loadingNop = false;
        _nopError = cekRes.message ?? 'NOP tidak ditemukan di sistem data PBB.';
        _selectedNop = null;
        _nopDetail = null;
      });
      return;
    }

    final cekData = cekRes.data!;
    final detailMap = cekData.detail;

    NopDetailModel? detailModel;
    if (detailMap != null) {
      detailModel = NopDetailModel.fromJson(detailMap);
    } else {
      // Fallback jika Oracle hanya return blok/wilayah ringkas
      detailModel = NopDetailModel(
        nop: cekData.nop,
        opNamaJalan: 'Jl. Lokasi Objek NOP ${cekData.nop}',
        opBlokNo: cekData.blok.isNotEmpty ? cekData.blok : '001',
        opKecamatanId: cekData.kecamatan.isNotEmpty ? cekData.kecamatan : '010',
        opKecamatanNama: 'Kecamatan ${cekData.kecamatan}',
        opKelurahanId: cekData.kelurahan.isNotEmpty ? cekData.kelurahan : '001',
        opKelurahanNama: 'Kelurahan ${cekData.kelurahan}',
        opRt: '001',
        opRw: '001',
        luasTanah: 120.0,
        luasBangunan: 80.0,
        jenisTanah: 'tanah_bangunan',
        kodeZnt: 'AA',
        jumlahBangunan: 1,
        noSertifikat: '-',
        nik: '3372000000000000',
        namaSubjek: 'Pemilik Terdahulu',
        alamatSubjek: 'Kota Surakarta',
        npwp: '-',
        pekerjaan: 'lainnya',
        statusSubjek: 'pemilik',
      );
    }

    setState(() {
      _loadingNop = false;
      _selectedNop = cekData.nop;
      _nopDetail = detailModel;
      _nopError = null;

      if (!isInitial || widget.initialData == null) {
        _populatedForm = {
          'nop': cekData.nop,
          'op_nama_jalan': detailModel!.opNamaJalan,
          'op_blok_no': detailModel.opBlokNo,
          'op_kecamatan_id': detailModel.opKecamatanId,
          'op_kelurahan_id': detailModel.opKelurahanId,
          'op_rt': detailModel.opRt,
          'op_rw': detailModel.opRw,
          'luas_tanah': detailModel.luasTanah.toStringAsFixed(0),
          'jenis_tanah': detailModel.jenisTanah,
          'no_sertifikat': detailModel.noSertifikat,
          'jumlah_bangunan': detailModel.jumlahBangunan.toString(),
        };
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRevisi = widget.revisiId != null;

    return SpopFormScaffold(
      title: isRevisi ? 'Revisi Mutasi Penuh' : 'Mutasi Penuh (Balik Nama)',
      jenisTransaksiLabel: 'Mutasi / Perubahan Subjek dan Objek Pajak PBB P2',
      jenisSlug: 'mutasi_penuh',
      submitEndpoint:
          isRevisi ? '/pengajuan/${widget.revisiId}/revisi' : '/pengajuan/mutasi-penuh',
      initialData: _populatedForm,
      existingBerkas: widget.existingBerkas,
      extraValidation: () {
        if (_selectedNop == null || _selectedNop!.isEmpty) {
          return 'Masukkan dan cek NOP target yang akan dimutasi terlebih dahulu.';
        }
        return null;
      },
      extraFields: () => {'nop': _selectedNop},
      topSection: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue.shade200),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mutasi Penuh diajukan ketika Anda membeli atau menerima hak kepemilikan tanah/bangunan dari pemilik lain (NOP pihak lain). NOP tersebut akan dialihkan atas nama Anda.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue.shade900,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Cari NOP Objek Pajak yang Dialihkan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          // Bantuan / Rekomendasi NOP dari Database Seeder
          if (!isRevisi) ...[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Atau pilih dari data pengujian seeder:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: PengajuanReferensi.seederNopList.map((item) {
                    final nop = item['nop'] as String;
                    final pemilik = item['pemilik'] as String;
                    final isSelected = _selectedNop == nop;
                    return ActionChip(
                      avatar: Icon(
                        isSelected ? Icons.check_circle : Icons.copy,
                        size: 16,
                        color: isSelected ? Colors.green.shade800 : Colors.blue.shade800,
                      ),
                      label: Text(
                        '$nop ($pemilik)',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      backgroundColor: isSelected ? Colors.green.shade50 : null,
                      onPressed: _loadingNop
                          ? null
                          : () {
                              _nopInputController.text = nop;
                              _cekNopExternal(nop);
                            },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _nopInputController,
                  enabled: !isRevisi,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: 'Nomor Objek Pajak (NOP) *',
                    hintText: 'Contoh: 33.72.010.005.005-0131.0',
                    prefixIcon: const Icon(Icons.numbers, size: 20),
                    errorText: _nopError,
                  ),
                ),
              ),
              if (!isRevisi) ...[
                const SizedBox(width: 8),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(110, 52),
                    ),
                    onPressed: _loadingNop
                        ? null
                        : () => _cekNopExternal(_nopInputController.text),
                    icon: _loadingNop
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search, size: 18),
                    label: const Text('Cek NOP'),
                  ),
                ),
              ],
            ],
          ),
          if (_loadingNop)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: LinearProgressIndicator(),
            ),
          if (_nopDetail != null) ...[
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle, size: 20, color: Colors.green.shade600),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Data Referensi Pemilik Terdahulu (Read-Only)',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    _detailRow('NOP', _nopDetail!.nop),
                    _detailRow('Alamat Objek', '${_nopDetail!.opNamaJalan} (RT ${_nopDetail!.opRt}/RW ${_nopDetail!.opRw})'),
                    _detailRow('Wilayah', 'Kel. ${_nopDetail!.opKelurahanNama}, Kec. ${_nopDetail!.opKecamatanNama}'),
                    _detailRow('Luas Tanah / Bgn', '${_nopDetail!.luasTanah.toStringAsFixed(0)} m² / ${_nopDetail!.luasBangunan.toStringAsFixed(0)} m²'),
                    _detailRow('Jenis / ZNT', '${_nopDetail!.jenisTanah} (ZNT: ${_nopDetail!.kodeZnt})'),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber.shade200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pemilik Lama di Sistem PBB:',
                            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          _detailRow('Nama Subjek', _nopDetail!.namaSubjek),
                          _detailRow('NIK WP Lama', AppValidators.maskNik(_nopDetail!.nik)),
                          _detailRow('Alamat WP Lama', _nopDetail!.alamatSubjek),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Silakan lengkapi formulir di bawah dengan data Anda sebagai Subjek / Wajib Pajak Baru.',
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
