// ============================================================
// TICKET HISTORY MODEL - Detail perubahan status tiket
// ============================================================
class TicketHistoryModel {
  final String id;
  final String ticketId;
  final String? userId;
  final String? userName;
  final String? role;
  final String? fromStatus;
  final String? toStatus;
  final String? comment;
  final DateTime createdAt;

  TicketHistoryModel({
    required this.id,
    required this.ticketId,
    this.userId,
    this.userName,
    this.role,
    this.fromStatus,
    this.toStatus,
    this.comment,
    required this.createdAt,
  });

  factory TicketHistoryModel.fromJson(Map<String, dynamic> json) {
    return TicketHistoryModel(
      id: json['id']?.toString() ?? '',
      ticketId: json['ticket_id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      userName: json['user_name']?.toString() ?? json['userName']?.toString(),
      role: json['role']?.toString(),
      fromStatus: json['from_status']?.toString() ?? json['fromStatus']?.toString(),
      toStatus: json['to_status']?.toString() ?? json['toStatus']?.toString(),
      comment: json['comment']?.toString() ?? json['note']?.toString(),
      createdAt: DateTime.tryParse(json['created_at'] ?? json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'user_id': userId,
      'user_name': userName,
      'role': role,
      'from_status': fromStatus,
      'to_status': toStatus,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Helper untuk get display label status
  String get toStatusLabel {
    switch (toStatus) {
      case 'open': return 'Dibuat';
      case 'in_progress': return 'Diproses';
      case 'resolved': return 'Selesai';
      case 'closed': return 'Ditutup';
      default: return toStatus?.replaceAll('_', ' ').toUpperCase() ?? '';
    }
  }

  String get fromStatusLabel {
    switch (fromStatus) {
      case 'open': return 'Dibuat';
      case 'in_progress': return 'Diproses';
      case 'resolved': return 'Selesai';
      case 'closed': return 'Ditutup';
      default: return fromStatus?.replaceAll('_', ' ').toUpperCase() ?? '';
    }
  }

  // Helper untuk get icon berdasarkan type
  String get eventType {
    if (fromStatus == null && toStatus == 'open') return 'created';
    if (comment != null && comment!.isNotEmpty) return 'comment';
    if (fromStatus != null && toStatus != null) return 'status_change';
    return 'other';
  }
}

// ============================================================
// TICKET COMMENT MODEL - Untuk comment di tracking
// ============================================================
class TicketCommentModel {
  final String id;
  final String ticketId;
  final String userId;
  final String userName;
  final String? role;
  final String content;
  final DateTime createdAt;

  TicketCommentModel({
    required this.id,
    required this.ticketId,
    required this.userId,
    required this.userName,
    this.role,
    required this.content,
    required this.createdAt,
  });

  factory TicketCommentModel.fromJson(Map<String, dynamic> json) {
    return TicketCommentModel(
      id: json['id']?.toString() ?? '',
      ticketId: json['ticket_id']?.toString() ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? json['userName']?.toString() ?? 'Unknown',
      role: json['role']?.toString(),
      content: json['content']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'user_id': userId,
      'user_name': userName,
      'role': role,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
