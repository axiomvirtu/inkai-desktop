import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dojo_model.dart';

class DojoDataTable extends StatelessWidget {
  final List<DojoModel> dojos;
  final String? selectedId;
  final ValueChanged<DojoModel> onSelect;
  final VoidCallback onAdd;
  final ValueChanged<DojoModel> onEdit;
  final ValueChanged<DojoModel> onDelete;

  const DojoDataTable({
    super.key,
    required this.dojos,
    required this.selectedId,
    required this.onSelect,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth > 1000 ? constraints.maxWidth : 1000,
                minHeight: constraints.maxHeight,
                maxHeight: constraints.maxHeight,
              ),
              child: Column(
                children: [
                  _buildFilterBar(),
                  _buildTableHeader(),
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: dojos.length,
                      itemBuilder: (context, i) {
                        final dojo = dojos[i];
                        return _DojoTableRow(
                          dojo: dojo,
                          isSelected: selectedId == dojo.id,
                          isAlternate: i.isOdd,
                          onTap: () => onSelect(dojo),
                          onEdit: () => onEdit(dojo),
                          onDelete: () => onDelete(dojo),
                        );
                      },
                    ),
                  ),
                  _buildPagination(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Expanded(flex: 3, child: _filterSearch()),
          const SizedBox(width: 8),
          _filterDropdown('Semua Status'),
          const SizedBox(width: 8),
          _filterDropdown('Semua Kota'),
          const SizedBox(width: 8),
          _filterDropdown('Semua Provinsi'),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text('Tambah Dojo'),
          ),
          const Spacer(),
          _filterDropdown('Export'),
        ],
      ),
    );
  }

  Widget _filterSearch() {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(LucideIcons.search, size: 16, color: AppColors.textLight),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari dojo, alamat, kota...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
                isDense: true,
                hintStyle: const TextStyle(fontSize: 12, color: AppColors.textLight),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterDropdown(String label) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
          const SizedBox(width: 8),
          const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
        ],
      ),
    );
  }


  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB)),
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: const Row(
        children: [
          Expanded(flex: 2, child: _HeaderCell('Nama Dojo')),
          Expanded(child: _HeaderCell('Kota')),
          Expanded(child: _HeaderCell('Provinsi')),
          Expanded(child: _HeaderCell('Pengurus')),
          SizedBox(width: 56, child: _HeaderCell('Pelatih', center: true)),
          SizedBox(width: 56, child: _HeaderCell('Atlet', center: true)),
          SizedBox(width: 72, child: _HeaderCell('Status')),
          SizedBox(width: 100, child: _HeaderCell('Aksi', center: true)),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    if (dojos.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Menampilkan ${dojos.length} dari ${dojos.length} data',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          Row(
            children: [
              _pageArrow(LucideIcons.chevronLeft, enabled: false),
              _pageNum('1', active: true),
              _pageArrow(LucideIcons.chevronRight, enabled: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pageNum(String label, {bool active = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        border: active ? null : Border.all(color: const Color(0xFFE5E7EB)),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : AppColors.textPrimary,
          fontSize: 12,
          fontWeight: active ? FontWeight.bold : FontWeight.w500,
        ),
      ),
    );
  }

  Widget _pageArrow(IconData icon, {required bool enabled}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Icon(icon, size: 16, color: enabled ? AppColors.textPrimary : AppColors.textLight),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final bool center;

  const _HeaderCell(this.text, {this.center = false});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 12,
        color: AppColors.textSecondary,
      ),
    );
  }
}

class _DojoTableRow extends StatelessWidget {
  final DojoModel dojo;
  final bool isSelected;
  final bool isAlternate;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _DojoTableRow({
    required this.dojo,
    required this.isSelected,
    required this.isAlternate,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    if (isSelected) {
      bg = AppColors.primary.withValues(alpha: 0.04);
    } else if (isAlternate) {
      bg = const Color(0xFFFAFAFA);
    } else {
      bg = Colors.white;
    }

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          border: const Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      dojo.imageUrl,
                      width: 32,
                      height: 32,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 32,
                        height: 32,
                        color: AppColors.primary.withValues(alpha: 0.1),
                        child: const Icon(LucideIcons.home, size: 16, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      dojo.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Text(dojo.kota, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
            Expanded(
              child: Text(dojo.provinsi, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
            Expanded(
              child: Text(dojo.pengurus, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ),
            SizedBox(
              width: 56,
              child: Text(
                '${dojo.jumlahPelatih}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            SizedBox(
              width: 56,
              child: Text(
                '${dojo.jumlahAtlet}',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ),
            SizedBox(width: 72, child: _statusBadge()),
            SizedBox(width: 100, child: _actionButtons()),
          ],
        ),
      ),
    );
  }

  Widget _statusBadge() {
    final isAktif = dojo.isAktif;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAktif ? const Color(0xFFE8F8F0) : const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        dojo.status,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: isAktif ? const Color(0xFF27AE60) : AppColors.error,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _actionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _actionIcon(LucideIcons.eye, onTap: onTap),
        const SizedBox(width: 6),
        _actionIcon(LucideIcons.pencil, onTap: onEdit),
        const SizedBox(width: 6),
        _actionIcon(LucideIcons.trash2, color: AppColors.error, onTap: onDelete),
      ],
    );
  }

  Widget _actionIcon(IconData icon, {Color? color, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Icon(icon, size: 14, color: color ?? AppColors.textSecondary),
      ),
    );
  }
}
