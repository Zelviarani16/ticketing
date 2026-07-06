import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/widgets/common_widgets.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/models/ticket_history_model.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';

// ============================================================
// TICKET TRACKING PAGE - Detail Timeline per Step
// ============================================================
class TicketTrackingPage extends ConsumerWidget {
  final String ticketId;

  const TicketTrackingPage({super.key, required this.ticketId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ticketAsync = ref.watch(ticketDetailProvider(ticketId));
    final trackingAsync = ref.watch(ticketTrackingDataProvider(ticketId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.bgOffWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text(
          'Tracking Tiket',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.invalidate(ticketDetailProvider(ticketId));
              ref.invalidate(ticketTrackingDataProvider(ticketId));
            },
          ),
        ],
      ),
      body: ticketAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => CustomErrorWidget(message: e.toString()),
        data: (ticket) => trackingAsync.when(
          loading: () => const LoadingWidget(),
          error: (e, _) => CustomErrorWidget(message: e.toString()),
          data: (trackingData) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ticket Info Header
                _TicketInfoHeader(ticket: ticket, isDark: isDark),
                const SizedBox(height: 20),

                // Step-by-step Tracking
                _StepTracking(ticket: ticket, trackingData: trackingData, isDark: isDark),
                const SizedBox(height: 24),

                // Timeline History - Real data from Laravel
                _TimelineSection(trackingData: trackingData, isDark: isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// TICKET INFO HEADER
// ============================================================
class _TicketInfoHeader extends StatelessWidget {
  final TicketModel ticket;
  final bool isDark;

  const _TicketInfoHeader({required this.ticket, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  ticket.category,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              const Spacer(),
              _StatusBadge(status: ticket.status, isDark: isDark),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            ticket.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            ticket.description,
            style: TextStyle(
              fontSize: 13,
              color: textMuted,
              height: 1.4,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Divider(color: borderColor, height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              _InfoChip(
                icon: Icons.flag_outlined,
                label: ticket.priority.toUpperCase(),
                color: AppTheme.getPriorityColor(ticket.priority),
                isDark: isDark,
              ),
              const SizedBox(width: 12),
              _InfoChip(
                icon: Icons.calendar_today_outlined,
                label: _formatDate(ticket.createdAt),
                color: textMuted,
                isDark: isDark,
              ),
            ],
          ),
          if (ticket.assigneeName != null) ...[
            const SizedBox(height: 12),
            _InfoChip(
              icon: Icons.person_outline,
              label: 'Assigned: ${ticket.assigneeName}',
              color: AppTheme.secondary,
              isDark: isDark,
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}

// ============================================================
// STEP-BY-STEP TRACKING - Real data
// ============================================================
class _StepTracking extends StatelessWidget {
  final TicketModel ticket;
  final TrackingData trackingData;
  final bool isDark;

  const _StepTracking({
    required this.ticket,
    required this.trackingData,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;

    final steps = [
      {'status': 'open', 'label': 'Dibuat', 'desc': 'Tiket dibuat'},
      {'status': 'in_progress', 'label': 'Diproses', 'desc': 'Sedang dikerjakan'},
      {'status': 'resolved', 'label': 'Selesai', 'desc': 'Masalah diselesaikan'},
      {'status': 'closed', 'label': 'Ditutup', 'desc': 'Tiket ditutup'},
    ];

    final statusOrder = ['open', 'in_progress', 'resolved', 'closed'];
    final currentIdx = statusOrder.indexOf(ticket.status);

    // Get real step data from history
    final stepData = _getStepData(trackingData.history, currentIdx);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.linear_scale, size: 20, color: AppTheme.primary),
              const SizedBox(width: 8),
              Text(
                'Progress Tiket',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Step indicators
          Row(
            children: steps.asMap().entries.map((e) {
              final i = e.key;
              final step = e.value;
              final done = i <= currentIdx;
              final isCurrent = i == currentIdx;
              final color = AppTheme.getStatusColor(step['status'] as String);
              final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: isCurrent ? 32 : 28,
                            height: isCurrent ? 32 : 28,
                            decoration: BoxDecoration(
                              color: done ? color : surfaceVariant,
                              shape: BoxShape.circle,
                              border: isCurrent
                                  ? Border.all(color: color, width: 3)
                                  : null,
                              boxShadow: isCurrent
                                  ? [BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 8, spreadRadius: 2)]
                                  : null,
                            ),
                            child: Center(
                              child: done
                                  ? Icon(
                                      i < currentIdx ? Icons.check : Icons.radio_button_checked,
                                      size: isCurrent ? 18 : 14,
                                      color: Colors.white,
                                    )
                                  : Text(
                                      '${i + 1}',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white54 : Colors.grey),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            step['label'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                              color: done ? color : (isDark ? Colors.white54 : Colors.grey),
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            color: i < currentIdx ? color : borderColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 20),
          Divider(color: borderColor),
          const SizedBox(height: 16),

          // Step details with REAL data
          ...steps.asMap().entries.map((e) {
            final i = e.key;
            final step = e.value;
            final isDone = i <= currentIdx;
            final isCurrent = i == currentIdx;
            final color = AppTheme.getStatusColor(step['status'] as String);
            final data = stepData[i];

            return _StepDetail(
              step: step,
              index: i,
              isDone: isDone,
              isCurrent: isCurrent,
              isFuture: i > currentIdx,
              color: color,
              historyData: data,
              isDark: isDark,
            );
          }),
        ],
      ),
    );
  }

  List<TicketHistoryModel?> _getStepData(List<TicketHistoryModel> history, int currentIdx) {
    final result = <TicketHistoryModel?>[];

    for (int i = 0; i < 4; i++) {
      if (i > currentIdx) {
        result.add(null); // Future step
      } else {
        // Find history entry for this step
        final status = ['open', 'in_progress', 'resolved', 'closed'][i];
        final entry = history.where((h) => h.toStatus == status).toList();
        result.add(entry.isNotEmpty ? entry.first : null);
      }
    }

    return result;
  }
}

class _StepDetail extends StatelessWidget {
  final Map<String, dynamic> step;
  final int index;
  final bool isDone;
  final bool isCurrent;
  final bool isFuture;
  final Color color;
  final TicketHistoryModel? historyData;
  final bool isDark;

  const _StepDetail({
    required this.step,
    required this.index,
    required this.isDone,
    required this.isCurrent,
    required this.isFuture,
    required this.color,
    this.historyData,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    return Container(
      margin: EdgeInsets.only(bottom: index < 3 ? 12 : 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCurrent
            ? color.withValues(alpha: 0.08)
            : isFuture
                ? surfaceVariant.withValues(alpha: 0.2)
                : surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrent
              ? color.withValues(alpha: 0.4)
              : isFuture
                  ? borderColor.withValues(alpha: 0.3)
                  : borderColor.withValues(alpha: 0.5),
          width: isCurrent ? 1.5 : 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: isDone ? color : surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: isDone
                      ? Icon(
                          isFuture ? Icons.radio_button_unchecked : Icons.check,
                          size: 14,
                          color: Colors.white,
                        )
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: textMuted,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step['label'] as String,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDone ? color : textMuted,
                      ),
                    ),
                    Text(
                      step['desc'] as String,
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],
                ),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                    'SAAT INI',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              if (isFuture)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: surfaceVariant, borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    'MENUNGGU',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: textMuted),
                  ),
                ),
            ],
          ),

          // Show REAL data if available
          if (historyData != null) ...[
            const SizedBox(height: 12),
            Divider(color: borderColor.withValues(alpha: 0.5), height: 1),
            const SizedBox(height: 12),

            // User info
            Row(
              children: [
                Icon(Icons.person_outline, size: 14, color: textMuted),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    historyData!.userName ?? 'Unknown',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary),
                  ),
                ),
                if (historyData!.role != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      historyData!.role!.toUpperCase(),
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: color),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),

            // Timestamp
            Row(
              children: [
                Icon(Icons.access_time, size: 14, color: textMuted),
                const SizedBox(width: 6),
                Text(
                  _formatDateTime(historyData!.createdAt),
                  style: TextStyle(fontSize: 12, color: textPrimary),
                ),
              ],
            ),

            // Comment/Note
            if (historyData!.comment != null && historyData!.comment!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor, width: 0.5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.note_outlined, size: 14, color: textMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        historyData!.comment!,
                        style: TextStyle(fontSize: 12, color: textPrimary, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else if (isDone) ...[
            // Done but no real data
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.info_outline, size: 14, color: textMuted),
                const SizedBox(width: 6),
                Text(
                  'Status berubah',
                  style: TextStyle(fontSize: 11, color: textMuted, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ] else ...[
            // Future step
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.hourglass_empty, size: 14, color: textMuted.withValues(alpha: 0.5)),
                const SizedBox(width: 6),
                Text(
                  'Belum mencapai tahap ini',
                  style: TextStyle(fontSize: 11, color: textMuted.withValues(alpha: 0.5), fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDateTime(DateTime d) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute';
  }
}

// ============================================================
// TIMELINE SECTION - Real data dari Laravel
// ============================================================
class _TimelineSection extends StatelessWidget {
  final TrackingData trackingData;
  final bool isDark;

  const _TimelineSection({required this.trackingData, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    final events = trackingData.allEvents;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 20, color: AppTheme.secondary),
              const SizedBox(width: 8),
              Text(
                'Riwayat Lengkap',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: textPrimary),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: surfaceVariant, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  '${events.length} event',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: textMuted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (events.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.timeline, size: 40, color: textMuted.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada riwayat perubahan',
                      style: TextStyle(fontSize: 13, color: textMuted),
                    ),
                  ],
                ),
              ),
            )
          else
            ...events.asMap().entries.map((e) {
              final entry = e.value;
              final isFirst = e.key == 0;
              final isLast = e.key == events.length - 1;
              return _TimelineEntry(
                event: entry,
                isFirst: isFirst,
                isLast: isLast,
                isDark: isDark,
              );
            }),
        ],
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  final TrackingEvent event;
  final bool isFirst;
  final bool isLast;
  final bool isDark;

  const _TimelineEntry({
    required this.event,
    required this.isFirst,
    required this.isLast,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    // Determine color and icon based on event type
    Color color;
    IconData icon;
    String title;
    String? subtitle;

    if (event.type == TrackingEventType.history) {
      final history = event.data as TicketHistoryModel;
      color = AppTheme.getStatusColor(history.toStatus ?? 'open');
      icon = history.fromStatus == null ? Icons.add_circle_outline : Icons.swap_horiz;
      title = history.fromStatus == null ? 'Tiket Dibuat' : 'Status Diubah';
      subtitle = history.fromStatus != null
          ? '${history.fromStatusLabel} → ${history.toStatusLabel}'
          : null;
    } else {
      color = AppTheme.secondary;
      icon = Icons.comment_outlined;
      title = 'Komentar Baru';
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline line & dot
          SizedBox(
            width: 36,
            child: Column(
              children: [
                if (!isFirst)
                  Container(width: 2, height: 10, color: borderColor),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: cardBg, width: 2),
                  ),
                ),
                if (!isLast)
                  Expanded(child: Container(width: 2, color: borderColor)),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Event type
                  Row(
                    children: [
                      Icon(icon, size: 16, color: color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
                        ),
                      ),
                    ],
                  ),

                  // Status change subtitle
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 11, color: textMuted),
                    ),
                  ],

                  const SizedBox(height: 10),

                  // User info
                  Row(
                    children: [
                      Icon(Icons.person_outline, size: 13, color: textMuted),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          event.userName,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textPrimary),
                        ),
                      ),
                      if (event.role != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            event.role!.toUpperCase(),
                            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: color),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Timestamp
                  Row(
                    children: [
                      Icon(Icons.access_time, size: 13, color: textMuted),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(event.timestamp),
                        style: TextStyle(fontSize: 11, color: textMuted),
                      ),
                    ],
                  ),

                  // Comment content
                  if (event.type == TrackingEventType.comment) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        (event.data as TicketCommentModel).content,
                        style: TextStyle(fontSize: 12, color: textPrimary, height: 1.4),
                      ),
                    ),
                  ],

                  // History comment/note
                  if (event.type == TrackingEventType.history &&
                      (event.data as TicketHistoryModel).comment != null &&
                      (event.data as TicketHistoryModel).comment!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        (event.data as TicketHistoryModel).comment!,
                        style: TextStyle(fontSize: 12, color: textPrimary, height: 1.4),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime d) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute';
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
      ),
    );
  }
}
