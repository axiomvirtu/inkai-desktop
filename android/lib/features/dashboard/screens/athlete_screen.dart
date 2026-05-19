import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/athlete_model.dart';
import '../widgets/athlete_top_bar.dart';
import '../widgets/athlete_stats_row.dart';
import '../widgets/athlete_data_table.dart';
import '../widgets/athlete_detail_panel.dart';
import '../widgets/athlete_form.dart';
import '../providers/athlete_provider.dart';

import '../widgets/athlete_mobile_list.dart';

class AthleteScreen extends StatefulWidget {
  const AthleteScreen({super.key});

  @override
  State<AthleteScreen> createState() => _AthleteScreenState();
}

class _AthleteScreenState extends State<AthleteScreen> {
  AthleteModel? _selectedAthlete;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    await AthleteProvider.instance.fetchAthletes();
    if (mounted && AthleteProvider.instance.athletes.isNotEmpty) {
      setState(() {
        _selectedAthlete = AthleteProvider.instance.athletes.first;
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
          const AthleteTopBar(),
          ListenableBuilder(
            listenable: AthleteProvider.instance,
            builder: (context, _) {
              if (AthleteProvider.instance.isLoading) {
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
                          child: const AthleteStatsRow(),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: AthleteMobileList(
                            athletes: AthleteProvider.instance.athletes,
                            onSelect: _onSelectAthlete,
                            onAdd: _onAddAthlete,
                            onEdit: _onEditAthlete,
                            onDelete: _onDeleteAthlete,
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
                      const AthleteStatsRow(),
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

  Widget _buildDataSection() {
    final athletes = AthleteProvider.instance.athletes;
    if (_selectedAthlete == null) {
      return AthleteDataTable(
        athletes: athletes,
        selectedId: null,
        onSelect: _onSelectAthlete,
        onAdd: _onAddAthlete,
        onEdit: _onEditAthlete,
        onDelete: _onDeleteAthlete,
      );
    }

    return Column(
      children: [
        Expanded(
          flex: 12,
          child: AthleteDataTable(
            athletes: athletes,
            selectedId: _selectedAthlete!.id,
            onSelect: _onSelectAthlete,
            onAdd: _onAddAthlete,
            onEdit: _onEditAthlete,
            onDelete: _onDeleteAthlete,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          flex: 8,
          child: AthleteDetailPanel(
            athlete: _selectedAthlete!,
            onClose: () => setState(() => _selectedAthlete = null),
          ),
        ),
      ],
    );
  }

  void _onSelectAthlete(AthleteModel athlete) {
    setState(() => _selectedAthlete = athlete);
  }

  void _onAddAthlete() {
    showDialog(
      context: context,
      builder: (context) => AthleteForm(
        onSave: (athlete) {
          AthleteProvider.instance.addAthlete(athlete);
        },
      ),
    );
  }

  void _onEditAthlete(AthleteModel athlete) {
    showDialog(
      context: context,
      builder: (context) => AthleteForm(
        athlete: athlete,
        onSave: (updated) {
          AthleteProvider.instance.updateAthlete(updated);
          if (_selectedAthlete?.id == updated.id) {
            setState(() => _selectedAthlete = updated);
          }
        },
      ),
    );
  }

  void _onDeleteAthlete(AthleteModel athlete) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Atlet'),
        content: Text('Apakah Anda yakin ingin menghapus ${athlete.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              AthleteProvider.instance.deleteAthlete(athlete.id);
              if (_selectedAthlete?.id == athlete.id) {
                setState(() => _selectedAthlete = null);
              }
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Data Atlet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                height: 1.1,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Dashboard  ›  Atlet',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ],
    );
  }
}
