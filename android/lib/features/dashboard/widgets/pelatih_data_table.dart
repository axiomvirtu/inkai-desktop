import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/pelatih_model.dart';

class PelatihDataTable extends StatelessWidget {
  final List<PelatihModel> pelatihList;
  final String? selectedId;
  final ValueChanged<PelatihModel> onSelect;
  final VoidCallback onAdd;
  final ValueChanged<PelatihModel> onEdit;
  final ValueChanged<PelatihModel> onDelete;

  const PelatihDataTable({
    super.key,
    required this.pelatihList,
    required this.selectedId,
    required this.onSelect,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5E7EB))),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _filterBar(),
          _header(),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: pelatihList.length,
              itemBuilder: (_, i) {
                final pelatih = pelatihList[i];
                return _PelatihTableRow(
                  pelatih: pelatih,
                  isSelected: selectedId == pelatih.id,
                  isAlternate: i.isOdd,
                  onTap: () => onSelect(pelatih),
                  onEdit: () => onEdit(pelatih),
                  onDelete: () => onDelete(pelatih),
                );
              },
            ),
          ),
          _pagination('Menampilkan 0 dari 0 data', '0'),
        ],
      ),
    );
  }

  Widget _filterBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(
        children: [
          Expanded(flex: 3, child: _search('Cari pelatih (nama, NIP, dojo, spesialisasi)...')),
          const SizedBox(width: 8),
          _dropdown('Semua Dojo'),
          const SizedBox(width: 8),
          _dropdown('Semua Sabuk'),
          const SizedBox(width: 8),
          _dropdown('Semua Status'),
          const SizedBox(width: 8),
          _filterBtn(),
          const Spacer(),
          _dropdown('Export'),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
            label: const Text('Tambah Pelatih', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _search(String hint) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE5E7EB)), borderRadius: BorderRadius.circular(8)),
        child: Row(children: [
          const Icon(LucideIcons.search, size: 16, color: AppColors.textLight),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: hint,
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
        ]),
      );

  Widget _dropdown(String label) => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE5E7EB)), borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 8),
          const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.textSecondary),
        ]),
      );

  Widget _filterBtn() => Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE5E7EB)), borderRadius: BorderRadius.circular(8)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(LucideIcons.slidersHorizontal, size: 14, color: AppColors.textSecondary),
          SizedBox(width: 8),
          Text('Filter Lainnya', style: TextStyle(fontSize: 12)),
        ]),
      );

  Widget _header() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: const BoxDecoration(color: Color(0xFFF9FAFB), border: Border(top: BorderSide(color: Color(0xFFE5E7EB)), bottom: BorderSide(color: Color(0xFFE5E7EB)))),
        child: const Row(children: [
          SizedBox(width: 120, child: _H('NIP')),
          Expanded(flex: 2, child: _H('Nama Pelatih')),
          Expanded(child: _H('Dojo')),
          Expanded(child: _H('Sabuk')),
          Expanded(child: _H('Spesialisasi')),
          Expanded(child: _H('Tgl. Bergabung')),
          SizedBox(width: 72, child: _H('Status')),
          SizedBox(width: 100, child: _H('Aksi', c: true)),
        ]),
      );

  Widget _pagination(String text, String lastPage) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          Row(children: [
            _arrow(LucideIcons.chevronLeft, false),
            _num('1', true),
            _num('2'),
            _num('3'),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Text('...', style: TextStyle(color: AppColors.textLight))),
            _num(lastPage),
            _arrow(LucideIcons.chevronRight, true),
          ]),
        ]),
      );

  Widget _num(String l, [bool a = false]) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: a ? AppColors.primary : null, borderRadius: BorderRadius.circular(6), border: a ? null : Border.all(color: const Color(0xFFE5E7EB))),
        child: Text(l, style: TextStyle(fontSize: 12, color: a ? Colors.white : AppColors.textPrimary, fontWeight: a ? FontWeight.bold : FontWeight.w500)),
      );

  Widget _arrow(IconData i, bool e) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 26,
        height: 26,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFE5E7EB))),
        child: Icon(i, size: 16, color: e ? AppColors.textPrimary : AppColors.textLight),
      );
}

class _H extends StatelessWidget {
  final String t;
  final bool c;
  const _H(this.t, {this.c = false});
  @override
  Widget build(BuildContext context) => Text(t, textAlign: c ? TextAlign.center : TextAlign.start, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textSecondary));
}

class _PelatihTableRow extends StatelessWidget {
  final PelatihModel pelatih;
  final bool isSelected, isAlternate;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _PelatihTableRow({
    required this.pelatih,
    required this.isSelected,
    required this.isAlternate,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isSelected ? AppColors.primary.withValues(alpha: 0.04) : (isAlternate ? const Color(0xFFFAFAFA) : Colors.white);
    final aktif = pelatih.status == 'Aktif';
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: bg, border: const Border(bottom: BorderSide(color: Color(0xFFE5E7EB)))),
        child: Row(children: [
          SizedBox(width: 120, child: Text(pelatih.id, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
          Expanded(
            flex: 2,
            child: Row(children: [
              CircleAvatar(radius: 13, backgroundImage: NetworkImage(pelatih.avatarUrl)),
              const SizedBox(width: 10),
              Expanded(child: Text(pelatih.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            ]),
          ),
          Expanded(child: Text(pelatih.dojo, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
          Expanded(
            child: Row(children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: pelatih.sabukColor, shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Flexible(child: Text(pelatih.sabuk, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
            ]),
          ),
          Expanded(child: Text(pelatih.spesialisasi, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
          Expanded(child: Text(pelatih.tglBergabung, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))),
          SizedBox(
            width: 72,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: aktif ? const Color(0xFFE8F8F0) : const Color(0xFFFFEBEE), borderRadius: BorderRadius.circular(20)),
              child: Text(pelatih.status, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: aktif ? const Color(0xFF27AE60) : AppColors.error)),
            ),
          ),
          SizedBox(
            width: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _actionIcon(LucideIcons.eye, onTap: onTap),
                const SizedBox(width: 6),
                _actionIcon(LucideIcons.pencil, onTap: onEdit),
                const SizedBox(width: 6),
                _actionIcon(LucideIcons.trash2, color: AppColors.error, onTap: onDelete),
              ],
            ),
          ),
        ]),
      ),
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
