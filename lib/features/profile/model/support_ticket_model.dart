class SupportTicketModel {
  final String id;
  final String ticketNumber;
  final String category;
  final String subject;
  final String status;
  final String priority;
  final String? createdAt;

  const SupportTicketModel({
    this.id = '',
    this.ticketNumber = '',
    this.category = '',
    this.subject = '',
    this.status = 'OPEN',
    this.priority = 'NORMAL',
    this.createdAt,
  });

  String get formattedStatus {
    final v = status.trim();
    if (v.isEmpty) return 'Submitted';
    if (v.toUpperCase() == 'OPEN') return 'Open';
    return '${v[0].toUpperCase()}${v.substring(1).toLowerCase()}';
  }

  factory SupportTicketModel.fromJson(Map<String, dynamic> json) {
    return SupportTicketModel(
      id: (json['id'] ?? '').toString(),
      ticketNumber: (json['ticket_number'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      status: (json['status'] ?? 'OPEN').toString(),
      priority: (json['priority'] ?? 'NORMAL').toString(),
      createdAt: json['created_at']?.toString(),
    );
  }
}
