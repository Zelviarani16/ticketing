import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/widgets/common_widgets.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/providers/auth_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/data/repositories/ticket_repository.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/notification/presentation/providers/notification_provider.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/pages/ticket_tracking_page.dart';

// ============================================================
// NOTIFICATION DETAIL PAGE - Mirip TicketDetailPage
// ============================================================
class NotificationDetailPage extends ConsumerStatefulWidget {
  final String ticketId;
  final String? notificationId;

  const NotificationDetailPage({
    super.key,
    required this.ticketId,
    this.notificationId,
  });

  @override
  ConsumerState<NotificationDetailPage> createState() => _NotificationDetailPageState();
}

class _NotificationDetailPageState extends ConsumerState<NotificationDetailPage> with WidgetsBindingObserver {
  final _commentController = TextEditingController();
  String? _selectedAssignee;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Mark notification as read when opening
    if (widget.notificationId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(notificationProvider.notifier).markAsRead(widget.notificationId!);
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _commentController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.invalidate(ticketDetailProvider(widget.ticketId));
    }
  }

  Future<void> _sendComment(String role, String name) async {
    if (_commentController.text.trim().isEmpty) return;
    final content = _commentController.text.trim();
    _commentController.clear();
    final token = ref.read(tokenProvider);
    await TicketRepository().addComment(
      ticketId: widget.ticketId,
      content: content,
      token: token,
    );
    ref.invalidate(ticketDetailProvider(widget.ticketId));
    ref.read(notificationProvider.notifier).refresh();
  }

  Future<void> _assignTicket() async {
    if (_selectedAssignee == null) return;
    setState(() => _isSaving = true);
    try {
      await ref.read(adminTicketActionsProvider.notifier).assignTicket(
        ticketId: widget.ticketId,
        helpdeskId: _selectedAssignee!,
      );
      ref.invalidate(ticketDetailProvider(widget.ticketId));
      ref.invalidate(ticketStatsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tiket berhasil diassign')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _finishTicket() async {
    setState(() => _isSaving = true);
    try {
      await ref.read(helpdeskTicketNotifierProvider.notifier).finishTicket(widget.ticketId);
      ref.invalidate(ticketDetailProvider(widget.ticketId));
      ref.invalidate(ticketStatsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tiket berhasil diselesaikan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticketAsync = ref.watch(ticketDetailProvider(widget.ticketId));
    final authState = ref.watch(authProvider);
    final role = authState.user?.role ?? 'user';
    final currentUserId = authState.user?.id ?? '';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.bgOffWhite,
      appBar: AppBar(
        backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.primary,
        title: const Text(
          'Detail tiket',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ticketAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => CustomErrorWidget(message: e.toString()),
        data: (ticket) {
          final isAssignedToMe = ticket.assignedTo == currentUserId;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info section
                _InfoSection(ticket: ticket, isDark: isDark),
                const SizedBox(height: 20),

                // Tracking
                _TrackingSection(ticket: ticket, isDark: isDark),
                const SizedBox(height: 20),

                // Admin panel - assign helpdesk (only if status = open)
                if (role == 'admin' && ticket.status == 'open') ...[
                  _AdminAssignSection(
                    selectedAssignee: _selectedAssignee,
                    ticket: ticket,
                    isSaving: _isSaving,
                    isDark: isDark,
                    onAssigneeChanged: (v) => setState(() => _selectedAssignee = v),
                    onAssign: _assignTicket,
                  ),
                  const SizedBox(height: 20),
                ],

                // Admin panel - show assignee info (if already assigned)
                if (role == 'admin' && ticket.status != 'open' && ticket.assignedTo != null) ...[
                  _AdminInfoSection(ticket: ticket, isDark: isDark),
                  const SizedBox(height: 20),
                ],

                // Helpdesk panel - Finish button (only if status = in_progress & assigned to me)
                if (role == 'helpdesk' && ticket.status == 'in_progress' && isAssignedToMe) ...[
                  _HelpdeskFinishSection(
                    isSaving: _isSaving,
                    isDark: isDark,
                    onFinish: _finishTicket,
                  ),
                  const SizedBox(height: 20),
                ],

                // Comments
                _SectionHeader(title: 'Komentar', count: ticket.comments.length, isDark: isDark),
                const SizedBox(height: 12),
                _CommentsSection(
                  comments: ticket.comments,
                  role: role,
                  authName: authState.user?.name ?? 'User',
                  onSendComment: () => _sendComment(role, authState.user?.name ?? 'User'),
                  commentController: _commentController,
                  isDark: isDark,
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// INFO SECTION
// ============================================================
class _InfoSection extends StatelessWidget {
  final dynamic ticket;
  final bool isDark;

  const _InfoSection({required this.ticket, required this.isDark});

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
              Text(ticket.category, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textMuted)),
              const Spacer(),
              _StatusBadge(status: ticket.status, isDark: isDark),
            ],
          ),
          const SizedBox(height: 12),
          Text(ticket.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textPrimary)),
          const SizedBox(height: 10),
          Text(ticket.description, style: TextStyle(fontSize: 14, color: textMuted, height: 1.5)),
          const SizedBox(height: 16),
          Divider(color: borderColor),
          const SizedBox(height: 12),
          Row(
            children: [
              _PriorityBadge(priority: ticket.priority, isDark: isDark),
              const SizedBox(width: 12),
              Text('Dibuat: ${ticket.createdAt.day}/${ticket.createdAt.month}/${ticket.createdAt.year}',
                  style: TextStyle(fontSize: 12, color: textMuted)),
            ],
          ),
          if (ticket.assignedTo != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.person_outline, size: 16, color: textMuted),
                const SizedBox(width: 6),
                Text('Ditugaskan ke: ${ticket.assigneeName ?? 'Helpdesk'}', style: TextStyle(fontSize: 12, color: textMuted)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================
// TRACKING SECTION
// ============================================================
class _TrackingSection extends StatelessWidget {
  final dynamic ticket;
  final bool isDark;

  const _TrackingSection({required this.ticket, required this.isDark});

  void _navigateToTracking(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketTrackingPage(ticketId: ticket.id),
      ),
    );
  }

  String _formatDateTime(DateTime d) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hour:$minute';
  }

  String _getStatusLabel(String? status) {
    switch (status) {
      case 'open': return 'Dibuat';
      case 'in_progress': return 'Diproses';
      case 'closed': return 'Ditutup';
      default: return status?.replaceAll('_', ' ').toUpperCase() ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    // 3 steps: open -> in_progress -> closed
    final steps = [
      {'status': 'open', 'label': 'Dibuat'},
      {'status': 'in_progress', 'label': 'Diproses'},
      {'status': 'closed', 'label': 'Ditutup'},
    ];
    final order = ['open', 'in_progress', 'closed'];
    final currentIdx = order.indexOf(ticket.status);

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
              Text('Tracking tiket', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
              const Spacer(),
              _StatusBadge(status: ticket.status, isDark: isDark),
            ],
          ),
          const SizedBox(height: 16),

          // Progress steps
          Row(
            children: steps.asMap().entries.map((e) {
              final i = e.key;
              final step = e.value;
              final done = i <= currentIdx;
              final color = AppTheme.getStatusColor(step['status'] as String);

              return Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: done ? color : surfaceVariant,
                              shape: BoxShape.circle,
                            ),
                            child: done ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            step['label'] as String,
                            style: TextStyle(fontSize: 10, fontWeight: done ? FontWeight.w600 : FontWeight.w400, color: done ? color : textMuted),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    if (i < steps.length - 1)
                      Expanded(
                        child: Container(height: 2, color: i < currentIdx ? color : borderColor),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),

          // Current status info
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: surfaceVariant.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: textMuted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Status: ${_getStatusLabel(ticket.status)}',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.getStatusColor(ticket.status)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Tombol Lihat Detail Tracking
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _navigateToTracking(context),
              icon: const Icon(Icons.timeline, size: 18),
              label: const Text('Lihat Detail Tracking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ADMIN ASSIGN SECTION
// ============================================================
class _AdminAssignSection extends StatelessWidget {
  final String? selectedAssignee;
  final dynamic ticket;
  final bool isSaving;
  final bool isDark;
  final Function(String?) onAssigneeChanged;
  final VoidCallback onAssign;

  const _AdminAssignSection({
    required this.selectedAssignee,
    required this.ticket,
    required this.isSaving,
    required this.isDark,
    required this.onAssigneeChanged,
    required this.onAssign,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.secondary, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Assign ke Helpdesk', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
          const SizedBox(height: 12),
          Text('Pilih helpdesk untuk menangani tiket ini:', style: TextStyle(fontSize: 12, color: textMuted)),
          const SizedBox(height: 12),
          Consumer(
            builder: (context, ref, _) {
              final helpdeskAsync = ref.watch(helpdeskUsersProvider);
              return helpdeskAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (e, _) => Text('Gagal memuat helpdesk', style: TextStyle(color: AppTheme.danger, fontSize: 12)),
                data: (helpdesks) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: surfaceVariant, borderRadius: BorderRadius.circular(8)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedAssignee,
                      isExpanded: true,
                      hint: Text('Pilih helpdesk', style: TextStyle(color: textMuted)),
                      icon: Icon(Icons.keyboard_arrow_down, color: textMuted),
                      dropdownColor: cardBg,
                      style: TextStyle(fontSize: 14, color: textPrimary),
                      items: helpdesks.map((h) => DropdownMenuItem(
                        value: h['id'].toString(),
                        child: Text(h['name'].toString()),
                      )).toList(),
                      onChanged: onAssigneeChanged,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primary),
              onPressed: (isSaving || selectedAssignee == null) ? null : onAssign,
              child: isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Text('ASSIGN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ADMIN INFO SECTION (after assigned)
// ============================================================
class _AdminInfoSection extends StatelessWidget {
  final dynamic ticket;
  final bool isDark;

  const _AdminInfoSection({required this.ticket, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: surfaceVariant, width: 0.5),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle, color: AppTheme.success, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sudah diassign', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textPrimary)),
                Text('Helpdesk: ${ticket.assigneeName ?? 'Unknown'}', style: TextStyle(fontSize: 12, color: textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HELPDESK FINISH SECTION - TOMBOL SELESAIKAN TIKET
// ============================================================
class _HelpdeskFinishSection extends StatelessWidget {
  final bool isSaving;
  final bool isDark;
  final VoidCallback onFinish;

  const _HelpdeskFinishSection({
    required this.isSaving,
    required this.isDark,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.success, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tiket ini ditugaskan kepada Anda', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: textPrimary)),
          const SizedBox(height: 4),
          Text('Jika sudah selesai ditangani, klik tombol di bawah untuk menutup tiket.', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
              onPressed: isSaving ? null : onFinish,
              icon: isSaving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.check_circle, color: Colors.white),
              label: const Text('SELESAIKAN TIKET', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// COMMENTS SECTION
// ============================================================
class _CommentsSection extends StatelessWidget {
  final List comments;
  final String role;
  final String authName;
  final VoidCallback onSendComment;
  final TextEditingController commentController;
  final bool isDark;

  const _CommentsSection({
    required this.comments,
    required this.role,
    required this.authName,
    required this.onSendComment,
    required this.commentController,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (comments.isEmpty)
          _EmptyComments(isDark: isDark)
        else
          ...comments.map((c) => _CommentItem(comment: c, isDark: isDark)),
        const SizedBox(height: 16),
        _CommentInput(
          controller: commentController,
          onSend: onSendComment,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final bool isDark;

  const _SectionHeader({required this.title, required this.count, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    return Row(
      children: [
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: textPrimary)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: surfaceVariant, borderRadius: BorderRadius.circular(10)),
          child: Text(count.toString(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textMuted)),
        ),
      ],
    );
  }
}

class _EmptyComments extends StatelessWidget {
  final bool isDark;
  const _EmptyComments({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Center(child: Column(children: [
        Icon(Icons.chat_bubble_outline, size: 32, color: textMuted),
        const SizedBox(height: 8),
        Text('Belum ada komentar', style: TextStyle(fontSize: 13, color: textMuted)),
      ])),
    );
  }
}

class _CommentItem extends StatelessWidget {
  final dynamic comment;
  final bool isDark;

  const _CommentItem({required this.comment, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;
    final surfaceVariant = isDark ? AppTheme.darkSurfaceVariant : AppTheme.surfaceVariant;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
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
              CircleAvatar(
                radius: 14,
                backgroundColor: surfaceVariant,
                child: Text(comment.authorName.isNotEmpty ? comment.authorName[0].toUpperCase() : '?',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textPrimary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(comment.authorName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textPrimary)),
                    Text(comment.authorRole.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: textMuted)),
                  ],
                ),
              ),
              Text('${comment.createdAt.day}/${comment.createdAt.month}/${comment.createdAt.year}',
                  style: TextStyle(fontSize: 11, color: textMuted)),
            ],
          ),
          const SizedBox(height: 10),
          Text(comment.content, style: TextStyle(fontSize: 13, color: textPrimary, height: 1.4)),
        ],
      ),
    );
  }
}

class _CommentInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool isDark;

  const _CommentInput({required this.controller, required this.onSend, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? AppTheme.darkSurface : AppTheme.surface;
    final borderColor = isDark ? AppTheme.darkBorder : AppTheme.borderLight;
    final textPrimary = isDark ? AppTheme.darkText : AppTheme.textPrimary;
    final textMuted = isDark ? AppTheme.darkTextMuted : AppTheme.textMuted;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: 3,
              minLines: 1,
              style: TextStyle(fontSize: 14, color: textPrimary),
              decoration: InputDecoration(
                hintText: 'Tulis komentar...',
                hintStyle: TextStyle(color: textMuted),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.send, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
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
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color.computeLuminance() > 0.5 ? AppTheme.textPrimary : Colors.white),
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
      child: Text(priority.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
    );
  }
}
