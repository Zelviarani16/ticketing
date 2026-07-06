import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/widgets/common_widgets.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/ticket_detail_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/create_ticket_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';

// ============================================================
// TICKET LIST PAGE - Flat Divider Style with Dark Mode
// ============================================================
class TicketListPage extends ConsumerStatefulWidget {
  final String? filterStatus;
  const TicketListPage({super.key, this.filterStatus});

  @override
  ConsumerState<TicketListPage> createState() => _TicketListPageState();
}

class _TicketListPageState extends ConsumerState<TicketListPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  final List<String?> _tabs = [null, 'open', 'in_progress', 'closed'];
  final List<String> _tabLabels = ['Semua', 'Open', 'Proses', 'Selesai'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Auto-refresh when app comes back to foreground (user returns to this page)
    if (state == AppLifecycleState.resumed) {
      ref.read(ticketNotifierProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketState = ref.watch(ticketNotifierProvider);
    final role = ref.watch(authProvider).user?.role ?? 'user';
    final isAdminOrHelpdesk = role == 'admin' || role == 'helpdesk';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.bgOffWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: Text(
          isAdminOrHelpdesk ? 'Semua tiket' : 'Tiket saya',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => ref.read(ticketNotifierProvider.notifier).refresh(),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          indicatorWeight: 2,
          tabs: _tabLabels.map((l) => Tab(text: l)).toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: _tabs.map((status) {
          return ticketState.when(
            loading: () => const LoadingWidget(),
            error: (e, _) => CustomErrorWidget(
              message: e.toString(),
              onRetry: () => ref.read(ticketNotifierProvider.notifier).refresh(),
            ),
            data: (tickets) {
              final filtered = status == null
                  ? tickets
                  : tickets.where((t) => t.status == status).toList();

              if (filtered.isEmpty) {
                return _EmptyState(isDark: isDark);
              }

              return RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: () async =>
                    ref.read(ticketNotifierProvider.notifier).refresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final ticket = filtered[index];
                    return _TicketListItem(
                      ticket: ticket,
                      isDark: isDark,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TicketDetailPage(ticketId: ticket.id),
                        ),
                      ).then((_) {
                        ref.read(ticketNotifierProvider.notifier).refresh();
                      }),
                    );
                  },
                ),
              );
            },
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateTicketPage()),
        ).then((_) => ref.read(ticketNotifierProvider.notifier).refresh()),
        backgroundColor: AppTheme.primary,
        elevation: 2,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

// ============================================================
// TICKET LIST ITEM - Flat divider style
// ============================================================
class _TicketListItem extends StatelessWidget {
  final dynamic ticket;
  final bool isDark;
  final VoidCallback onTap;

  const _TicketListItem({
    required this.ticket,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final dividerColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: cardBg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      ticket.category,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textMuted),
                    ),
                    const Spacer(),
                    _StatusBadge(status: ticket.status, isDark: isDark),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  ticket.title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  ticket.description,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: textMuted, height: 1.4),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _PriorityBadge(priority: ticket.priority, isDark: isDark),
                    const Spacer(),
                    Text(
                      '${ticket.createdAt.day}/${ticket.createdAt.month}/${ticket.createdAt.year}',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w400, color: textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: dividerColor, indent: 16, endIndent: 16),
      ],
    );
  }
}

// ============================================================
// STATUS BADGE
// ============================================================
class _StatusBadge extends StatelessWidget {
  final String status;
  final bool isDark;

  const _StatusBadge({required this.status, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getStatusColor(status);
    final label = status.replaceAll('_', ' ').toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color.computeLuminance() > 0.5 ? AppTheme.textPrimary : Colors.white,
        ),
      ),
    );
  }
}

// ============================================================
// PRIORITY BADGE
// ============================================================
class _PriorityBadge extends StatelessWidget {
  final String priority;
  final bool isDark;

  const _PriorityBadge({required this.priority, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getPriorityColor(priority);
    final bg = AppTheme.getPriorityBgColor(priority);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
      child: Text(
        priority.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }
}

// ============================================================
// EMPTY STATE
// ============================================================
class _EmptyState extends StatelessWidget {
  final bool isDark;

  _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 56, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted),
          const SizedBox(height: 16),
          Text(
            'Tidak ada tiket',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? AppTheme.darkText : AppTheme.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Belum ada tiket di kategori ini',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted),
          ),
        ],
      ),
    );
  }
}
