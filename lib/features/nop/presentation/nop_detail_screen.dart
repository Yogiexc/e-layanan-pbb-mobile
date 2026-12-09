import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/network/token_storage.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../pengajuan/data/pengajuan_models.dart';
import '../../pengajuan/data/pengajuan_repository.dart';
import '../data/nop_model.dart';
import 'status_badge.dart';

class NopDetailScreen extends ConsumerStatefulWidget {
  final NopItemModel item;

  const NopDetailScreen({super.key, required this.item});

  @override
  ConsumerState<NopDetailScreen> createState() => _NopDetailScreenState();
}

class _NopDetailScreenState extends ConsumerState<NopDetailScreen> {
  PengajuanDetailModel? _detail;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.item.pengajuanTerakhir != null) {
      _fetchDetail();
    }
  }

  Future<void> _showBerkasPreview(PengajuanBerkasItem b, String url) async {
    final token = await ref.read(tokenStorageProvider).getToken();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      b.namaJenis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.65,
              ),
              child: InteractiveViewer(
                child: Image.network(
                  url,
                  headers: token != null
                      ? {'Authorization': 'Bearer $token'}
                      : null,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) => Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'Gagal memuat pratinjau (${b.namaFile})',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 13, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _fetchDetail() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await ref
        .read(pengajuanRepositoryProvider)
        .getPengajuanDetail(widget.item.pengajuanTerakhir!.id);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (res.success && res.data != null) {
        _detail = res.data;
      } else {
        _error = res.message ?? 'Gagal memuat detail pengajuan.';
      }
    });
  }

  void _openRevisi() {
    if (_detail == null) return;
    final jenis = _detail!.jenis;
    final extra = {
      'revisiId': _detail!.id,
      'initialData': _detail!.formData,
      'existingBerkas': _detail!.berkasUrls,
    };

    if (jenis == 'mutasi_penuh') {
      context.push('/pengajuan/mutasi-penuh', extra: extra);
    } else if (jenis == 'mutasi_penggabungan') {
      context.push('/pengajuan/mutasi-penggabungan', extra: extra);
    } else {
      context.push('/pengajuan/objek-baru', extra: extra);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final st = (_detail?.status ?? item.status).toLowerCase();
    final isDitolak = st == 'ditolak' || st == 'perlu_revisi';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Objek & Pengajuan')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _fetchDetail,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (isDitolak && _detail?.catatanPenolakan != null) ...[
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFB91C1C)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.warning_amber_rounded,
                                    color: Color(0xFFB91C1C), size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'Catatan Penolakan Admin',
                                  style: TextStyle(
                                    color: Color(0xFFB91C1C),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _detail!.catatanPenolakan!,
                              style: const TextStyle(
                                color: Color(0xFF7F1D1D),
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _openRevisi,
                              icon: const Icon(Icons.edit_note),
                              label: const Text('Perbaiki dan Kirim Ulang'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    _detail?.nop ?? item.nop ?? 'NOP belum terbit',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                StatusBadge(status: _detail?.status ?? item.status),
                              ],
                            ),
                            const Divider(height: 24),
                            _InfoRow('Alamat Objek', item.alamat),
                            _InfoRow(
                              'Luas Tanah',
                              '${item.luasTanah.toStringAsFixed(0)} m²',
                            ),
                            if (_detail != null) ...[
                              _InfoRow('No. Pendaftaran', _detail!.nomor),
                              _InfoRow(
                                'Jenis Layanan',
                                _detail!.jenisLabel.isNotEmpty
                                    ? _detail!.jenisLabel
                                    : _detail!.jenis.replaceAll('_', ' '),
                              ),
                              if (_detail!.tahapLabel != null &&
                                  _detail!.tahapLabel!.isNotEmpty)
                                _InfoRow('Tahap Proses', _detail!.tahapLabel!),
                              if (_detail!.catatanAdmin != null &&
                                  _detail!.catatanAdmin!.isNotEmpty)
                                _InfoRow('Catatan Admin', _detail!.catatanAdmin!),
                            ] else if (item.pengajuanTerakhir != null) ...[
                              _InfoRow(
                                'No. Pendaftaran',
                                item.pengajuanTerakhir!.nomor,
                              ),
                              _InfoRow(
                                'Jenis Layanan',
                                item.pengajuanTerakhir!.jenis.replaceAll('_', ' '),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_detail != null) ...[
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Letak Objek Pajak',
                        children: [
                          _InfoRow('Nama Jalan', _val(_detail!.formData['op_nama_jalan'])),
                          _InfoRow('Blok / No. Rumah', _val(_detail!.formData['op_blok_no'])),
                          _InfoRow(
                            'RT / RW',
                            '${_val(_detail!.formData['op_rt'])} / ${_val(_detail!.formData['op_rw'])}',
                          ),
                          _InfoRow(
                            'Kelurahan',
                            _val(_detail!.formData['op_kelurahan_nama'] ?? _detail!.formData['op_kelurahan_id']),
                          ),
                          _InfoRow(
                            'Kecamatan',
                            _val(_detail!.formData['op_kecamatan_nama'] ?? _detail!.formData['op_kecamatan_id']),
                          ),
                          if (_hasVal(_detail!.formData['nop_bersama']))
                            _InfoRow('NOP Bersama', _val(_detail!.formData['nop_bersama'])),
                          if (_hasVal(_detail!.formData['no_sppt_lama']))
                            _InfoRow('No. SPPT Lama', _val(_detail!.formData['no_sppt_lama'])),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Data Tanah & Bangunan',
                        children: [
                          _InfoRow(
                            'Luas Tanah',
                            _hasVal(_detail!.formData['luas_tanah'])
                                ? '${_detail!.formData['luas_tanah']} m²'
                                : '${item.luasTanah.toStringAsFixed(0)} m²',
                          ),
                          _InfoRow(
                            'Jenis Tanah',
                            _val(_detail!.formData['jenis_tanah']).replaceAll('_', ' '),
                          ),
                          _InfoRow('Kode ZNT', _val(_detail!.formData['kode_znt'])),
                          _InfoRow('No. Sertifikat', _val(_detail!.formData['no_sertifikat'])),
                          _InfoRow('Jumlah Bangunan', _val(_detail!.formData['jumlah_bangunan'])),
                        ],
                      ),
                      if (_detail!.formData['geometry'] != null) ...[
                        const SizedBox(height: 16),
                        _SectionCard(
                          title: 'Titik / Bidang Lokasi (GeoJSON)',
                          children: [
                            _InfoRow('Tipe Geometri', _geoType(_detail!.formData['geometry'])),
                            _InfoRow('Koordinat', _geoCoords(_detail!.formData['geometry'])),
                            if (_buildMapPreview(_detail!.formData['geometry']) case final mapWidget?) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  height: 200,
                                  child: mapWidget,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      _SectionCard(
                        title: 'Data Subjek / Wajib Pajak',
                        children: [
                          _InfoRow('Nama Subjek', _val(_detail!.formData['nama_subjek'])),
                          _InfoRow(
                            'NIK',
                            AppValidators.maskNik(_detail!.formData['nik']?.toString()),
                          ),
                          _InfoRow(
                            'Status Subjek',
                            _val(_detail!.formData['status_subjek']).replaceAll('_', ' '),
                          ),
                          _InfoRow(
                            'Pekerjaan',
                            _val(_detail!.formData['pekerjaan']).replaceAll('_', ' '),
                          ),
                          _InfoRow('No. Telepon', _val(_detail!.formData['no_telp'])),
                          _InfoRow('NPWP', _val(_detail!.formData['npwp'])),
                          _InfoRow('Alamat Subjek', _formatAlamatSubjek(_detail!.formData)),
                        ],
                      ),
                      if (_detail!.berkasItems.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _SectionCard(
                          title: 'Berkas Terlampir (${_detail!.berkasItems.length})',
                          children: _detail!.berkasItems.map((b) {
                            final statusColor = b.statusVerifikasi == true
                                ? const Color(0xFF15803D)
                                : b.statusVerifikasi == false
                                    ? const Color(0xFFB91C1C)
                                    : Colors.grey.shade700;
                            final statusText = b.statusVerifikasi == true
                                ? 'Sesuai'
                                : b.statusVerifikasi == false
                                    ? 'Tidak Sesuai'
                                    : 'Belum Dicek';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.description_outlined, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                b.noBidang != null
                                                    ? '${b.namaJenis} (Bidang ${b.noBidang})'
                                                    : b.namaJenis,
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: statusColor.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                statusText,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: statusColor,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          b.namaFile,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                        if (b.catatan != null && b.catatan!.isNotEmpty)
                                          Text(
                                            'Catatan: ${b.catatan}',
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              color: Color(0xFFB91C1C),
                                            ),
                                          ),
                                        if (_detail!.berkasUrls[b.key] != null &&
                                            _detail!.berkasUrls[b.key]!.isNotEmpty)
                                          Padding(
                                            padding: const EdgeInsets.only(top: 6),
                                            child: OutlinedButton.icon(
                                              onPressed: () => _showBerkasPreview(
                                                b,
                                                _detail!.berkasUrls[b.key]!,
                                              ),
                                              icon: const Icon(Icons.visibility_outlined, size: 16),
                                              label: const Text('Lihat Lampiran'),
                                              style: OutlinedButton.styleFrom(
                                                visualDensity: VisualDensity.compact,
                                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      if (_detail!.riwayatStatus.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _SectionCard(
                          title: 'Riwayat Status',
                          children: _detail!.riwayatStatus.map((r) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.history, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${r.status.toUpperCase()} · ${r.oleh}',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        if (r.catatan != null && r.catatan!.isNotEmpty)
                                          Text(
                                            r.catatan!,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ],
                ),
    );
  }
  bool _hasVal(dynamic v) => v != null && v.toString().trim().isNotEmpty && v.toString().trim() != '-';

  String _val(dynamic v) => _hasVal(v) ? v.toString().trim() : '-';

  String _formatAlamatSubjek(Map<String, dynamic> f) {
    final parts = <String>[
      if (_hasVal(f['wp_nama_jalan'])) f['wp_nama_jalan'].toString().trim(),
      if (_hasVal(f['wp_blok_no'])) f['wp_blok_no'].toString().trim(),
      if (_hasVal(f['wp_rt']) || _hasVal(f['wp_rw']))
        'RT ${_val(f['wp_rt'])}/RW ${_val(f['wp_rw'])}',
      if (_hasVal(f['wp_kelurahan'])) f['wp_kelurahan'].toString().trim(),
      if (_hasVal(f['wp_kecamatan'])) f['wp_kecamatan'].toString().trim(),
      if (_hasVal(f['wp_kabupaten_kota'])) f['wp_kabupaten_kota'].toString().trim(),
      if (_hasVal(f['wp_kode_pos'])) f['wp_kode_pos'].toString().trim(),
    ];
    return parts.isEmpty ? '-' : parts.join(', ');
  }

  String _geoType(dynamic geo) {
    if (geo is Map) {
      return geo['type']?.toString() ?? '-';
    }
    return 'GeoJSON';
  }

  String _geoCoords(dynamic geo) {
    if (geo is Map && geo['coordinates'] != null) {
      final coords = geo['coordinates'];
      if (coords is List && coords.length >= 2 && coords[0] is num && coords[1] is num) {
        return 'Lat: ${coords[1]}, Lng: ${coords[0]}';
      }
      return coords.toString();
    }
    return geo.toString();
  }

  Widget? _buildMapPreview(dynamic geo) {
    if (geo is! Map || geo['coordinates'] == null) return null;
    final type = geo['type']?.toString();
    final coords = geo['coordinates'];

    LatLng? center;
    final List<Marker> markers = [];
    final List<Polygon> polygons = [];

    if (type == 'Point' && coords is List && coords.length >= 2) {
      final lng = (coords[0] as num?)?.toDouble();
      final lat = (coords[1] as num?)?.toDouble();
      if (lat != null && lng != null) {
        center = LatLng(lat, lng);
        markers.add(
          Marker(
            point: center,
            width: 36,
            height: 36,
            child: const Icon(Icons.location_on, color: AppTheme.primary, size: 34),
          ),
        );
      }
    } else if (type == 'Polygon' && coords is List && coords.isNotEmpty) {
      final ring = coords[0];
      if (ring is List && ring.isNotEmpty) {
        final pts = <LatLng>[];
        for (final p in ring) {
          if (p is List && p.length >= 2) {
            final lng = (p[0] as num?)?.toDouble();
            final lat = (p[1] as num?)?.toDouble();
            if (lat != null && lng != null) {
              pts.add(LatLng(lat, lng));
            }
          }
        }
        if (pts.isNotEmpty) {
          center = pts.first;
          polygons.add(
            Polygon(
              points: pts,
              color: AppTheme.primary.withValues(alpha: 0.25),
              borderColor: AppTheme.primary,
              borderStrokeWidth: 2.5,
            ),
          );
        }
      }
    }

    if (center == null) return null;

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 17,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'id.go.surakarta.elayanan_pbb',
        ),
        if (polygons.isNotEmpty) PolygonLayer(polygons: polygons),
        if (markers.isNotEmpty) MarkerLayer(markers: markers),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
