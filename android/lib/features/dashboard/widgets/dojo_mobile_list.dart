import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dojo_model.dart';

class DojoMobileList extends StatefulWidget {
  final List<DojoModel> dojos;
  final Function(DojoModel) onSelect;
  final VoidCallback onAdd;
  final Function(DojoModel) onEdit;
  final Function(DojoModel) onDelete;

  const DojoMobileList({
    super.key,
    required this.dojos,
    required this.onSelect,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<DojoMobileList> createState() => _DojoMobileListState();
}

class _DojoMobileListState extends State<DojoMobileList> {
  String _searchQuery = '';
  String _selectedStatus = 'Semua Status';
  String _selectedCity = 'Semua Kota';

  @override
  Widget build(BuildContext context) {
    // Filter dojo berdasarkan input pencarian dan drop down
    final filtered = widget.dojos.where((dojo) {
      final matchesSearch = dojo.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          dojo.kota.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          dojo.pengurus.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _selectedStatus == 'Semua Status' || dojo.status.toLowerCase() == _selectedStatus.toLowerCase();
      final matchesCity = _selectedCity == 'Semua Kota' || dojo.kota.toLowerCase() == _selectedCity.toLowerCase();

      return matchesSearch && matchesStatus && matchesCity;
    }).toList();

    return Column(
      children: [
        // Search & Add Button Bar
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
                            hintText: 'Cari dojo, kota, pengurus...',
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
              _buildFilterChip('Status', _selectedStatus, ['Semua Status', 'Aktif', 'Non-Aktif'], (val) {
                setState(() => _selectedStatus = val);
              }),
              const SizedBox(width: 8),
              _buildFilterChip('Kota', _selectedCity, ['Semua Kota', 'Pasuruan', 'Pandaan', 'Bangil'], (val) {
                setState(() => _selectedCity = val);
              }),
            ],
          ),
        ),

        // List Dojo Cards
        Expanded(
          child: filtered.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final dojo = filtered[i];
                    return _buildDojoCard(dojo);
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

  Widget _buildDojoCard(DojoModel dojo) {
    final statusColor = dojo.status.toLowerCase() == 'aktif' ? const Color(0xFF10B981) : const Color(0xFFEF4444);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFF3F4F6)),
      ),
      color: Colors.white,
      child: InkWell(
        onTap: () => _showDetailBottomSheet(dojo),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Dojo Building Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.building2, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              // Dojo Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            dojo.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        // Status badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            dojo.status,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(LucideIcons.mapPin, size: 11, color: AppColors.textLight),
                        const SizedBox(width: 4),
                        Text(
                          '${dojo.kota}, ${dojo.provinsi}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Quick Stats Row inside Card
                    Row(
                      children: [
                        _quickStatBadge(LucideIcons.users, '${dojo.jumlahAtlet} Atlet'),
                        const SizedBox(width: 10),
                        _quickStatBadge(LucideIcons.userCheck, '${dojo.jumlahPelatih} Pelatih'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              // Option button
              IconButton(
                icon: const Icon(LucideIcons.moreVertical, size: 18, color: AppColors.textLight),
                onPressed: () => _showQuickActionsSheet(dojo),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickStatBadge(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: AppColors.textLight),
        const SizedBox(width: 3),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.building2, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          const Text(
            'Tidak ada dojo ditemukan',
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

  void _showQuickActionsSheet(DojoModel dojo) {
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
                dojo.name,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.textPrimary),
              ),
              Text(
                '${dojo.kota}, ${dojo.provinsi}',
                style: const TextStyle(fontSize: 12, color: AppColors.textLight),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(LucideIcons.info, color: AppColors.primary),
                title: const Text('Detail Profil Dojo Lengkap', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  _showDetailBottomSheet(dojo);
                },
              ),
              ListTile(
                leading: const Icon(LucideIcons.edit2, color: Colors.blue),
                title: const Text('Edit Informasi Dojo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onEdit(dojo);
                },
              ),
              const Divider(color: Color(0xFFF3F4F6)),
              ListTile(
                leading: const Icon(LucideIcons.trash2, color: Colors.red),
                title: const Text('Hapus Dojo', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  widget.onDelete(dojo);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showDetailBottomSheet(DojoModel dojo) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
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

                      // Dojo Header Box
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(LucideIcons.building2, color: AppColors.primary, size: 32),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              dojo.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${dojo.kota}, ${dojo.provinsi}',
                              style: const TextStyle(fontSize: 13, color: AppColors.textLight),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: (dojo.status.toLowerCase() == 'aktif' ? const Color(0xFF10B981) : Colors.red).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'Dojo ${dojo.status}',
                                style: TextStyle(
                                  color: dojo.status.toLowerCase() == 'aktif' ? const Color(0xFF10B981) : Colors.red,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Section: Statistik Dojo
                      _buildDetailSectionTitle('Statistik Dojo'),
                      _buildDetailCard([
                        Row(
                          children: [
                            Expanded(child: _buildGridStat('Total Atlet', dojo.jumlahAtlet.toString(), LucideIcons.users, Colors.red)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildGridStat('Total Pelatih', dojo.jumlahPelatih.toString(), LucideIcons.userCheck, Colors.green)),
                          ],
                        ),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Kepengurusan Dojo
                      _buildDetailSectionTitle('Struktur Kepengurusan'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.user, 'Ketua Dojo', dojo.summary.ketua.isNotEmpty ? dojo.summary.ketua : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.user, 'Sekretaris', dojo.summary.sekretaris.isNotEmpty ? dojo.summary.sekretaris : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.user, 'Bendahara', dojo.summary.bendahara.isNotEmpty ? dojo.summary.bendahara : 'Tidak diisi'),
                      ]),
                      const SizedBox(height: 16),

                      // Section: Detail Informasi
                      _buildDetailSectionTitle('Informasi Kontak & Operasional'),
                      _buildDetailCard([
                        _buildDetailItem(LucideIcons.calendar, 'Tahun Berdiri', dojo.summary.tahunBerdiri.isNotEmpty ? dojo.summary.tahunBerdiri : '-'),
                        _buildDetailItem(LucideIcons.phone, 'No. Telepon', dojo.summary.telepon.isNotEmpty ? dojo.summary.telepon : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mail, 'Email Dojo', dojo.summary.email.isNotEmpty ? dojo.summary.email : 'Tidak diisi'),
                        _buildDetailItem(LucideIcons.mapPin, 'Alamat Lengkap', dojo.summary.alamat.isNotEmpty ? dojo.summary.alamat : 'Tidak diisi'),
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

  Widget _buildGridStat(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ],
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
