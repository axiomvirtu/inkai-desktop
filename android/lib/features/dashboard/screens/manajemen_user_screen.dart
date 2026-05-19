import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/auth/app_session.dart';
import '../../../core/config/role_features.dart';
import '../../../core/theme/app_colors.dart';
import '../models/app_user_model.dart';
import '../providers/dojo_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/admin_page_shell.dart';
import '../widgets/user_form_dialog.dart';

class ManajemenUserScreen extends StatefulWidget {
  const ManajemenUserScreen({super.key});

  @override
  State<ManajemenUserScreen> createState() => _ManajemenUserScreenState();
}

class _ManajemenUserScreenState extends State<ManajemenUserScreen> {
  String _roleFilter = 'Semua';

  @override
  void initState() {
    super.initState();
    UserProvider.instance.load();
    DojoProvider.instance.fetchDojos();
  }

  List<AppUserModel> get _filtered {
    final users = UserProvider.instance.users.where((u) => u.isActive).toList();
    if (_roleFilter == 'Semua') return users;
    return users.where((u) => u.roleLabel == _roleFilter).toList();
  }

  List<String> get _filterRoles {
    return ['Semua', 'Admin', 'Pengurus Kabupaten', 'Pengurus Dojo', 'Pelatih', 'Orang Tua'];
  }

  Future<void> _openForm({AppUserModel? user}) async {
    final roles = UserProvider.instance.creatableRoles;
    if (roles.isEmpty && user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anda tidak dapat menambah user baru')),
      );
      return;
    }
    await showDialog(
      context: context,
      builder: (_) => UserFormDialog(
        user: user,
        roleOptions: user != null
            ? [
                CreatableRoleOption(value: user.role, label: user.roleLabel),
                ...roles.where((r) => r.value != user.role),
              ]
            : roles,
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: UserProvider.instance,
      builder: (context, _) {
        final provider = UserProvider.instance;
        final activeUsers = _filtered;
        final pendingUsers = provider.users.where((u) => !u.isActive).toList();
        
        final totalCount = provider.users.length;
        final activeCount = provider.users.where((u) => u.isActive).length;
        final pendingCount = pendingUsers.length;
        final canAdd = provider.creatableRoles.isNotEmpty;

        return DefaultTabController(
          length: 2,
          child: AdminPageScaffold(
            searchHint: 'Cari nama, email, role...',
            title: 'Manajemen User',
            breadcrumb: _breadcrumbForRole(),
            actions: [
              if (canAdd)
                adminPrimaryButton('Tambah Akun Login', onPressed: () => _openForm()),
            ],
            stats: [
              AdminStatCard(
                label: 'Total User',
                value: '$totalCount',
                subtitle: 'Dapat login ke app',
                icon: LucideIcons.users,
                accent: AppColors.primary,
                bg: const Color(0xFFFFEBEE),
              ),
              AdminStatCard(
                label: 'Aktif',
                value: '$activeCount',
                subtitle: 'Dapat login',
                icon: LucideIcons.userCheck,
                accent: AppColors.success,
                bg: const Color(0xFFE8F8F0),
              ),
              AdminStatCard(
                label: 'Persetujuan Baru',
                value: '$pendingCount',
                subtitle: 'Menunggu disetujui',
                icon: LucideIcons.clock,
                accent: AppColors.warning,
                bg: const Color(0xFFFFF3E0),
              ),
            ],
            belowStats: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  tabs: [
                    Tab(text: 'Daftar Akun Aktif'),
                    Tab(text: 'Persetujuan Pendaftaran'),
                  ],
                ),
                SizedBox(height: 16),
              ],
            ),
            body: provider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : TabBarView(
                    children: [
                      // TAB 1: AKUN AKTIF
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (AppSession.role == AppRole.pengurusKabupaten)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Anda dapat menambah akun Pengurus Dojo, Pelatih, dan Orang Tua. Menu pembayaran tidak tersedia untuk Pengurus Kabupaten.',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ),
                          if (AppSession.role == AppRole.pengurusDojo)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Anda dapat menambah akun Pelatih dan Orang Tua untuk dojo ${AppSession.dojoName ?? ""}.',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ),
                          _filterChips(),
                          const SizedBox(height: 16),
                          Expanded(
                            child: AdminSectionCard(
                              title: 'Daftar Akun Login Aktif',
                              padding: EdgeInsets.zero,
                              fillHeight: true,
                              child: _userTable(activeUsers),
                            ),
                          ),
                        ],
                      ),
                      // TAB 2: PERSETUJUAN PENDAFTARAN
                      AdminSectionCard(
                        title: 'Antrean Pendaftar Mandiri Baru',
                        padding: EdgeInsets.zero,
                        fillHeight: true,
                        child: _approvalTable(pendingUsers),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  String _breadcrumbForRole() {
    switch (AppSession.role) {
      case AppRole.admin:
        return 'Dashboard  ›  Pengaturan  ›  Akun Pengguna';
      case AppRole.pengurusKabupaten:
        return 'Dashboard  ›  Manajemen Akun';
      case AppRole.pengurusDojo:
        return 'Dashboard  ›  ${AppSession.dojoName ?? "Dojo"}  ›  Akun';
      default:
        return 'Manajemen User';
    }
  }

  Widget _filterChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _filterRoles.map((role) {
        final selected = _roleFilter == role;
        return InkWell(
          onTap: () => setState(() => _roleFilter = role),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: selected ? AppColors.primary : AppColors.border),
            ),
            child: Text(
              role,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _userTable(List<AppUserModel> users) {
    if (users.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            'Tidak ada akun aktif yang cocok dengan filter.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 600;
    if (isMobile) {
      return ListView.builder(
        itemCount: users.length,
        padding: const EdgeInsets.all(10),
        itemBuilder: (context, i) {
          final user = users[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      user.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text(user.email, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                user.roleLabel,
                                style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: const BoxDecoration(
                                color: Color(0xFFE8F8F0),
                                borderRadius: BorderRadius.all(Radius.circular(6)),
                              ),
                              child: const Text(
                                'Aktif',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.success),
                              ),
                            ),
                          ],
                        ),
                        if (user.dojoName != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(LucideIcons.home, size: 10, color: AppColors.textLight),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  user.dojoName!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) async {
                      if (v == 'edit') {
                        await _openForm(user: user);
                      } else if (v == 'delete') {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Hapus akun?'),
                            content: Text('Hapus login ${user.email}?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
                            ],
                          ),
                        );
                        if (ok == true) {
                          final err = await UserProvider.instance.deleteUser(user.id);
                          if (mounted && err != null) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                          }
                        }
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Column(
      children: [
        _tableHeader(),
        Expanded(
          child: ListView.separated(
            itemCount: users.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
            itemBuilder: (context, i) => _userRow(users[i]),
          ),
        ),
      ],
    );
  }

  Widget _tableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xFFF9FAFB),
      child: const Row(
        children: [
          Expanded(flex: 4, child: Text('Nama & Email', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          Expanded(flex: 2, child: Text('Role', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          Expanded(flex: 3, child: Text('Dojo', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          Expanded(flex: 2, child: Text('Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          SizedBox(width: 60),
        ],
      ),
    );
  }

  Widget _userRow(AppUserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(user.email, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(user.roleLabel, style: const TextStyle(fontSize: 12))),
          Expanded(flex: 3, child: Text(user.dojoName ?? '—', style: const TextStyle(fontSize: 12))),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F8F0),
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: const Text(
                'Aktif',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'edit') {
                await _openForm(user: user);
              } else if (v == 'delete') {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Hapus akun?'),
                    content: Text('Hapus login ${user.email}?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
                    ],
                  ),
                );
                if (ok == true) {
                  final err = await UserProvider.instance.deleteUser(user.id);
                  if (mounted && err != null) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                  }
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _approvalTable(List<AppUserModel> pendingUsers) {
    if (pendingUsers.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Text(
            'Tidak ada pendaftar baru yang menunggu persetujuan.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final isMobile = MediaQuery.of(context).size.width < 600;
    if (isMobile) {
      return ListView.builder(
        itemCount: pendingUsers.length,
        padding: const EdgeInsets.all(10),
        itemBuilder: (context, i) {
          final user = pendingUsers[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.warning.withValues(alpha: 0.1),
                    child: Text(
                      user.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text(user.email, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                user.roleLabel,
                                style: const TextStyle(color: AppColors.primary, fontSize: 9, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.all(Radius.circular(6)),
                              ),
                              child: const Text(
                                'Pending',
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.warning),
                              ),
                            ),
                          ],
                        ),
                        if (user.dojoName != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(LucideIcons.home, size: 10, color: AppColors.textLight),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  user.dojoName!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          final err = await UserProvider.instance.updateUser(
                            id: user.id,
                            name: user.name,
                            role: user.role,
                            dojoId: user.dojoId,
                            dojoName: user.dojoName,
                            isActive: true,
                          );
                          if (mounted) {
                            if (err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Akun pendaftar berhasil disetujui!'), backgroundColor: Colors.green),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.success,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(8),
                          minimumSize: Size.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Icon(LucideIcons.check, size: 14),
                      ),
                      const SizedBox(height: 8),
                      IconButton(
                        icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Tolak Pendaftaran?'),
                              content: Text('Hapus dan tolak pendaftaran dari ${user.email}?'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                                  child: const Text('Tolak & Hapus'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) {
                            final err = await UserProvider.instance.deleteUser(user.id);
                            if (mounted && err != null) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                            }
                          }
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Column(
      children: [
        _approvalTableHeader(),
        Expanded(
          child: ListView.separated(
            itemCount: pendingUsers.length,
            separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
            itemBuilder: (context, i) => _approvalRow(pendingUsers[i]),
          ),
        ),
      ],
    );
  }

  Widget _approvalTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: const Color(0xFFF9FAFB),
      child: const Row(
        children: [
          Expanded(flex: 4, child: Text('Nama & Email', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          Expanded(flex: 2, child: Text('Pilihan Peran', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          Expanded(flex: 3, child: Text('Dojo / Ranting', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          Expanded(flex: 2, child: Text('Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary))),
          SizedBox(width: 160),
        ],
      ),
    );
  }

  Widget _approvalRow(AppUserModel user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(user.email, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
              ],
            ),
          ),
          Expanded(flex: 2, child: Text(user.roleLabel, style: const TextStyle(fontSize: 12))),
          Expanded(flex: 3, child: Text(user.dojoName ?? '—', style: const TextStyle(fontSize: 12))),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF3E0),
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
              child: const Text(
                'Pending',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            onPressed: () async {
              final err = await UserProvider.instance.updateUser(
                id: user.id,
                name: user.name,
                role: user.role,
                dojoId: user.dojoId,
                dojoName: user.dojoName,
                isActive: true,
              );
              if (mounted) {
                if (err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Akun pendaftar berhasil disetujui!'), backgroundColor: Colors.green),
                  );
                }
              }
            },
            icon: const Icon(LucideIcons.check, size: 14),
            label: const Text('Setujui', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Tolak Pendaftaran?'),
                  content: Text('Hapus dan tolak pendaftaran dari ${user.email}?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Tolak & Hapus'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                final err = await UserProvider.instance.deleteUser(user.id);
                if (mounted && err != null) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
