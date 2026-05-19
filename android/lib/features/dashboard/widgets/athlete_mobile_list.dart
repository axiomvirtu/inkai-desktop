import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../profile/screens/member_card_screen.dart';
import '../models/athlete_model.dart';

class AthleteMobileList extends StatefulWidget {
  final List<AthleteModel> athletes;
  final Function(AthleteModel) onSelect;
  final VoidCallback onAdd;
  final Function(AthleteModel) onEdit;
  final Function(AthleteModel) onDelete;

  const AthleteMobileList({
    super.key,
    required this.athletes,
    required this.onSelect,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<AthleteMobileList> createState() => _AthleteMobileListState();
}

class _AthleteMobileListState extends State<AthleteMobileList> {
  String _searchQuery = '';
  String _selectedDojo = 'Semua Dojo';
  String _selectedBelt = 'Semua Sabuk';
  String _selectedStatus = 'Semua Status';

  @override
  Widget build(BuildContext context) {
    // Filter atlet berdasarkan input pencarian dan drop down
    final filtered = widget.athletes.where((athlete) {
      final matchesSearch = athlete.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          athlete.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          athlete.pelatih.toLowerCase().contains(_searchQuery.toLowerCase());
      
      final matchesDojo = _selectedDojo == 'Semua Dojo' || 
          (_selectedDojo == 'Pusat' && athlete.dojo == 'd1') ||
          (_selectedDojo == 'Prestasi' && athlete.dojo == 'd2') ||
          athlete.dojo.toLowerCase().contains(_selectedDojo.toLowerCase());

      final matchesBelt = _selectedBelt == 'Semua Sabuk' || athlete.sabuk.toLowerCase().contains(_selectedBelt.toLowerCase());
      final matchesStatus = _selectedStatus == 'Semua Status' || athlete.status.toLowerCase() == _selectedStatus.toLowerCase();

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
                            hintText: 'Cari nama, NIA, pelatih...',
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
              _buildFilterChip('Status', _selectedStatus, ['Semua Status', 'Aktif', 'Non-Aktif', 'Cuti'], (val) {
                setState(() => _selectedStatus = val);
              }),
            ],
          ),
        ),

        // List Atlet Cards
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final athlete = filtered[i];
                    return _buildAthleteCard(athlete);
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

  Widget _buildAthleteCard(AthleteModel athlete) {
    final statusColor = athlete.status.toLowerCase() == 'aktif'
        ? const Color(0xFF10B981)
        : (athlete.status.toLowerCase() == 'cuti' ? const Color(0xFFF59E0B) : const Color(0xFFEF4444));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF3F4F6)),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: () => _showDetailBottomSheet(athlete),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: athlete.avatarUrl.isNotEmpty ? NetworkImage(athlete.avatarUrl) : null,
                child: athlete.avatarUrl.isEmpty
                    ? Text(
                        athlete.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 18),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              // Name & NIA Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            athlete.name,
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
                            color: athlete.sabukColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          athlete.sabuk,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: athlete.sabukColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'NIA: ${athlete.id}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(LucideIcons.home, size: 10, color: AppColors.textLight),
                        const SizedBox(width: 4),
                        Text(
                          athlete.dojo == 'd1' ? 'Dojo Pusat INKAI' : (athlete.dojo == 'd2' ? 'Dojo Prestasi' : athlete.dojo),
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
                            athlete.status,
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
                onPressed: () => _showQuickActionsSheet(athlete),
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
          Icon(LucideIcons.users, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text(
            'Tidak ada data atlet ditemukan',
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

  void _showQuickActionsSheet(AthleteModel athlete) {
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
                athlete.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
              Text(
                'NIA: ${athlete.id}',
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
                        name: athlete.name,
                        nomorAnggota: athlete.id,
                        dojo: athlete.dojo == 'd1' ? 'DOJO PUSAT INKAI' : (athlete.dojo == 'd2' ? 'DOJO PRESTASI' : athlete.dojo),
                        status: 'ATLET',
                        tingkatan: athlete.sabuk,
                        photoUrl: athlete.avatarUrl,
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
                  _showDetailBottomSheet(athlete);
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.edit2, color: Colors.blue),
                title: const Text('Edit Data Atlet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onEdit(athlete);
                },
              ),
              const Divider(color: Color(0xFFF3F4F6)),
              ListTile(
                leading: const Icon(LucideIcons.trash2, color: Colors.red),
                title: const Text('Hapus Atlet', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onDelete(athlete);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDetailBottomSheet(AthleteModel athlete) {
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
                              backgroundImage: athlete.avatarUrl.isNotEmpty ? NetworkImage(athlete.avatarUrl) : null,
                              child: athlete.avatarUrl.isEmpty
                                  ? Text(
                                      athlete.name.substring(0, 1).toUpperCase(),
                                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 24),
                                    )
                                  : null,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              athlete.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'NIA: ${athlete.id}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _quickBadge('Sabuk ${athlete.sabuk}', athlete.sabukColor),
                                const SizedBox(width: 8),
                                _quickBadge(athlete.status, athlete.status.toLowerCase() == 'aktif' ? const Color(0xFF10B981) : Colors.amber),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Section: Data Pribadi
                      _buildDetailSectionTitle('Data Pribadi'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.calendar, 'Tempat, Tgl Lahir', athlete.profile.tempatTanggalLahir.isNotEmpty ? athlete.profile.tempatTanggalLahir : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.user, 'Jenis Kelamin', athlete.profile.jenisKelamin.isNotEmpty ? athlete.profile.jenisKelamin : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.droplet, 'Golongan Darah', athlete.profile.golonganDarah.isNotEmpty ? athlete.profile.golonganDarah : '-'),
                        _buildDetailItem(LucideIcons.graduationCap, 'Sekolah/Instansi', athlete.profile.sekolah.isNotEmpty ? athlete.profile.sekolah : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.phone, 'No. Handphone', athlete.profile.noHp.isNotEmpty ? athlete.profile.noHp : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mail, 'Email', athlete.profile.email.isNotEmpty ? athlete.profile.email : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mapPin, 'Alamat Lengkap', athlete.profile.alamat.isNotEmpty ? athlete.profile.alamat : 'Tidak diisi'),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Orang Tua
                      _buildDetailSectionTitle('Orang Tua / Wali'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.users, 'Nama Ayah', athlete.profile.ayah.isNotEmpty ? athlete.profile.ayah : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.users, 'Nama Ibu', athlete.profile.ibu.isNotEmpty ? athlete.profile.ibu : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mail, 'Email Orang Tua', athlete.profile.emailOrtu.isNotEmpty ? athlete.profile.emailOrtu : 'Tidak diisi'),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Kesehatan & Kontak Darurat
                      _buildDetailSectionTitle('Kesehatan & Kontak Darurat'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.heartPulse, 'Alergi', athlete.profile.alergi.isNotEmpty ? athlete.profile.alergi : 'Tidak ada'),
                        _buildDetailItem(LucideIcons.activity, 'Riwayat Cedera', athlete.profile.riwayatCedera.isNotEmpty ? athlete.profile.riwayatCedera : 'Tidak ada'),
                        _buildDetailItem(LucideIcons.phoneCall, 'Kontak Darurat', '${athlete.profile.kontakDaruratNama} (${athlete.profile.kontakDaruratHubungan}) - ${athlete.profile.kontakDaruratHp}'),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Dojo & Pelatih
                      _buildDetailSectionTitle('Keanggotaan Dojo'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.home, 'Nama Dojo', athlete.dojo == 'd1' ? 'Dojo Pusat INKAI' : (athlete.dojo == 'd2' ? 'Dojo Prestasi' : athlete.dojo)),
                        _buildDetailItem(LucideIcons.userCheck, 'Pelatih Utama', athlete.pelatih),
                        _buildDetailItem(LucideIcons.calendarRange, 'Tanggal Masuk', athlete.tglMasuk),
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
