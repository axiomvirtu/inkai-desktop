import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/pelatih_model.dart';
import '../widgets/pelatih_top_bar.dart';
import '../widgets/pelatih_stats_row.dart';
import '../widgets/pelatih_data_table.dart';
import '../widgets/pelatih_detail_panel.dart';
import '../widgets/pelatih_form.dart';
import '../providers/pelatih_provider.dart';
import '../widgets/pelatih_mobile_list.dart';

class PelatihScreen extends StatefulWidget {
  const PelatihScreen({super.key});

  @override
  State<PelatihScreen> createState() => _PelatihScreenState();
}

class _PelatihScreenState extends State<PelatihScreen> {
  PelatihModel? _selected;
  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await PelatihProvider.instance.fetchPelatih();
    if (mounted && PelatihProvider.instance.pelatih.isNotEmpty) {
      setState(() {
        _selected = PelatihProvider.instance.pelatih.first;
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
          const PelatihTopBar(),
          ListenableBuilder(
            listenable: PelatihProvider.instance,
            builder: (context, _) {
              if (PelatihProvider.instance.isLoading) {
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
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Data Pelatih', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.1)),
                              SizedBox(height: 2),
                              Text('Dashboard  ›  Pelatih', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: PelatihStatsRow(),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: PelatihMobileList(
                            pelatihList: PelatihProvider.instance.pelatih,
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
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Data Pelatih', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.1)),
                          SizedBox(height: 2),
                          Text('Dashboard  ›  Pelatih', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const PelatihStatsRow(),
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

  Widget _dataSection() {
    final pelatih = PelatihProvider.instance.pelatih;
    if (_selected == null) {
      return PelatihDataTable(
        pelatihList: pelatih,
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
          child: PelatihDataTable(
            pelatihList: pelatih,
            selectedId: _selected!.id,
            onSelect: (p) => setState(() => _selected = p),
            onAdd: _onAdd,
            onEdit: _onEdit,
            onDelete: _onDelete,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(flex: 8, child: PelatihDetailPanel(pelatih: _selected!, onClose: () => setState(() => _selected = null))),
      ],
    );
  }

  void _onAdd() {
    showDialog(context: context, builder: (context) => PelatihForm(onSave: (p) => PelatihProvider.instance.addPelatih(p)));
  }

  void _onEdit(PelatihModel p) {
    showDialog(
      context: context,
      builder: (context) => PelatihForm(
        pelatih: p,
        onSave: (updated) {
          PelatihProvider.instance.updatePelatih(updated);
          if (_selected?.id == updated.id) setState(() => _selected = updated);
        },
      ),
    );
  }

  void _onDelete(PelatihModel p) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Pelatih'),
        content: Text('Apakah Anda yakin ingin menghapus ${p.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              PelatihProvider.instance.deletePelatih(p.id);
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
