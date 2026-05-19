import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/screens/member_card_screen.dart';
import '../models/pelatih_model.dart';


class PelatihMobileList extends StatefulWidget {
  final List<PelatihModel> pelatihList;
  final Function(PelatihModel) onSelect;
  final VoidCallback onAdd;
  final Function(PelatihModel) onEdit;
  final Function(PelatihModel) onDelete;

  const PelatihMobileList({
    super.key,
    required this.pelatihList,
    required this.onSelect,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<PelatihMobileList> createState() => _PelatihMobileListState();
}

class _PelatihMobileListState extends State<PelatihMobileList> {
  String _searchQuery = '';
  String _selectedDojo = 'Semua Dojo';
  String _selectedBelt = 'Semua Sabuk';
  String _selectedStatus = 'Semua Status';

  @override
  Widget build(BuildContext context) {
    final filtered = widget.pelatihList.where((pelatih) {
      final matchesSearch = pelatih.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          pelatih.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          pelatih.spesialisasi.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesDojo = _selectedDojo == 'Semua Dojo' || 
          (_selectedDojo == 'Pusat' && pelatih.dojo == 'd1') ||
          (_selectedDojo == 'Prestasi' && pelatih.dojo == 'd2') ||
          pelatih.dojo.toLowerCase().contains(_selectedDojo.toLowerCase());

      final matchesBelt = _selectedBelt == 'Semua Sabuk' || pelatih.sabuk.toLowerCase().contains(_selectedBelt.toLowerCase());
      final matchesStatus = _selectedStatus == 'Semua Status' || pelatih.status.toLowerCase() == _selectedStatus.toLowerCase();

      return matchesSearch && matchesDojo && matchesBelt && matchesStatus;
    }).toList();

    return Column(
      children: [
        // Search & Quick Filter Bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const Icon(LucideIcons.search, size: 16, color: AppColors.textLight),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          onChanged: (val) => setState(() => _searchQuery = val),
                          decoration: const InputDecoration(
                            hintText: 'Cari nama, NIP, spesialisasi...',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: EdgeInsets.zero,
                            isDense: true,
                            hintStyle: TextStyle(fontSize: 12, color: AppColors.textLight),
                          ),
                        ),
                      ),
                      if (_searchQuery.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            setState(() => _searchQuery = '');
                          },
                          child: const Icon(Icons.close, size: 16, color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Tambah button
              GestureDetector(
                onTap: widget.onAdd,
                child: Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(LucideIcons.plus, size: 20, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // Filter Chips Horizontal Scroll
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              _buildFilterChip('Dojo', _selectedDojo, ['Semua Dojo', 'Pusat', 'Prestasi'], (val) {
                setState(() => _selectedDojo = val);
              }),
              const SizedBox(width: 8),
              _buildFilterChip('Sabuk', _selectedBelt, ['Semua Sabuk', 'Putih', 'Kuning', 'Hijau', 'Biru', 'Coklat', 'Hitam'], (val) {
                setState(() => _selectedBelt = val);
              }),
              const SizedBox(width: 8),
              _buildFilterChip('Status', _selectedStatus, ['Semua Status', 'Aktif', 'Nonaktif'], (val) {
                setState(() => _selectedStatus = val);
              }),
            ],
          ),
        ),

        // List Pelatih Cards
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final pelatih = filtered[i];
                    return _buildPelatihCard(pelatih);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String currentVal, List<String> options, Function(String) onSelect) {
    final isActive = currentVal != 'Semua $label';
    return PopupMenuButton<String>(
      onSelected: onSelect,
      itemBuilder: (context) => options.map((opt) => PopupMenuItem(
        value: opt,
        child: Text(opt, style: const TextStyle(fontSize: 12)),
      )).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
          border: Border.all(color: isActive ? AppColors.primary : const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              currentVal,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevronDown,
              size: 12,
              color: isActive ? AppColors.primary : AppColors.textLight,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPelatihCard(PelatihModel pelatih) {
    final statusColor = pelatih.status.toLowerCase() == 'aktif'
        ? const Color(0xFF10B981)
        : const Color(0xFFEF4444);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF3F4F6)),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: () => _showDetailBottomSheet(pelatih),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: pelatih.avatarUrl.isNotEmpty ? NetworkImage(pelatih.avatarUrl) : null,
                child: pelatih.avatarUrl.isEmpty
                    ? Text(
                        pelatih.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // Name & NIP Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            pelatih.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        // Belt dot
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: pelatih.sabukColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          pelatih.sabukLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: pelatih.sabukColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIP: ${pelatih.id}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(LucideIcons.home, size: 10, color: AppColors.textLight),
                        const SizedBox(width: 4),
                        Text(
                          pelatih.dojo == 'd1' ? 'Dojo Pusat INKAI' : (pelatih.dojo == 'd2' ? 'Dojo Prestasi' : pelatih.dojo),
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const Spacer(),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            pelatih.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // Option button
              IconButton(
                icon: const Icon(LucideIcons.moreVertical, size: 18, color: AppColors.textLight),
                onPressed: () => _showQuickActionsSheet(pelatih),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.userCheck, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text(
            'Tidak ada data pelatih ditemukan',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Coba ubah filter atau kata kunci pencarian Anda.',
            style: TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  void _showQuickActionsSheet(PelatihModel pelatih) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pelatih.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
              Text(
                'NIP: ${pelatih.id}',
                style: const TextStyle(fontSize: 12, color: AppColors.textLight),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(LucideIcons.contact, color: Color(0xFFD4AF37)),
                title: const Text('Lihat E-KTA Resmi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => MemberCardPage(
                        name: pelatih.name,
                        nomorAnggota: pelatih.id,
                        dojo: pelatih.dojo == 'd1' ? 'DOJO PUSAT INKAI' : (pelatih.dojo == 'd2' ? 'DOJO PRESTASI' : pelatih.dojo),
                        status: 'PELATIH',
                        tingkatan: pelatih.sabukLabel,
                        photoUrl: pelatih.avatarUrl,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.info, color: AppColors.primary),
                title: const Text('Detail Profil Lengkap', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  _showDetailBottomSheet(pelatih);
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.edit2, color: Colors.blue),
                title: const Text('Edit Data Pelatih', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onEdit(pelatih);
                },
              ),
              const Divider(color: Color(0xFFF3F4F6)),
              ListTile(
                leading: const Icon(LucideIcons.trash2, color: Colors.red),
                title: const Text('Hapus Pelatih', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onDelete(pelatih);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDetailBottomSheet(PelatihModel pelatih) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF9FAFB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Stack(
                children: [
                  ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                    children: [
                      // Handle
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Profile Header Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                              backgroundImage: pelatih.avatarUrl.isNotEmpty ? NetworkImage(pelatih.avatarUrl) : null,
                              child: pelatih.avatarUrl.isEmpty
                                  ? Text(
                                      pelatih.name.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 24),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              pelatih.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'NIP: ${pelatih.id}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _quickBadge('Sabuk ${pelatih.sabukLabel}', pelatih.sabukColor),
                                const SizedBox(width: 8),
                                _quickBadge(pelatih.status, pelatih.status.toLowerCase() == 'aktif' ? const Color(0xFF10B981) : Colors.red),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Section: Data Pribadi
                      _buildDetailSectionTitle('Data Pribadi'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.calendar, 'Tempat, Tgl Lahir', pelatih.profile.tempatTanggalLahir.isNotEmpty ? pelatih.profile.tempatTanggalLahir : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.user, 'Jenis Kelamin', pelatih.profile.jenisKelamin.isNotEmpty ? pelatih.profile.jenisKelamin : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.phone, 'No. Handphone', pelatih.profile.noHp.isNotEmpty ? pelatih.profile.noHp : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mail, 'Email', pelatih.profile.email.isNotEmpty ? pelatih.profile.email : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mapPin, 'Alamat Lengkap', pelatih.profile.alamat.isNotEmpty ? pelatih.profile.alamat : 'Tidak diisi'),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Keahlian & Pengalaman
                      _buildDetailSectionTitle('Keahlian & Pengalaman'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.award, 'Sertifikasi Pelatih', pelatih.profile.sertifikasi.isNotEmpty ? pelatih.profile.sertifikasi : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.activity, 'Spesialisasi Kategori', pelatih.spesialisasi.isNotEmpty ? pelatih.spesialisasi : '-'),
                        _buildDetailItem(LucideIcons.history, 'Pengalaman Melatih', pelatih.profile.pengalaman.isNotEmpty ? pelatih.profile.pengalaman : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.calendarRange, 'Tanggal Bergabung', pelatih.tglBergabung),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Dojo & Kontak Darurat
                      _buildDetailSectionTitle('Keanggotaan Dojo'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.home, 'Nama Dojo', pelatih.dojo == 'd1' ? 'Dojo Pusat INKAI' : (pelatih.dojo == 'd2' ? 'Dojo Prestasi' : pelatih.dojo)),
                        _buildDetailItem(LucideIcons.phoneCall, 'Kontak Darurat', '${pelatih.profile.kontakDaruratNama} - ${pelatih.profile.kontakDaruratHp}'),
                      ]),
                      const SizedBox(height: 40),
                    ],
                  ),
                  // Close Button
                  Positioned(
                    top: 14,
                    right: 14,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textPrimary),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _quickBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, color: AppColors.textLight),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
