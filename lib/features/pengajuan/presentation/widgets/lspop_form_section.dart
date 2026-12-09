import 'package:flutter/material.dart';

class LspopReferensi {
  static const Map<String, String> jenisTransaksi = {
    '1': 'Perekaman Data Baru',
    '2': 'Pemutakhiran',
    '3': 'Penghapusan Data Baru',
    '4': 'Penilaian Massal',
  };

  static const Map<String, String> jenisPenggunaan = {
    '01': 'Perumahan',
    '02': 'Perkantoran Swasta',
    '03': 'Pabrik',
    '04': 'Toko/Apotik/Pasar/Ruko',
    '05': 'Rumah Sakit/Klinik',
    '06': 'Olah Raga/Rekreasi',
    '07': 'Hotel/Wisma',
    '08': 'Bengkel/Gudang/Pertanian',
    '09': 'Gedung Pemerintah',
    '10': 'Lain-lain',
    '11': 'Bangunan tidak kena pajak',
    '12': 'Bangunan parkir',
    '13': 'Apartemen',
    '14': 'Pompa bensin',
    '15': 'Tangki minyak',
    '16': 'Gedung sekolah',
  };

  static const List<String> kondisiList = ['Sangat Baik', 'Baik', 'Sedang', 'Jelek'];
  static const List<String> konstruksiList = ['Baja', 'Beton', 'Batu Bata', 'Kayu'];
  static const List<String> atapList = [
    'Decrabon/Beton/GTG Glazur',
    'GTG Beton/Alumunium',
    'GTG Biasa/Sirap',
    'Asbes',
    'Seng',
  ];
  static const List<String> dindingList = [
    'Kaca/Alumunium',
    'Beton',
    'Batu Bata/Conblok',
    'Kayu',
    'Seng',
    'Tidak ada',
  ];
  static const List<String> lantaiList = ['Marmer', 'Keramik', 'Teraso', 'Ubin PC/Papan', 'Semen'];
  static const List<String> langitList = ['Akustik/Jati', 'Triplek/Asbes bambu', 'Tidak ada'];
  static const List<String> bahanPagarList = ['Baja/Besi', 'Bata/Batako'];
}

Map<String, dynamic> defaultLspopItem(int bangunanKe) => {
      'bangunan_ke': bangunanKe,
      'jns_transaksi_bng': '1',
      'kd_jpb': '01',
      'luas_bng': '',
      'jml_lantai_bng': '1',
      'thn_dibangun_bng': '',
      'thn_renovasi_bng': '',
      'daya_listrik': null,
      'kondisi_bng': 'Baik',
      'jns_konstruksi_bng': 'Beton',
      'jns_atap_bng': 'GTG Beton/Alumunium',
      'kd_dinding': 'Batu Bata/Conblok',
      'kd_lantai': 'Keramik',
      'kd_langit_langit': 'Triplek/Asbes bambu',
      'ac_split': '0',
      'ac_window': '0',
      'ac_central': false,
      'luas_kolam_renang': '0',
      'kolam_plester': 'Diplester',
      'perkerasan_ringan': '0',
      'perkerasan_sedang': '0',
      'perkerasan_berat': '0',
      'perkerasan_penutup': '0',
      'tenis_lampu_beton': '0',
      'tenis_tanpa_beton': '0',
      'tenis_lampu_aspal': '0',
      'tenis_tanpa_aspal': '0',
      'tenis_lampu_rumput': '0',
      'tenis_tanpa_rumput': '0',
      'lift_penumpang': '0',
      'lift_kapsul': '0',
      'lift_barang': '0',
      'tangga_kecil': '0',
      'tangga_besar': '0',
      'panjang_pagar': '0',
      'bahan_pagar': 'Bata/Batako',
      'hydrant': false,
      'sprinkle': false,
      'fire_alarm': false,
      'pabx': '0',
      'sumur_artesis': '0',
    };

class LspopFormSection extends StatelessWidget {
  final List<Map<String, dynamic>> items;
  final void Function(int index, String key, dynamic value) onChanged;

  const LspopFormSection({
    super.key,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'Formulir LSPOP (${items.length} Bangunan)',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 8),
        ...items.asMap().entries.map((entry) {
          final i = entry.key;
          final data = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: ExpansionTile(
              initiallyExpanded: i == 0,
              title: Text(
                'LSPOP Bangunan ke-${i + 1}',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              childrenPadding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              children: [
                _dropdownMap(
                  label: 'Jenis Transaksi',
                  value: data['jns_transaksi_bng']?.toString() ?? '1',
                  options: LspopReferensi.jenisTransaksi,
                  onChanged: (v) => onChanged(i, 'jns_transaksi_bng', v),
                ),
                const SizedBox(height: 10),
                _dropdownMap(
                  label: 'Jenis Penggunaan Bangunan',
                  value: data['kd_jpb']?.toString() ?? '01',
                  options: LspopReferensi.jenisPenggunaan,
                  onChanged: (v) => onChanged(i, 'kd_jpb', v),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _numField(
                        label: 'Luas Bangunan (m²) *',
                        initialValue: data['luas_bng']?.toString() ?? '',
                        onChanged: (v) => onChanged(i, 'luas_bng', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _numField(
                        label: 'Jumlah Lantai *',
                        initialValue: data['jml_lantai_bng']?.toString() ?? '1',
                        onChanged: (v) => onChanged(i, 'jml_lantai_bng', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _numField(
                        label: 'Tahun Dibangun',
                        initialValue: data['thn_dibangun_bng']?.toString() ?? '',
                        onChanged: (v) => onChanged(i, 'thn_dibangun_bng', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _numField(
                        label: 'Tahun Direnovasi',
                        initialValue: data['thn_renovasi_bng']?.toString() ?? '',
                        onChanged: (v) => onChanged(i, 'thn_renovasi_bng', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _numField(
                  label: 'Daya Listrik Terpasang (watt)',
                  initialValue: data['daya_listrik']?.toString() ?? '',
                  onChanged: (v) =>
                      onChanged(i, 'daya_listrik', int.tryParse(v.trim())),
                ),
                const SizedBox(height: 10),
                _dropdownList(
                  label: 'Kondisi Pada Umumnya',
                  value: data['kondisi_bng']?.toString() ?? 'Baik',
                  options: LspopReferensi.kondisiList,
                  onChanged: (v) => onChanged(i, 'kondisi_bng', v),
                ),
                const SizedBox(height: 10),
                _dropdownList(
                  label: 'Konstruksi',
                  value: data['jns_konstruksi_bng']?.toString() ?? 'Beton',
                  options: LspopReferensi.konstruksiList,
                  onChanged: (v) => onChanged(i, 'jns_konstruksi_bng', v),
                ),
                const SizedBox(height: 10),
                _dropdownList(
                  label: 'Atap',
                  value: data['jns_atap_bng']?.toString() ?? 'GTG Beton/Alumunium',
                  options: LspopReferensi.atapList,
                  onChanged: (v) => onChanged(i, 'jns_atap_bng', v),
                ),
                const SizedBox(height: 10),
                _dropdownList(
                  label: 'Dinding',
                  value: data['kd_dinding']?.toString() ?? 'Batu Bata/Conblok',
                  options: LspopReferensi.dindingList,
                  onChanged: (v) => onChanged(i, 'kd_dinding', v),
                ),
                const SizedBox(height: 10),
                _dropdownList(
                  label: 'Lantai',
                  value: data['kd_lantai']?.toString() ?? 'Keramik',
                  options: LspopReferensi.lantaiList,
                  onChanged: (v) => onChanged(i, 'kd_lantai', v),
                ),
                const SizedBox(height: 10),
                _dropdownList(
                  label: 'Langit-langit',
                  value: data['kd_langit_langit']?.toString() ?? 'Triplek/Asbes bambu',
                  options: LspopReferensi.langitList,
                  onChanged: (v) => onChanged(i, 'kd_langit_langit', v),
                ),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Fasilitas Bangunan',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _numField(
                        label: 'AC Split',
                        initialValue: data['ac_split']?.toString() ?? '0',
                        onChanged: (v) => onChanged(i, 'ac_split', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _numField(
                        label: 'AC Window',
                        initialValue: data['ac_window']?.toString() ?? '0',
                        onChanged: (v) => onChanged(i, 'ac_window', v),
                      ),
                    ),
                  ],
                ),
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('AC Central', style: TextStyle(fontSize: 13)),
                  value: data['ac_central'] == true,
                  onChanged: (v) => onChanged(i, 'ac_central', v),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _numField(
                        label: 'Kolam Renang (m²)',
                        initialValue: data['luas_kolam_renang']?.toString() ?? '0',
                        onChanged: (v) => onChanged(i, 'luas_kolam_renang', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dropdownList(
                        label: 'Finishing Kolam',
                        value: data['kolam_plester']?.toString() ?? 'Tidak Ada',
                        options: const ['Tidak Ada', 'Diplester', 'Dengan pelapis'],
                        onChanged: (v) => onChanged(i, 'kolam_plester', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _numField(
                        label: 'Panjang Pagar (m)',
                        initialValue: data['panjang_pagar']?.toString() ?? '0',
                        onChanged: (v) => onChanged(i, 'panjang_pagar', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _dropdownList(
                        label: 'Bahan Pagar',
                        value: data['bahan_pagar']?.toString() ?? 'Tidak Ada',
                        options: ['Tidak Ada', ...LspopReferensi.bahanPagarList],
                        onChanged: (v) => onChanged(i, 'bahan_pagar', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _numField(
                        label: 'Saluran PABX',
                        initialValue: data['pabx']?.toString() ?? '0',
                        onChanged: (v) => onChanged(i, 'pabx', v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _numField(
                        label: 'Sumur Artesis (m)',
                        initialValue: data['sumur_artesis']?.toString() ?? '0',
                        onChanged: (v) => onChanged(i, 'sumur_artesis', v),
                      ),
                    ),
                  ],
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pemadam: Hydrant', style: TextStyle(fontSize: 13)),
                  value: data['hydrant'] == true,
                  onChanged: (v) => onChanged(i, 'hydrant', v ?? false),
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pemadam: Sprinkle', style: TextStyle(fontSize: 13)),
                  value: data['sprinkle'] == true,
                  onChanged: (v) => onChanged(i, 'sprinkle', v ?? false),
                ),
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pemadam: Fire Alarm', style: TextStyle(fontSize: 13)),
                  value: data['fire_alarm'] == true,
                  onChanged: (v) => onChanged(i, 'fire_alarm', v ?? false),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _numField({
    required String label,
    required String initialValue,
    required void Function(String) onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, isDense: true),
      onChanged: onChanged,
    );
  }

  Widget _dropdownMap({
    required String label,
    required String value,
    required Map<String, String> options,
    required void Function(String) onChanged,
  }) {
    final safeVal = options.containsKey(value) ? value : options.keys.first;
    return DropdownButtonFormField<String>(
      initialValue: safeVal,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: options.entries
          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  Widget _dropdownList({
    required String label,
    required String value,
    required List<String> options,
    required void Function(String) onChanged,
  }) {
    final safeVal = options.contains(value) ? value : options.first;
    return DropdownButtonFormField<String>(
      initialValue: safeVal,
      decoration: InputDecoration(labelText: label, isDense: true),
      items: options
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
