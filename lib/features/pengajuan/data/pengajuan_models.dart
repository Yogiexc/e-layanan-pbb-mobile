class WilayahItem {
  final String id;
  final String nama;

  const WilayahItem({required this.id, required this.nama});

  factory WilayahItem.fromJson(Map<String, dynamic> json) {
    return WilayahItem(
      id: json['id'].toString(),
      nama: json['nama'] as String? ?? '',
    );
  }
}

class BerkasRequirement {
  final String key;
  final String label;
  final bool wajib;

  const BerkasRequirement({
    required this.key,
    required this.label,
    required this.wajib,
  });
}

class PengajuanReferensi {
  static const Map<String, String> statusSubjek = {
    'pemilik': 'Pemilik',
    'penyewa': 'Penyewa',
    'pengelola': 'Pengelola',
    'pemangkai': 'Pemangkai',
    'sengketa': 'Sengketa',
  };

  static const Map<String, String> pekerjaan = {
    'pns': 'PNS',
    'abri': 'ABRI / TNI / Polri',
    'pensiunan': 'Pensiunan',
    'badan': 'Badan',
    'lainnya': 'Lainnya',
  };

  static const Map<String, String> jenisTanah = {
    'tanah_bangunan': 'Tanah + Bangunan',
    'kavling_siap_bangun': 'Kavling Siap Bangun',
    'tanah_kosong': 'Tanah Kosong',
    'fasilitas_umum': 'Fasilitas Umum',
    'lahan_pertanian': 'Lahan Pertanian',
  };

  static const List<WilayahItem> kecamatanSolo = [
    WilayahItem(id: '3372010', nama: 'Laweyan'),
    WilayahItem(id: '3372020', nama: 'Serengan'),
    WilayahItem(id: '3372030', nama: 'Pasar Kliwon'),
    WilayahItem(id: '3372040', nama: 'Jebres'),
    WilayahItem(id: '3372050', nama: 'Banjarsari'),
  ];

  static const Map<String, List<WilayahItem>> kelurahanByKecamatan = {
    '3372010': [
      WilayahItem(id: '3372010001', nama: 'Pajang'),
      WilayahItem(id: '3372010002', nama: 'Laweyan'),
      WilayahItem(id: '3372010003', nama: 'Bumi'),
      WilayahItem(id: '3372010004', nama: 'Panularan'),
      WilayahItem(id: '3372010005', nama: 'Sriwedari'),
      WilayahItem(id: '3372010006', nama: 'Purwosari'),
    ],
    '3372020': [
      WilayahItem(id: '3372020001', nama: 'Joyotakan'),
      WilayahItem(id: '3372020002', nama: 'Danukusuman'),
      WilayahItem(id: '3372020003', nama: 'Serengan'),
      WilayahItem(id: '3372020004', nama: 'Tipes'),
      WilayahItem(id: '3372020005', nama: 'Kratonan'),
    ],
    '3372030': [
      WilayahItem(id: '3372030001', nama: 'Joyosuran'),
      WilayahItem(id: '3372030002', nama: 'Semanggi'),
      WilayahItem(id: '3372030003', nama: 'Pasar Kliwon'),
      WilayahItem(id: '3372030004', nama: 'Gajahan'),
      WilayahItem(id: '3372030005', nama: 'Kauman'),
    ],
    '3372040': [
      WilayahItem(id: '3372040001', nama: 'Kepatihan Kulon'),
      WilayahItem(id: '3372040002', nama: 'Sudiroprajan'),
      WilayahItem(id: '3372040003', nama: 'Gandekan'),
      WilayahItem(id: '3372040004', nama: 'Jebres'),
      WilayahItem(id: '3372040005', nama: 'Mojosongo'),
    ],
    '3372050': [
      WilayahItem(id: '3372050001', nama: 'Kadipiro'),
      WilayahItem(id: '3372050002', nama: 'Nusukan'),
      WilayahItem(id: '3372050003', nama: 'Manahan'),
      WilayahItem(id: '3372050004', nama: 'Mangkubumen'),
      WilayahItem(id: '3372050005', nama: 'Setabelan'),
    ],
  };

  static const String teksPernyataanSpop =
      'Sesuai Pasal 9 ayat (2) UU No. 12 Tahun 1985 tentang Pajak Bumi dan Bangunan, '
      'saya menyatakan bahwa data yang saya isikan pada formulir ini adalah benar, '
      'jelas, dan lengkap. Apabila di kemudian hari ditemukan ketidakbenaran data, '
      'saya bersedia menerima sanksi sesuai ketentuan peraturan perundang-undangan.';

  /// Data NOP dari Seeder (DemoSeeder backend) untuk simulasi & testing
  static const List<Map<String, dynamic>> seederNopList = [
    {
      'nop': '33.72.010.005.005-0124.0',
      'label': '33.72.010.005.005-0124.0 (Milik Siti Rahayu)',
      'pemilik': 'Siti Rahayu',
      'nik': '3372020202920002',
      'detail': {
        'nop': '33.72.010.005.005-0124.0',
        'alamat': 'Jl. Slamet Riyadi No. 12, Laweyan',
        'op_nama_jalan': 'Jl. Slamet Riyadi No. 12',
        'op_blok_no': 'A-12',
        'op_rt': '001',
        'op_rw': '002',
        'op_kecamatan_id': '010',
        'op_kecamatan_nama': 'Laweyan',
        'op_kelurahan_id': '005',
        'op_kelurahan_nama': 'Penumping',
        'kd_blok': '005',
        'luas_tanah': 100.0,
        'luas_bangunan': 0.0,
        'jumlah_bangunan': 0,
        'kode_znt': 'AA',
        'jenis_tanah': 'tanah_kosong',
        'no_sertifikat': 'SHM-1240/PNP',
        'wajib_pajak': {
          'nik': '3372020202920002',
          'nama_subjek': 'Siti Rahayu',
          'npwp': '337202020292002',
          'status_subjek': 'pemilik',
          'pekerjaan': 'pns',
          'no_telp': '081234567802',
          'wp_nama_jalan': 'Jl. Veteran No. 15',
          'wp_blok_no': 'B-03',
          'wp_rt': '003',
          'wp_rw': '004',
          'wp_kelurahan': 'Penumping',
          'wp_kecamatan': 'Laweyan',
        },
      },
    },
    {
      'nop': '33.72.010.005.005-0131.0',
      'label': '33.72.010.005.005-0131.0 (Milik Dewi Lestari)',
      'pemilik': 'Dewi Lestari',
      'nik': '3372030303930003',
      'detail': {
        'nop': '33.72.010.005.005-0131.0',
        'alamat': 'Jl. Slamet Riyadi No. 26, Laweyan',
        'op_nama_jalan': 'Jl. Slamet Riyadi No. 26',
        'op_blok_no': 'A-26',
        'op_rt': '001',
        'op_rw': '002',
        'op_kecamatan_id': '010',
        'op_kecamatan_nama': 'Laweyan',
        'op_kelurahan_id': '005',
        'op_kelurahan_nama': 'Penumping',
        'kd_blok': '005',
        'luas_tanah': 80.0,
        'luas_bangunan': 0.0,
        'jumlah_bangunan': 0,
        'kode_znt': 'AA',
        'jenis_tanah': 'tanah_kosong',
        'no_sertifikat': 'SHM-1310/PNP',
        'wajib_pajak': {
          'nik': '3372030303930003',
          'nama_subjek': 'Dewi Lestari',
          'npwp': '-',
          'status_subjek': 'pemilik',
          'pekerjaan': 'lainnya',
          'no_telp': '081234567803',
          'wp_nama_jalan': 'Jl. Slamet Riyadi No. 26',
          'wp_blok_no': 'A-26',
          'wp_rt': '001',
          'wp_rw': '002',
          'wp_kelurahan': 'Penumping',
          'wp_kecamatan': 'Laweyan',
        },
      },
    },
    {
      'nop': '33.72.010.005.005-0132.0',
      'label': '33.72.010.005.005-0132.0 (Milik Siti Rahayu)',
      'pemilik': 'Siti Rahayu',
      'nik': '3372020202920002',
      'detail': {
        'nop': '33.72.010.005.005-0132.0',
        'alamat': 'Jl. Slamet Riyadi No. 28, Laweyan',
        'op_nama_jalan': 'Jl. Slamet Riyadi No. 28',
        'op_blok_no': 'A-28',
        'op_rt': '001',
        'op_rw': '002',
        'op_kecamatan_id': '010',
        'op_kecamatan_nama': 'Laweyan',
        'op_kelurahan_id': '005',
        'op_kelurahan_nama': 'Penumping',
        'kd_blok': '005',
        'luas_tanah': 130.0,
        'luas_bangunan': 70.0,
        'jumlah_bangunan': 1,
        'kode_znt': 'AA',
        'jenis_tanah': 'tanah_bangunan',
        'no_sertifikat': 'SHM-1320/PNP',
        'wajib_pajak': {
          'nik': '3372020202920002',
          'nama_subjek': 'Siti Rahayu',
          'npwp': '337202020292002',
          'status_subjek': 'pemilik',
          'pekerjaan': 'pns',
          'no_telp': '081234567802',
          'wp_nama_jalan': 'Jl. Veteran No. 15',
          'wp_blok_no': 'B-03',
          'wp_rt': '003',
          'wp_rw': '004',
          'wp_kelurahan': 'Penumping',
          'wp_kecamatan': 'Laweyan',
        },
      },
    },
  ];

  static List<BerkasRequirement> berkasForJenis(String jenis) {
    switch (jenis) {
      case 'objek_baru':
      case 'mutasi_sebagian':
        return const [
          BerkasRequirement(key: 'ktp', label: 'Lampiran KTP', wajib: true),
          BerkasRequirement(key: 'kk', label: 'Lampiran KK', wajib: false),
          BerkasRequirement(
            key: 'sertifikat',
            label: 'Sertifikat / Bukti Kepemilikan / Bukti Tanah Lainnya',
            wajib: true,
          ),
          BerkasRequirement(
            key: 'sppt_tetangga',
            label: 'SPPT PBB Tetangga',
            wajib: true,
          ),
          BerkasRequirement(
            key: 'surat_ket_desa',
            label: 'Surat Keterangan Desa / Kelurahan',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'surat_kuasa',
            label: 'Surat Kuasa dari Wajib Pajak (bila dikuasakan)',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'foto_lokasi',
            label: 'Foto Lokasi Objek',
            wajib: false,
          ),
          BerkasRequirement(key: 'imb_pbg', label: 'IMB / PBG', wajib: false),
        ];
      case 'mutasi_penuh':
        return const [
          BerkasRequirement(key: 'ktp', label: 'Lampiran KTP', wajib: true),
          BerkasRequirement(
            key: 'sertifikat',
            label: 'Sertifikat / Bukti Kepemilikan / Bukti Tanah Lainnya',
            wajib: true,
          ),
          BerkasRequirement(
            key: 'sppt_tetangga',
            label: 'SPPT PBB Tetangga',
            wajib: true,
          ),
          BerkasRequirement(
            key: 'surat_ket_pembayaran',
            label: 'Surat Keterangan Pembayaran PBB',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'surat_ket_desa',
            label: 'Surat Keterangan Desa / Kelurahan',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'surat_kuasa',
            label: 'Surat Kuasa dari Wajib Pajak (bila dikuasakan)',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'foto_lokasi',
            label: 'Foto Lokasi Objek',
            wajib: false,
          ),
          BerkasRequirement(key: 'imb_pbg', label: 'IMB / PBG', wajib: false),
        ];
      case 'mutasi_penggabungan':
        return const [
          BerkasRequirement(key: 'ktp', label: 'Lampiran KTP', wajib: true),
          BerkasRequirement(
            key: 'sertifikat',
            label: 'Sertifikat / Bukti Kepemilikan / Bukti Tanah Lainnya',
            wajib: true,
          ),
          BerkasRequirement(key: 'sppt_pbb', label: 'SPPT PBB', wajib: true),
          BerkasRequirement(
            key: 'surat_ket_pembayaran',
            label: 'Surat Keterangan Pembayaran PBB',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'surat_ket_desa',
            label: 'Surat Keterangan Desa / Kelurahan',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'surat_kuasa',
            label: 'Surat Kuasa dari Wajib Pajak (bila dikuasakan)',
            wajib: false,
          ),
          BerkasRequirement(
            key: 'foto_lokasi',
            label: 'Foto Lokasi Objek',
            wajib: false,
          ),
          BerkasRequirement(key: 'imb_pbg', label: 'IMB / PBG', wajib: false),
        ];
      default:
        return const [];
    }
  }
}

class UploadedBerkas {
  final String path;
  final String fileName;
  final bool isPdf;
  final int sizeBytes;

  const UploadedBerkas({
    required this.path,
    required this.fileName,
    required this.isPdf,
    required this.sizeBytes,
  });

  String get sizeLabel {
    final kb = sizeBytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
    return '${(kb / 1024).toStringAsFixed(2)} MB';
  }
}

class NopCekResult {
  final bool exists;
  final String nop;
  final String kecamatan;
  final String kelurahan;
  final String blok;
  final String? message;
  final Map<String, dynamic>? detail;

  const NopCekResult({
    required this.exists,
    required this.nop,
    required this.kecamatan,
    required this.kelurahan,
    required this.blok,
    this.message,
    this.detail,
  });

  factory NopCekResult.fromJson(String nop, Map<String, dynamic> json) {
    return NopCekResult(
      exists: json['ada'] == true || json['exists'] == true,
      nop: json['nop']?.toString() ?? nop,
      kecamatan: json['kecamatan']?.toString() ?? '',
      kelurahan: json['kelurahan']?.toString() ?? '',
      blok: json['blok']?.toString() ?? '',
      message: json['message']?.toString(),
      detail: json['detail'] is Map<String, dynamic> ? json['detail'] as Map<String, dynamic> : null,
    );
  }
}

class PengajuanBerkasItem {
  final String key;
  final String namaJenis;
  final String namaFile;
  final bool? statusVerifikasi;
  final String? catatan;
  final int? noBidang;

  const PengajuanBerkasItem({
    required this.key,
    required this.namaJenis,
    required this.namaFile,
    this.statusVerifikasi,
    this.catatan,
    this.noBidang,
  });
}

class PengajuanRiwayatItem {
  final String status;
  final String? catatan;
  final String oleh;
  final String? waktu;

  const PengajuanRiwayatItem({
    required this.status,
    this.catatan,
    required this.oleh,
    this.waktu,
  });
}

class PengajuanDetailModel {
  final int id;
  final String nomor;
  final String jenis;
  final String jenisLabel;
  final String status;
  final String? tahap;
  final String? tahapLabel;
  final String? nop;
  final String? catatanPenolakan;
  final String? catatanAdmin;
  final Map<String, dynamic> formData;
  final Map<String, String> berkasUrls;
  final List<PengajuanBerkasItem> berkasItems;
  final List<PengajuanRiwayatItem> riwayatStatus;

  const PengajuanDetailModel({
    required this.id,
    required this.nomor,
    required this.jenis,
    this.jenisLabel = '',
    required this.status,
    this.tahap,
    this.tahapLabel,
    this.nop,
    this.catatanPenolakan,
    this.catatanAdmin,
    required this.formData,
    required this.berkasUrls,
    this.berkasItems = const [],
    this.riwayatStatus = const [],
  });

  factory PengajuanDetailModel.fromJson(Map<String, dynamic> json) {
    final rawBerkas = json['berkas'];
    final parsedBerkas = <String, String>{};
    final parsedItems = <PengajuanBerkasItem>[];

    if (rawBerkas is List) {
      for (final item in rawBerkas) {
        if (item is Map) {
          final key = item['key']?.toString() ?? '';
          final namaJenis = item['nama_jenis']?.toString() ?? key.toUpperCase();
          final fileName = item['nama_file']?.toString() ?? namaJenis;
          if (key.isNotEmpty) {
            parsedBerkas[key] = fileName;
          }
          parsedItems.add(
            PengajuanBerkasItem(
              key: key,
              namaJenis: namaJenis,
              namaFile: fileName,
              statusVerifikasi: item['status_verifikasi'] as bool?,
              catatan: item['catatan']?.toString(),
              noBidang: (item['no_bidang'] as num?)?.toInt(),
            ),
          );
        }
      }
    } else if (rawBerkas is Map) {
      rawBerkas.forEach((k, v) {
        if (v != null) {
          parsedBerkas[k.toString()] = v.toString();
          parsedItems.add(
            PengajuanBerkasItem(
              key: k.toString(),
              namaJenis: k.toString().toUpperCase(),
              namaFile: v.toString(),
            ),
          );
        }
      });
    }

    final rawRiwayat = json['riwayat_status'];
    final parsedRiwayat = <PengajuanRiwayatItem>[];
    if (rawRiwayat is List) {
      for (final r in rawRiwayat) {
        if (r is Map) {
          parsedRiwayat.add(
            PengajuanRiwayatItem(
              status: r['status']?.toString() ?? '-',
              catatan: r['catatan']?.toString(),
              oleh: r['oleh']?.toString() ?? 'Sistem',
              waktu: r['waktu']?.toString(),
            ),
          );
        }
      }
    }

    return PengajuanDetailModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nomor: json['nomor_pendaftaran']?.toString() ?? json['nomor']?.toString() ?? '-',
      jenis: json['jenis']?.toString() ?? 'objek_baru',
      jenisLabel: json['jenis_label']?.toString() ?? '',
      status: json['status']?.toString() ?? 'menunggu',
      tahap: json['tahap']?.toString(),
      tahapLabel: json['tahap_label']?.toString(),
      nop: json['nop']?.toString(),
      catatanPenolakan: json['catatan_penolakan']?.toString(),
      catatanAdmin: json['catatan_admin']?.toString(),
      formData: (json['data_form'] as Map<String, dynamic>?) ??
          (json['form'] as Map<String, dynamic>?) ??
          {},
      berkasUrls: parsedBerkas,
      berkasItems: parsedItems,
      riwayatStatus: parsedRiwayat,
    );
  }
}
