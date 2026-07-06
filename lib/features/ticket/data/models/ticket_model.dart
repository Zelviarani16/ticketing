class TicketModel {
  final String id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String category;
  final String createdBy;
  final String? assignedTo;
  final String? assigneeName;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TicketComment> comments;
  final List<String> attachments;
  final List<TicketHistory> history;

  TicketModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.category,
    required this.createdBy,
    this.assignedTo,
    required this.createdAt,
    required this.updatedAt,
    this.comments = const [],
    this.attachments = const [],
    this.assigneeName,
    this.history = const [],
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    final assignee = json['assignee'] as Map<String, dynamic>?;
    return TicketModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'open',
      priority: json['priority'] ?? 'medium',
      category: json['category'] ?? '',
      createdBy: json['user_id']?.toString() ?? '',
      assignedTo: json['assigned_to']?.toString(),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] ?? '') ?? DateTime.now(),
      comments:
          (json['comments'] as List?)
              ?.map((e) => TicketComment.fromJson(e))
              .toList() ??
          [],
      attachments: List<String>.from(json['attachments'] ?? []),
      assigneeName: assignee?['name'],
      history:
          (json['history'] as List?)
              ?.map((e) => TicketHistory.fromJson(e))
              .toList() ??
          [],
    );
  }
} // ← tutup TicketModel

class TicketComment {
  final String id;
  final String content;
  final String authorName;
  final String authorRole;
  final DateTime createdAt;

  TicketComment({
    required this.id,
    required this.content,
    required this.authorName,
    required this.authorRole,
    required this.createdAt,
  });

  factory TicketComment.fromJson(Map<String, dynamic> json) {
    final author = json['author'] as Map<String, dynamic>?;
    return TicketComment(
      id: json['id']?.toString() ?? '',
      content: json['content'] ?? '',
      authorName: author?['name'] ?? 'User',
      authorRole: author?['role'] ?? 'user',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
} // ← tutup TicketComment

/// Model untuk tracking history perubahan status tiket
class TicketHistory {
  final String id;
  final String? fromStatus;
  final String toStatus;
  final String changedByName;
  final String changedByRole;
  final String? notes;
  final DateTime createdAt;

  TicketHistory({
    required this.id,
    this.fromStatus,
    required this.toStatus,
    required this.changedByName,
    required this.changedByRole,
    this.notes,
    required this.createdAt,
  });

  factory TicketHistory.fromJson(Map<String, dynamic> json) {
    final changedBy = json['changed_by'] as Map<String, dynamic>?;
    return TicketHistory(
      id: json['id']?.toString() ?? '',
      fromStatus: json['from_status'],
      toStatus: json['to_status'] ?? '',
      changedByName: changedBy?['name'] ?? 'System',
      changedByRole: changedBy?['role'] ?? 'system',
      notes: json['notes'],
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
} // ← tutup TicketHistory

class TicketStatsModel {
  // 3 statuses: open, in_progress, closed
  final int total;
  final int open;
  final int inProgress;
  final int closed;

  TicketStatsModel({
    required this.total,
    required this.open,
    required this.inProgress,
    required this.closed,
  });
} // ← tutup TicketStatsModel
