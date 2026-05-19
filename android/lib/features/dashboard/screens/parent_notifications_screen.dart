import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../data/parent_children_mock.dart';
import '../data/payment_store.dart';
import '../models/payment_model.dart';
import '../widgets/parent_child_switcher.dart';
import '../widgets/parent_children_scope.dart';
import '../widgets/parent_top_bar.dart';

enum _NotifFilter { semua, pembayaran, jadwal, pengumuman }

class ParentNotificationsScreen extends StatefulWidget {
  const ParentNotificationsScreen({super.key});

  @override
  State<ParentNotificationsScreen> createState() =>
      _ParentNotificationsScreenState();
}

class _ParentNotificationsScreenState extends State<ParentNotificationsScreen> {
  _NotifFilter _filter = _NotifFilter.semua;

  @override
  Widget build(BuildContext context) {
    final notifier = ParentChildrenScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const ParentTopBar(),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([notifier, PaymentStore.instance]),
              builder: (context, _) {
                PaymentStore.instance.initialize();
                if (!notifier.hasChildren) {
                  return const ParentNoChildrenPlaceholder(
                    subtitle: 'Notifikasi akan tampil setelah anak terdaftar di sistem.',
                  );
                }
                final items = _buildItems(notifier);
                final unread = items.where((n) => n.unread).toList();
                final read = items.where((n) => !n.unread).toList();
                final isMobile = MediaQuery.of(context).size.width < 600;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isMobile) ...[
                        ParentPageHeader(
                          title: 'Notifikasi',
                          subtitlePrefix: notifier.hasMultiple
                              ? 'Pengingat untuk semua anak ·'
                              : 'Pengumuman dan pengingat untuk',
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: () {},
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Tandai semua dibaca',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ] else ...[
                        Row(
                          children: [
                            Expanded(
                              child: ParentPageHeader(
                                title: 'Notifikasi',
                                subtitlePrefix: notifier.hasMultiple
                                    ? 'Pengingat untuk semua anak ·'
                                    : 'Pengumuman dan pengingat untuk',
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              child: const Text(
                                'Tandai semua dibaca',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 12),
                      _filterRow(),
                      if (items.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 40),
                          child: Center(
                            child: Text(
                              _emptyMessage(_filter),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        if (unread.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Belum dibaca',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final n in unread) _notificationTile(n),
                        ],
                        if (read.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Sudah dibaca',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          for (final n in read) _notificationTile(n),
                        ],
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<_ParentNotificationItem> _buildItems(ParentChildrenNotifier notifier) {
    final children = notifier.children;
    final childIds = children.map((c) => c.id).toList();
    final paymentAlerts = PaymentStore.instance.alertsForParentChildren(childIds);

    final paymentNotifs = paymentAlerts.map(_fromPaymentAlert).toList();
    final generalNotifs = <_ParentNotificationItem>[];

    for (final child in children) {
      for (final n in ParentChildrenMock.notificationsFor(child)) {
        generalNotifs.add(
          _ParentNotificationItem(
            id: '${child.id}-${n.title}',
            category: _categoryFromMock(n.title, n.body),
            title: notifier.hasMultiple ? '${child.name.split(' ').first}: ${n.title}' : n.title,
            body: n.body,
            time: n.time,
            unread: n.unread,
            icon: _iconForCategory(_categoryFromMock(n.title, n.body)),
            color: _colorForCategory(_categoryFromMock(n.title, n.body)),
          ),
        );
      }
    }

    final merged = [...paymentNotifs, ...generalNotifs];

    return merged.where((n) {
      switch (_filter) {
        case _NotifFilter.semua:
          return true;
        case _NotifFilter.pembayaran:
          return n.category == _NotifFilter.pembayaran;
        case _NotifFilter.jadwal:
          return n.category == _NotifFilter.jadwal;
        case _NotifFilter.pengumuman:
          return n.category == _NotifFilter.pengumuman;
      }
    }).toList();
  }

  _ParentNotificationItem _fromPaymentAlert(ParentPaymentAlert alert) {
    return _ParentNotificationItem(
      id: alert.id,
      category: _NotifFilter.pembayaran,
      title: alert.title,
      body: alert.message,
      time: alert.deadlineLabel ?? 'Perlu ditindaklanjuti',
      unread: true,
      icon: alert.kind.icon,
      color: alert.kind.color,
      amountLabel: alert.amountLabel,
    );
  }

  _NotifFilter _categoryFromMock(String title, String body) {
    final text = '${title.toLowerCase()} ${body.toLowerCase()}';
    if (text.contains('pembayaran') ||
        text.contains('tagihan') ||
        text.contains('iuran')) {
      return _NotifFilter.pembayaran;
    }
    if (text.contains('jadwal') ||
        text.contains('latihan') ||
        text.contains('ujian') ||
        text.contains('kejuaraan')) {
      return _NotifFilter.jadwal;
    }
    return _NotifFilter.pengumuman;
  }

  IconData _iconForCategory(_NotifFilter category) {
    switch (category) {
      case _NotifFilter.pembayaran:
        return LucideIcons.wallet;
      case _NotifFilter.jadwal:
        return LucideIcons.calendar;
      case _NotifFilter.pengumuman:
        return LucideIcons.megaphone;
      case _NotifFilter.semua:
        return LucideIcons.bell;
    }
  }

  Color _colorForCategory(_NotifFilter category) {
    switch (category) {
      case _NotifFilter.pembayaran:
        return AppColors.primary;
      case _NotifFilter.jadwal:
        return const Color(0xFF2980B9);
      case _NotifFilter.pengumuman:
        return const Color(0xFF8E44AD);
      case _NotifFilter.semua:
        return AppColors.primary;
    }
  }

  String _emptyMessage(_NotifFilter filter) {
    switch (filter) {
      case _NotifFilter.pembayaran:
        return 'Tidak ada pemberitahuan pembayaran saat ini.';
      case _NotifFilter.jadwal:
        return 'Tidak ada pemberitahuan jadwal.';
      case _NotifFilter.pengumuman:
        return 'Tidak ada pengumuman.';
      case _NotifFilter.semua:
        return 'Tidak ada notifikasi.';
    }
  }

  Widget _filterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _chip('Semua', _NotifFilter.semua),
          _chip('Pembayaran', _NotifFilter.pembayaran),
          _chip('Jadwal', _NotifFilter.jadwal),
          _chip('Pengumuman', _NotifFilter.pengumuman),
        ],
      ),
    );
  }

  Widget _chip(String label, _NotifFilter value) {
    final selected = _filter == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        selected: selected,
        onSelected: (_) => setState(() => _filter = value),
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary.withValues(alpha: 0.1),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: selected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: selected ? AppColors.primary : const Color(0xFFE5E7EB),
          ),
        ),
      ),
    );
  }

  Widget _notificationTile(_ParentNotificationItem n) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: n.unread ? Colors.white : const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: n.unread
              ? n.color.withValues(alpha: 0.35)
              : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: n.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(n.icon, size: 18, color: n.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        style: TextStyle(
                          fontWeight:
                              n.unread ? FontWeight.bold : FontWeight.w600,
                          fontSize: 13,
                          color: n.unread ? n.color : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (n.unread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: n.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  n.body,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                if (n.amountLabel != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    n.amountLabel!,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: n.color,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(LucideIcons.clock, size: 11, color: n.color),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        n.time,
                        style: TextStyle(fontSize: 10, color: n.color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ParentNotificationItem {
  final String id;
  final _NotifFilter category;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final IconData icon;
  final Color color;
  final String? amountLabel;

  const _ParentNotificationItem({
    required this.id,
    required this.category,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    required this.icon,
    required this.color,
    this.amountLabel,
  });
}
