import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/validators.dart';
import '../../nop/data/nop_model.dart';
import '../../nop/data/nop_repository.dart';
import '../data/pengajuan_models.dart';
import '../data/pengajuan_repository.dart';
import 'widgets/berkas_upload_section.dart';

class _BidangFormState {
  final opNamaJalan = TextEditingController();
  final opBlokNo = TextEditingController();
  final opRt = TextEditingController();
  final opRw = TextEditingController();

  final nik = TextEditingController();
  final namaSubjek = TextEditingController();
  final noTelp = TextEditingController();
  final npwp = TextEditingController();
  final wpNamaJalan = TextEditingController();
  final wpBlokNo = TextEditingController();
  final wpKelurahan = TextEditingController();
  final wpRt = TextEditingController();
  final wpRw = TextEditingController();
  final wpKecamatan = TextEditingController();
  final wpKabupatenKota = TextEditingController(text: 'Surakarta');
  final wpKodePos = TextEditingController();

  final luasTanah = TextEditingController();
  final noSertifikat = TextEditingController();
  final jumlahBangunan = TextEditingController(text: '0');

  String statusSubjek = 'pemilik';
  String pekerjaan = 'lainnya';
  String jenisTanah = 'tanah_bangunan';
  String? geometryGeoJson;
  final Map<String, UploadedBerkas> uploadedBerkas = {};

  void fillFromNopDetail(NopDetailModel detail, {double? suggestedLuas}) {
    opNamaJalan.text = detail.opNamaJalan;
    opBlokNo.text = detail.opBlokNo;
    opRt.text = detail.opRt;
    opRw.text = detail.opRw;

    nik.text = detail.nik;
    namaSubjek.text = detail.namaSubjek;
    wpNamaJalan.text = detail.alamatSubjek;
    wpKelurahan.text = detail.opKelurahanNama;
    wpKecamatan.text = detail.opKecamatanNama;
    wpRt.text = detail.opRt;
    wpRw.text = detail.opRw;
    npwp.text = detail.npwp == '-' ? '' : detail.npwp;
    noSertifikat.text = detail.noSertifikat == '-' ? '' : detail.noSertifikat;
    if (suggestedLuas != null && suggestedLuas > 0) {
      luasTanah.text = suggestedLuas.toStringAsFixed(0);
    }
    if (PengajuanReferensi.statusSubjek.containsKey(detail.statusSubjek)) {
      statusSubjek = detail.statusSubjek;
    }
    if (PengajuanReferensi.pekerjaan.containsKey(detail.pekerjaan)) {
      pekerjaan = detail.pekerjaan;
    }
    if (PengajuanReferensi.jenisTanah.containsKey(detail.jenisTanah)) {
      jenisTanah = detail.jenisTanah;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'op_nama_jalan': opNamaJalan.text.trim(),
      'op_blok_no': opBlokNo.text.trim(),
      'op_rt': opRt.text.trim(),
      'op_rw': opRw.text.trim(),
      'nik': nik.text.trim(),
      'status_subjek': statusSubjek,
      'pekerjaan': pekerjaan,
      'nama_subjek': namaSubjek.text.trim(),
      'no_telp': noTelp.text.trim(),
      'npwp': npwp.text.replaceAll(RegExp(r'[\.\-]'), '').trim(),
      'wp_nama_jalan': wpNamaJalan.text.trim(),
      'wp_blok_no': wpBlokNo.text.trim(),
      'wp_kelurahan': wpKelurahan.text.trim(),
      'wp_rt': wpRt.text.trim(),
      'wp_rw': wpRw.text.trim(),
      'wp_kecamatan': wpKecamatan.text.trim(),
      'wp_kabupaten_kota': wpKabupatenKota.text.trim(),
      'wp_kode_pos': wpKodePos.text.trim(),
      'luas_tanah': luasTanah.text.trim().replaceAll(',', '.'),
      'jenis_tanah': jenisTanah,
      'no_sertifikat': noSertifikat.text.trim(),
      'jumlah_bangunan': int.tryParse(jumlahBangunan.text.trim()) ?? 0,
      'geometry': geometryGeoJson,
    };
  }

  void dispose() {
    opNamaJalan.dispose();
    opBlokNo.dispose();
    opRt.dispose();
    opRw.dispose();
    nik.dispose();
    namaSubjek.dispose();
    noTelp.dispose();
    npwp.dispose();
    wpNamaJalan.dispose();
    wpBlokNo.dispose();
    wpKelurahan.dispose();
    wpRt.dispose();
    wpRw.dispose();
    wpKecamatan.dispose();
    wpKabupatenKota.dispose();
    wpKodePos.dispose();
    luasTanah.dispose();
    noSertifikat.dispose();
    jumlahBangunan.dispose();
  }
}

class MutasiSebagianScreen extends ConsumerStatefulWidget {
  const MutasiSebagianScreen({super.key});

  @override
  ConsumerState<MutasiSebagianScreen> createState() =>
      _MutasiSebagianScreenState();
}

class _MutasiSebagianScreenState extends ConsumerState<MutasiSebagianScreen> {
  final _formKey = GlobalKey<FormState>();
  final _keteranganController = TextEditingController();

  final List<_BidangFormState> _bidangList = [
    _BidangFormState(),
    _BidangFormState(),
  ];

  Map<String, List<String>>? _serverErrors;

  String? _selectedNop;
  NopDetailModel? _nopDetail;
  bool _loadingNopDetail = false;
  bool _pernyataanChecked = false;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _keteranganController.dispose();
    for (final b in _bidangList) {
      b.dispose();
    }
    super.dispose();
  }

  Future<void> _onNopChanged(String? val) async {
    setState(() {
      _selectedNop = val;
      _nopDetail = null;
    });

    if (val != null && val.isNotEmpty) {
      setState(() => _loadingNopDetail = true);
      final res = await ref.read(nopRepositoryProvider).getNopDetail(val);
      if (!mounted) return;
      setState(() {
        _loadingNopDetail = false;
        _nopDetail = res.data;
        if (_nopDetail != null) {
          final avg = _nopDetail!.luasTanah / _bidangList.length;
          for (final b in _bidangList) {
            if (b.opNamaJalan.text.isEmpty) {
              b.fillFromNopDetail(_nopDetail!, suggestedLuas: avg);
            }
          }
        }
      });
    }
  }

  void _addBidang() {
    final newBidang = _BidangFormState();
    if (_nopDetail != null) {
      final avg = _nopDetail!.luasTanah / (_bidangList.length + 1);
      newBidang.fillFromNopDetail(_nopDetail!, suggestedLuas: avg);
    }
    setState(() => _bidangList.add(newBidang));
  }

  void _removeBidang(int index) {
    if (_bidangList.length <= 2) return;
    final removed = _bidangList.removeAt(index);
    removed.dispose();
    setState(() {});
  }

  Future<void> _openMapForBidang(int index) async {
    final res = await context.push<String>(
      '/pengajuan/sket-lokasi',
      extra: {'geometry': _bidangList[index].geometryGeoJson},
    );
    if (res != null && mounted) {
      setState(() => _bidangList[index].geometryGeoJson = res);
    }
  }

  double get _totalLuasBidang {
    return _bidangList.fold<double>(0.0, (sum, b) {
      final val = double.tryParse(b.luasTanah.text.trim().replaceAll(',', '.')) ?? 0.0;
      return sum + val;
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFFB91C1C),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _serverErrors = null);

    if (_selectedNop == null || _selectedNop!.isEmpty) {
      _showError('Pilih NOP Induk terlebih dahulu.');
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      _showError('Periksa kembali isian formulir yang masih merah.');
      return;
    }

    if (_nopDetail != null && _totalLuasBidang > _nopDetail!.luasTanah) {
      _showError(
        'Total luas tanah seluruh bidang (${_totalLuasBidang.toStringAsFixed(0)} m²) '
        'tidak boleh melebihi luas tanah NOP Induk (${_nopDetail!.luasTanah.toStringAsFixed(0)} m²).',
      );
      return;
    }

    for (var i = 0; i < _bidangList.length; i++) {
      final geo = _bidangList[i].geometryGeoJson;
      if (geo == null || geo.isEmpty) {
        _showError('Sket / denah lokasi (peta) untuk Bidang ${i + 1} wajib diisi.');
        return;
      }
    }

    final reqs = PengajuanReferensi.berkasForJenis('mutasi_sebagian');
    for (var i = 0; i < _bidangList.length; i++) {
      for (final req in reqs) {
        if (req.wajib && !_bidangList[i].uploadedBerkas.containsKey(req.key)) {
          _showError('Berkas wajib "${req.label}" pada Bidang ${i + 1} belum diunggah.');
          return;
        }
      }
    }

    if (!_pernyataanChecked) {
      _showError('Centang pernyataan subjek pajak terlebih dahulu.');
      return;
    }

    setState(() => _isSubmitting = true);
    final res = await ref.read(pengajuanRepositoryProvider).submitMutasiSebagian(
          nop: _selectedNop!,
          keterangan: _keteranganController.text.trim(),
          pernyataan: _pernyataanChecked,
          bidang: _bidangList.map((b) => b.toMap()).toList(),
          bidangBerkas: _bidangList.map((b) => b.uploadedBerkas).toList(),
        );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.success) {
      ref.invalidate(nopListProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.message ?? 'Pengajuan Mutasi Sebagian berhasil dikirim.'),
          backgroundColor: const Color(0xFF15803D),
        ),
      );
      context.go('/nop');
    } else {
      setState(() => _serverErrors = res.errors);
      String detailPesan = res.message ?? 'Gagal mengirim pengajuan.';
      if (res.errors != null && res.errors!.isNotEmpty) {
        final errEntries = res.errors!.entries
            .map((e) => '${e.key}: ${e.value.join(", ")}')
            .join('; ');
        detailPesan = '$detailPesan ($errEntries)';
      }
      _showError(detailPesan);
    }
  }

  Widget _buildLuasVisualisasi() {
    final maxLuas = _nopDetail!.luasTanah;
    final totalLuas = _totalLuasBidang;
    final isOver = totalLuas > maxLuas;
    final sisa = maxLuas - totalLuas;

    final colors = [
      const Color(0xFF9E1B22),
      const Color(0xFFD49E35),
      const Color(0xFF2E7D32),
      const Color(0xFF1565C0),
      const Color(0xFF6A1B9A),
      const Color(0xFFE65100),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isOver ? const Color(0xFFFEF2F2) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isOver ? const Color(0xFFEF4444) : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Visualisasi Pembagian Luas Tanah',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isOver
                      ? const Color(0xFFFEE2E2)
                      : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${totalLuas.toStringAsFixed(0)} / ${maxLuas.toStringAsFixed(0)} m²',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                    color: isOver
                        ? const Color(0xFFB91C1C)
                        : const Color(0xFF15803D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 14,
              color: Colors.grey.shade200,
              child: Row(
                children: [
                  for (var i = 0; i < _bidangList.length; i++)
                    Builder(
                      builder: (_) {
                        final luas = double.tryParse(
                              _bidangList[i].luasTanah.text.trim().replaceAll(',', '.'),
                            ) ??
                            0.0;
                        if (luas <= 0 || maxLuas <= 0) return const SizedBox.shrink();
                        final flex = ((luas / (isOver ? totalLuas : maxLuas)) * 1000).round().clamp(1, 1000);
                        return Expanded(
                          flex: flex,
                          child: Container(
                            margin: const EdgeInsets.only(right: 1.5),
                            color: colors[i % colors.length],
                          ),
                        );
                      },
                    ),
                  if (!isOver && sisa > 0 && maxLuas > 0)
                    Spacer(
                      flex: ((sisa / maxLuas) * 1000).round().clamp(1, 1000),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: List.generate(_bidangList.length, (i) {
              final luas = double.tryParse(
                    _bidangList[i].luasTanah.text.trim().replaceAll(',', '.'),
                  ) ??
                  0.0;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colors[i % colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Bidang ${i + 1}: ${luas.toStringAsFixed(0)} m²',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            isOver
                ? 'Peringatan: Total luas bidang (${totalLuas.toStringAsFixed(0)} m²) melebihi batas maksimal NOP Induk (${maxLuas.toStringAsFixed(0)} m²).'
                : 'Sisa luas yang belum terbagi: ${sisa.toStringAsFixed(0)} m² (Maksimal total ${maxLuas.toStringAsFixed(0)} m²).',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isOver ? FontWeight.w600 : FontWeight.normal,
              color: isOver ? const Color(0xFFB91C1C) : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBidangCard(int index, _BidangFormState b) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: ExpansionTile(
        initiallyExpanded: index == 0,
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        title: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Bidang Pecahan ${index + 1}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
            if (_bidangList.length > 2)
              IconButton(
                tooltip: 'Hapus Bidang',
                icon: const Icon(Icons.delete_outline, color: Color(0xFFB91C1C)),
                onPressed: () => _removeBidang(index),
              ),
          ],
        ),
        subtitle: Text(
          b.luasTanah.text.isNotEmpty
              ? 'Luas: ${b.luasTanah.text} m² · ${b.namaSubjek.text.isEmpty ? "Belum diisi" : b.namaSubjek.text}'
              : 'Ketuk untuk melengkapi data SPOP bidang ini',
          style: const TextStyle(fontSize: 12),
        ),
        children: [
          if (_nopDetail != null) ...[
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  setState(() {
                    b.fillFromNopDetail(
                      _nopDetail!,
                      suggestedLuas: _nopDetail!.luasTanah / _bidangList.length,
                    );
                  });
                },
                icon: const Icon(Icons.copy, size: 16),
                label: const Text('Salin Data dari NOP Induk', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Letak Objek Pajak',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: b.opNamaJalan,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Nama Jalan (Objek) *',
              counterText: '',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama jalan wajib diisi' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.opBlokNo,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'Blok & No. Rumah (Opsional)',
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: b.opRt,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'RT *',
                    counterText: '',
                  ),
                  validator: (v) => AppValidators.validateRtRw(v, 'RT'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: b.opRw,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'RW *',
                    counterText: '',
                  ),
                  validator: (v) => AppValidators.validateRtRw(v, 'RW'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Data Subjek Pajak',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: b.nik,
            keyboardType: TextInputType.number,
            maxLength: 16,
            decoration: const InputDecoration(
              labelText: 'Nomor KTP / NIK (16 digit) *',
              counterText: '',
            ),
            validator: AppValidators.validateNik,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            key: ValueKey('b_${index}_subjek_${b.statusSubjek}'),
            initialValue: PengajuanReferensi.statusSubjek.containsKey(b.statusSubjek)
                ? b.statusSubjek
                : PengajuanReferensi.statusSubjek.keys.first,
            decoration: const InputDecoration(labelText: 'Status Subjek *'),
            items: PengajuanReferensi.statusSubjek.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => b.statusSubjek = v);
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            key: ValueKey('b_${index}_pek_${b.pekerjaan}'),
            initialValue: PengajuanReferensi.pekerjaan.containsKey(b.pekerjaan)
                ? b.pekerjaan
                : PengajuanReferensi.pekerjaan.keys.first,
            decoration: const InputDecoration(labelText: 'Pekerjaan *'),
            items: PengajuanReferensi.pekerjaan.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => b.pekerjaan = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.namaSubjek,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Nama Subjek Pajak *',
              counterText: '',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Nama subjek wajib diisi' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.noTelp,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'No. Telp / No. HP *'),
            validator: AppValidators.validatePhone,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.npwp,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'NPWP (Opsional, 15 atau 16 digit)',
            ),
            validator: AppValidators.validateNpwp,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.wpNamaJalan,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Nama Jalan (Subjek) *',
              counterText: '',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.wpBlokNo,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'Blok & No. Rumah Subjek (Opsional)',
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.wpKelurahan,
            decoration: const InputDecoration(labelText: 'Kelurahan / Desa *'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: b.wpRt,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'RT Subjek *',
                    counterText: '',
                  ),
                  validator: (v) => AppValidators.validateRtRw(v, 'RT'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: b.wpRw,
                  keyboardType: TextInputType.number,
                  maxLength: 3,
                  decoration: const InputDecoration(
                    labelText: 'RW Subjek *',
                    counterText: '',
                  ),
                  validator: (v) => AppValidators.validateRtRw(v, 'RW'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.wpKecamatan,
            decoration: const InputDecoration(labelText: 'Kecamatan Subjek *'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.wpKabupatenKota,
            decoration: const InputDecoration(labelText: 'Kabupaten / Kota *'),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.wpKodePos,
            keyboardType: TextInputType.number,
            maxLength: 5,
            decoration: const InputDecoration(
              labelText: 'Kode Pos (5 digit) *',
              counterText: '',
            ),
            validator: AppValidators.validatePostalCode,
          ),
          const SizedBox(height: 16),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Data Tanah, Bangunan & Sket Lokasi',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: b.luasTanah,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Luas Tanah (m²) *'),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Luas tanah wajib diisi';
              final cleaned = v.trim().replaceAll(',', '.');
              final numVal = double.tryParse(cleaned);
              if (numVal == null || numVal <= 0) {
                return 'Luas tanah harus lebih dari 0';
              }
              if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(cleaned)) {
                return 'Maksimal 2 angka di belakang desimal';
              }
              return null;
            },
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            key: ValueKey('b_${index}_tanah_${b.jenisTanah}'),
            initialValue: PengajuanReferensi.jenisTanah.containsKey(b.jenisTanah)
                ? b.jenisTanah
                : PengajuanReferensi.jenisTanah.keys.first,
            decoration: const InputDecoration(labelText: 'Jenis Tanah *'),
            items: PengajuanReferensi.jenisTanah.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: (v) {
              if (v != null) setState(() => b.jenisTanah = v);
            },
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.noSertifikat,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'Nomor Sertifikat (Opsional)',
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: b.jumlahBangunan,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Jumlah Bangunan *'),
            validator: (v) {
              final parsed = int.tryParse(v?.trim() ?? '');
              if (parsed == null || parsed < 0) {
                return 'Isi bilangan bulat 0 atau lebih';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: Icon(
                b.geometryGeoJson != null
                    ? Icons.check_circle
                    : Icons.map_outlined,
                color: b.geometryGeoJson != null
                    ? const Color(0xFF15803D)
                    : Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                'Sket / Denah Lokasi Bidang ${index + 1} *',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
              ),
              subtitle: Text(
                b.geometryGeoJson != null
                    ? 'Koordinat lokasi sudah tersimpan'
                    : 'Ketuk untuk menandai titik atau bidang pada peta Solo',
                style: const TextStyle(fontSize: 12),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _openMapForBidang(index),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Lampiran Berkas Bidang ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
          const SizedBox(height: 8),
          BerkasUploadSection(
            requirements: PengajuanReferensi.berkasForJenis('mutasi_sebagian'),
            uploadedFiles: b.uploadedBerkas,
            serverErrors: _serverErrors,
            onFilePicked: (key, file) {
              setState(() => b.uploadedBerkas[key] = file);
            },
            onFileRemoved: (key) {
              setState(() => b.uploadedBerkas.remove(key));
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nopAsync = ref.watch(nopListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mutasi Sebagian / Pemecahan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: Colors.amber.shade300),
              ),
              color: const Color(0xFFFEF3C7),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: 20, color: Colors.amber.shade900),
                        const SizedBox(width: 8),
                        Text(
                          'Ketentuan Pemecahan Objek Pajak',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.amber.shade900,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '• Objek yang dipecah harus merupakan objek pajak milik pribadi (NOP akun Anda).\n'
                      '• Pemecahan membagi 1 objek menjadi 2 bidang atau lebih, dan masing-masing bidang mengisi data SPOP.\n'
                      '• Perhatian: Setelah disetujui, NOP Induk akan dinonaktifkan dan diterbitkan NOP baru untuk tiap bidang pecahan.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.brown.shade900,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            nopAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Gagal memuat daftar NOP.'),
              data: (items) {
                final validItems = items
                    .where((e) => e.nop != null && e.nop!.isNotEmpty)
                    .toList();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      key: ValueKey(_selectedNop),
                      initialValue: validItems.any((e) => e.nop == _selectedNop)
                          ? _selectedNop
                          : null,
                      decoration: const InputDecoration(labelText: 'NOP Induk *'),
                      items: validItems
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.nop,
                              child: Text(e.nop!),
                            ),
                          )
                          .toList(),
                      onChanged: _onNopChanged,
                      validator: (v) => v == null ? 'Pilih NOP Induk' : null,
                    ),
                    if (_loadingNopDetail)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (_nopDetail != null) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.info_outline, size: 18, color: Color(0xFF9E1B22)),
                                  SizedBox(width: 8),
                                  Text(
                                    'Data NOP Induk Terdaftar',
                                    style: TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              _buildDetailRow('Wajib Pajak', _nopDetail!.namaSubjek),
                              _buildDetailRow('Alamat Objek', '${_nopDetail!.opNamaJalan}, RT ${_nopDetail!.opRt} / RW ${_nopDetail!.opRw}'),
                              _buildDetailRow('Kelurahan', _nopDetail!.opKelurahanNama),
                              _buildDetailRow('Kecamatan', _nopDetail!.opKecamatanNama),
                              _buildDetailRow('Luas Tanah', '${_nopDetail!.luasTanah.toStringAsFixed(0)} m²'),
                              _buildDetailRow('Luas Bangunan', '${_nopDetail!.luasBangunan.toStringAsFixed(0)} m²'),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _keteranganController,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: 'Keterangan Pemecahan *',
                alignLabelWithHint: true,
                hintText: 'Jelaskan tujuan pemecahan objek pajak...',
                errorText: _serverErrors?['keterangan']?.first,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'Keterangan wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            if (_nopDetail != null) ...[
              _buildLuasVisualisasi(),
              const SizedBox(height: 16),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Data Bidang Pecahan (${_bidangList.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onPressed: _addBidang,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Bidang'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ..._bidangList.asMap().entries.map(
                  (entry) => _buildBidangCard(entry.key, entry.value),
                ),
            const SizedBox(height: 12),
            Text(
              'Pernyataan Subjek Pajak',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Card(
              child: CheckboxListTile(
                value: _pernyataanChecked,
                onChanged: (v) =>
                    setState(() => _pernyataanChecked = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  PengajuanReferensi.teksPernyataanSpop,
                  style: TextStyle(fontSize: 13, height: 1.45),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Kirim Pengajuan'),
            ),
          ],
        ),
      ),
    );
  }
}
