import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/pengurus_model.dart';

class PengurusDetailPanel extends StatefulWidget {
  final PengurusModel pengurus;
  final VoidCallback onClose;

  const PengurusDetailPanel({super.key, required this.pengurus, required this.onClose});

  @override
  State<PengurusDetailPanel> createState() => _PengurusDetailPanelState();
}

class _PengurusDetailPanelState extends State<PengurusDetailPanel> {
  static const _tabs = ['Profil', 'Riwayat Jabatan', 'Keuangan', 'Dokumen'];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final p = widget.pengurus;
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 148, child: SingleChildScrollView(physics: const ClampingScrollPhysics(), child: _profileCard(p))),
          const SizedBox(width: 12),
          Expanded(child: _rightPanel(p)),
        ],
      ),
    );
  }

  Widget _profileCard(PengurusModel p) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(color: const Color(0xFFF9FAFB), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFE5E7EB))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), image: DecorationImage(image: NetworkImage(p.avatarUrl), fit: BoxFit.cover))),
        const SizedBox(height: 8),
        Text(p.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(p.id, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(color: p.isAktif ? const Color(0xFFE8F8F0) : const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(10)),
          child: Text(p.status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: p.isAktif ? const Color(0xFF27AE60) : AppColors.error)),
        ),
        const SizedBox(height: 6),
        Text(p.jabatan, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(p.dojo, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
        const SizedBox(height: 4),
        const Text('Lihat Kartu Pengurus', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: AppColors.textSecondary, decoration: TextDecoration.underline)),
      ]),
    );
  }

  Widget _rightPanel(PengurusModel p) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: 28,
        child: Row(children: [
          Expanded(child: ListView(scrollDirection: Axis.horizontal, children: List.generate(_tabs.length, (i) => _tabItem(_tabs[i], i)))),
          IconButton(onPressed: widget.onClose, padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 28, minHeight: 28), icon: const Icon(LucideIcons.x, size: 18, color: AppColors.textSecondary)),
        ]),
      ),
      const Divider(height: 12, color: Color(0xFFE5E7EB)),
      Expanded(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(right: 4),
          child: _tab == 0 ? _profil(p) : Center(child: Padding(padding: const EdgeInsets.symmetric(vertical: 24), child: Text('${_tabs[_tab]} — konten segera hadir', style: const TextStyle(color: AppColors.textLight, fontSize: 12)))),
        ),
      ),
    ]);
  }

  Widget _tabItem(String label, int i) {
    final a = _tab == i;
    return InkWell(
      onTap: () => setState(() => _tab = i),
      child: Container(
        margin: const EdgeInsets.only(right: 14),
        padding: const EdgeInsets.only(bottom: 6),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: a ? AppColors.primary : Colors.transparent, width: 2))),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: a ? FontWeight.w600 : FontWeight.w500, color: a ? AppColors.primary : AppColors.textSecondary)),
      ),
    );
  }

  Widget _profil(PengurusModel p) {
    final d = p.profile;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 5, child: _section('Data Pribadi', {
        'Nama Lengkap': p.name,
        'Tempat, Tgl Lahir': d.tempatTanggalLahir,
        'Jenis Kelamin': d.jenisKelamin,
        'Alamat': d.alamat,
        'Email': d.email,
        'No. HP': d.noHp,
        'Jabatan': p.jabatan,
        'Tgl. Masuk': p.tglMasuk,
      })),
      const SizedBox(width: 16),
      Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _section('Informasi Jabatan', {'Periode': d.periodeJabatan, 'Tanggung Jawab': d.tanggungJawab, 'Dojo': p.dojo}),
        const SizedBox(height: 12),
        _section('Kontak Darurat', {'Nama': d.kontakDaruratNama, 'No. HP': d.kontakDaruratHp}),
      ])),
    ]);
  }

  Widget _section(String title, Map<String, String> fields) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      const SizedBox(height: 8),
      ...fields.entries.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(e.key, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
              const SizedBox(height: 2),
              Text(e.value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, height: 1.3)),
            ]),
          )),
    ]);
  }
}
