import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../models/dojo_model.dart';
import '../widgets/dojo_top_bar.dart';
import '../widgets/dojo_stats_row.dart';
import '../widgets/dojo_data_table.dart';
import '../widgets/dojo_detail_panel.dart';
import '../widgets/dojo_form.dart';
import '../providers/dojo_provider.dart';

import '../widgets/dojo_mobile_list.dart';

class DojoScreen extends StatefulWidget {
  const DojoScreen({super.key});

  @override
  State<DojoScreen> createState() => _DojoScreenState();
}

class _DojoScreenState extends State<DojoScreen> {
  DojoModel? _selectedDojo;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await DojoProvider.instance.fetchDojos();
    if (mounted && DojoProvider.instance.dojos.isNotEmpty) {
      setState(() {
        _selectedDojo = DojoProvider.instance.dojos.first;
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
          const DojoTopBar(),
          ListenableBuilder(
            listenable: DojoProvider.instance,
            builder: (context, _) {
              if (DojoProvider.instance.isLoading) {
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
                          child: _buildPageHeader(),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: const DojoStatsRow(),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: DojoMobileList(
                            dojos: DojoProvider.instance.dojos,
                            onSelect: (d) => setState(() => _selectedDojo = d),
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
                      const DojoStatsRow(),
                      const SizedBox(height: 10),
                      Expanded(child: _buildDataSection()),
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
              'Dojo',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.1),
            ),
            SizedBox(height: 2),
            Text(
              'Dashboard  ›  Dojo',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDataSection() {
    final dojos = DojoProvider.instance.dojos;
    if (_selectedDojo == null) {
      return DojoDataTable(
        dojos: dojos,
        selectedId: null,
        onSelect: (d) => setState(() => _selectedDojo = d),
        onAdd: _onAdd,
        onEdit: _onEdit,
        onDelete: _onDelete,
      );
    }
    return Column(
      children: [
        Expanded(
          flex: 12,
          child: DojoDataTable(
            dojos: dojos,
            selectedId: _selectedDojo!.id,
            onSelect: (d) => setState(() => _selectedDojo = d),
            onAdd: _onAdd,
            onEdit: _onEdit,
            onDelete: _onDelete,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(flex: 8, child: DojoDetailPanel(dojo: _selectedDojo!, onClose: () => setState(() => _selectedDojo = null))),
      ],
    );
  }

  void _onAdd() {
    showDialog(context: context, builder: (context) => DojoForm(onSave: (d) => DojoProvider.instance.addDojo(d)));
  }

  void _onEdit(DojoModel d) {
    showDialog(
      context: context,
      builder: (context) => DojoForm(
        dojo: d,
        onSave: (updated) {
          DojoProvider.instance.updateDojo(updated);
          if (_selectedDojo?.id == updated.id) setState(() => _selectedDojo = updated);
        },
      ),
    );
  }

  void _onDelete(DojoModel d) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Dojo'),
        content: Text('Apakah Anda yakin ingin menghapus ${d.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              DojoProvider.instance.deleteDojo(d.id);
              if (_selectedDojo?.id == d.id) setState(() => _selectedDojo = null);
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
