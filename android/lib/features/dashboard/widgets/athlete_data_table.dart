import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/athlete_model.dart';

class AthleteDataTable extends StatelessWidget {
  final List<AthleteModel> athletes;
  final String? selectedId;
  final ValueChanged<AthleteModel> onSelect;
  final VoidCallback onAdd;
  final ValueChanged<AthleteModel> onEdit;
  final ValueChanged<AthleteModel> onDelete;

  const AthleteDataTable({
    super.key,
    required this.athletes,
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
          final isMobile = constraints.maxWidth < 700;
          return Column(
            children: [
              _buildFilterBar(isMobile: isMobile),
              _buildTableHeader(isMobile: isMobile),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: athletes.length,
                  itemBuilder: (context, i) {
                    final athlete = athletes[i];
                    return _AthleteTableRow(
                      athlete: athlete,
                      isSelected: selectedId == athlete.id,
                      isAlternate: i.isOdd,
                      isMobile: isMobile,
                      onTap: () => onSelect(athlete),
                      onEdit: () => onEdit(athlete),
                      onDelete: () => onDelete(athlete),
                    );
                  },
                ),
              ),
              _buildPagination(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterBar({bool isMobile = false}) {
    if (isMobile) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            Expanded(child: _filterSearch()),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
              label: const Text('Tambah', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: _filterSearch(),
          ),
          const SizedBox(width: 8),
          _filterDropdown('Semua Dojo'),
          const SizedBox(width: 8),
          _filterDropdown('Semua Sabuk'),
          const SizedBox(width: 8),
          _filterDropdown('Semua Status'),
          const SizedBox(width: 8),
          _filterButton(),
          const Spacer(),
          _filterDropdown('Export'),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
            label: const Text(
              'Tambah Atlet',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              elevation: 0,
            ),
          ),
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
                hintText: 'Cari atlet (nama, NIA, dojo, pelatih)...',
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
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
          const SizedBox(width: 8),
          const Icon(
            LucideIcons.chevronDown,
            size: 14,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _filterButton() {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.slidersHorizontal, size: 14, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Text(
            'Filter Lainnya',
            style: TextStyle(fontSize: 12, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader({bool isMobile = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB)),
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: isMobile
          ? const Row(
              children: [
                SizedBox(width: 90, child: _HeaderCell('NIA')),
                Expanded(flex: 3, child: _HeaderCell('Nama Atlet')),
                Expanded(flex: 2, child: _HeaderCell('Sabuk')),
                SizedBox(width: 60, child: _HeaderCell('Status')),
                SizedBox(width: 80, child: _HeaderCell('Aksi', center: true)),
              ],
            )
          : const Row(
              children: [
                SizedBox(width: 130, child: _HeaderCell('NIA')),
                Expanded(flex: 2, child: _HeaderCell('Nama Atlet')),
                Expanded(child: _HeaderCell('Dojo')),
                Expanded(child: _HeaderCell('Sabuk')),
                Expanded(child: _HeaderCell('Pelatih')),
                Expanded(child: _HeaderCell('Tgl. Masuk')),
                SizedBox(width: 72, child: _HeaderCell('Status')),
                SizedBox(width: 110, child: _HeaderCell('Aksi', center: true)),
              ],
            ),
    );
  }

  Widget _buildPagination() {
    if (athletes.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Menampilkan ${athletes.length} dari ${athletes.length} data',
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
      child: Icon(
        icon,
        size: 16,
        color: enabled ? AppColors.textPrimary : AppColors.textLight,
      ),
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

class _AthleteTableRow extends StatelessWidget {
  final AthleteModel athlete;
  final bool isSelected;
  final bool isAlternate;
  final bool isMobile;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AthleteTableRow({
    required this.athlete,
    required this.isSelected,
    required this.isAlternate,
    this.isMobile = false,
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
        child: isMobile ? _buildMobileRow() : _buildDesktopRow(),
      ),
    );
  }

  Widget _buildMobileRow() {
    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            athlete.id,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            athlete.name,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 2,
          child: _beltCell(),
        ),
        SizedBox(width: 60, child: _statusBadge()),
        SizedBox(width: 80, child: _actionButtons()),
      ],
    );
  }

  Widget _buildDesktopRow() {
    return Row(
      children: [
        SizedBox(
          width: 130,
          child: Text(
            athlete.id,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          flex: 2,
          child: Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundImage: NetworkImage(athlete.avatarUrl),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  athlete.name,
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
          child: Text(
            athlete.dojo == 'd1' ? 'Dojo Pusat INKAI' : (athlete.dojo == 'd2' ? 'Dojo Prestasi' : athlete.dojo),
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        Expanded(child: _beltCell()),
        Expanded(
          child: Text(
            athlete.pelatih,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            athlete.tglMasuk,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ),
        SizedBox(width: 72, child: _statusBadge()),
        SizedBox(width: 110, child: _actionButtons()),
      ],
    );
  }

  Widget _beltCell() {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: athlete.sabukColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            athlete.sabuk,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F8F0),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        athlete.status,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF27AE60),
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
