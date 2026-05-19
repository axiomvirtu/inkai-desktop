import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/pengurus_model.dart';
import '../widgets/pengurus_top_bar.dart';
import '../widgets/pengurus_stats_row.dart';
import '../widgets/pengurus_data_table.dart';
import '../widgets/pengurus_detail_panel.dart';
import '../widgets/pengurus_form.dart';
import '../providers/pengurus_provider.dart';
import '../widgets/pengurus_mobile_list.dart';

class PengurusScreen extends StatefulWidget {
  const PengurusScreen({super.key});

  @override
  State<PengurusScreen> createState() => _PengurusScreenState();
}

class _PengurusScreenState extends State<PengurusScreen> {
  PengurusModel? _selected;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await PengurusProvider.instance.fetchPengurus();
    if (mounted && PengurusProvider.instance.pengurus.isNotEmpty) {
      setState(() {
        _selected = PengurusProvider.instance.pengurus.first;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const PengurusTopBar(),
          ListenableBuilder(
            listenable: PengurusProvider.instance,
            builder: (context, _) {
              if (PengurusProvider.instance.isLoading) {
                return const Expanded(
                  child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                );
              }

              if (isMobile) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Pengurus',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.1),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Dashboard  ›  Pengurus',
                                    style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              ElevatedButton(
                                onPressed: _onAdd,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  minimumSize: const Size(0, 32),
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  elevation: 0,
                                ),
                                child: const Icon(LucideIcons.plus, size: 16, color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: PengurusStatsRow(),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: PengurusMobileList(
                            pengurusList: PengurusProvider.instance.pengurus,
                            onSelect: (p) => setState(() => _selected = p),
                            onAdd: _onAdd,
                            onEdit: _onEdit,
                            onDelete: _onDelete,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPageHeader(),
                      const SizedBox(height: 10),
                      const PengurusStatsRow(),
                      const SizedBox(height: 10),
                      Expanded(child: _dataSection()),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pengurus',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.1),
            ),
            SizedBox(height: 2),
            Text(
              'Dashboard  ›  Pengurus',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        const Spacer(),
        ElevatedButton.icon(
          onPressed: _onAdd,
          icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white),
          label: const Text('Tambah Pengurus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            minimumSize: const Size(0, 34),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
        ),
      ],
    );
  }

  Widget _dataSection() {
    final pengurus = PengurusProvider.instance.pengurus;
    if (_selected == null) {
      return PengurusDataTable(
        pengurusList: pengurus,
        selectedId: null,
        onSelect: (p) => setState(() => _selected = p),
        onAdd: _onAdd,
        onEdit: _onEdit,
        onDelete: _onDelete,
      );
    }
    return Column(
      children: [
        Expanded(
          flex: 12,
          child: PengurusDataTable(
            pengurusList: pengurus,
            selectedId: _selected!.id,
            onSelect: (p) => setState(() => _selected = p),
            onAdd: _onAdd,
            onEdit: _onEdit,
            onDelete: _onDelete,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(flex: 8, child: PengurusDetailPanel(pengurus: _selected!, onClose: () => setState(() => _selected = null))),
      ],
    );
  }

  void _onAdd() {
    showDialog(context: context, builder: (context) => PengurusForm(onSave: (p) => PengurusProvider.instance.addPengurus(p)));
  }

  void _onEdit(PengurusModel p) {
    showDialog(
      context: context,
      builder: (context) => PengurusForm(
        pengurus: p,
        onSave: (updated) {
          PengurusProvider.instance.updatePengurus(updated);
          if (_selected?.id == updated.id) setState(() => _selected = updated);
        },
      ),
    );
  }

  void _onDelete(PengurusModel p) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pengurus'),
        content: Text('Apakah Anda yakin ingin menghapus ${p.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              PengurusProvider.instance.deletePengurus(p.id);
              if (_selected?.id == p.id) setState(() => _selected = null);
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
