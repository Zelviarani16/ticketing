import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/widgets/common_widgets.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/ticket_detail_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';

// ============================================================
// HELPDESK TICKET LIST PAGE - 3 Statuses: open, in_progress, closed
// ============================================================
class HelpdeskTicketListPage extends ConsumerStatefulWidget {
  final String? filterStatus;

  const HelpdeskTicketListPage({super.key, this.filterStatus});

  @override
  ConsumerState<HelpdeskTicketListPage> createState() => _HelpdeskTicketListPageState();
}

class _HelpdeskTicketListPageState extends ConsumerState<HelpdeskTicketListPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;

  // 3 statuses: open, in_progress, closed
  static const _tabs = <String?>[null, 'open', 'in_progress', 'closed'];
  static const _tabLabels = ['Semua', 'Open', 'Proses', 'Ditutup'];

  @override
  void initState() {
    super.initState();
    final initialIndex = widget.filterStatus == null
        ? 0
        : _tabs.indexOf(widget.filterStatus).clamp(0, _tabs.length - 1);
    _tabController = TabController(length: _tabs.length, vsync: this, initialIndex: initialIndex);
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
    // Auto-refresh when app comes back to foreground
    if (state == AppLifecycleState.resumed) {
      ref.read(helpdeskTicketNotifierProvider.notifier).refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketState = ref.watch(helpdeskTicketNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.bgOffWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text(
          'Tiket ditugaskan',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => ref.read(helpdeskTicketNotifierProvider.notifier).refresh(),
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
              onRetry: () => ref.read(helpdeskTicketNotifierProvider.notifier).refresh(),
            ),
            data: (tickets) {
              final filtered = status == null
                  ? tickets
                  : tickets.where((t) => t.status == status).toList();

              if (filtered.isEmpty) {
                return _EmptyState(isDark: isDark, message: status == null ? 'Belum ada tiket yang ditugaskan ke Anda' : 'Tidak ada tiket dengan status ini');
              }

              return RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: () async => ref.read(helpdeskTicketNotifierProvider.notifier).refresh(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final ticket = filtered[index];
                    return _HelpdeskTicketListItem(
                      ticket: ticket,
                      isDark: isDark,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => TicketDetailPage(ticketId: ticket.id)),
                      ).then((_) {
                        ref.read(helpdeskTicketNotifierProvider.notifier).refresh();
                        ref.invalidate(helpdeskStatsProvider);
                      }),
                    );
                  },
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

// ============================================================
// HELPDESK TICKET LIST ITEM
// ============================================================
class _HelpdeskTicketListItem extends StatelessWidget {
  final TicketModel ticket;
  final bool isDark;
  final VoidCallback onTap;

  const _HelpdeskTicketListItem({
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
                    Text(ticket.category, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textMuted)),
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

class _StatusBadge extends StatelessWidget {
  final String status;
  final bool isDark;
  const _StatusBadge({required this.status, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.getStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
      child: Text(
        status.replaceAll('_', ' ').toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color.computeLuminance() > 0.5 ? AppTheme.textPrimary : Colors.white,
        ),
      ),
    );
  }
}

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
      child: Text(priority.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool isDark;
  final String message;
  const _EmptyState({required this.isDark, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 56, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted),
          const SizedBox(height: 16),
          Text('Tidak ada tiket', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? AppTheme.darkText : AppTheme.textPrimary)),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(fontSize: 13, color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
