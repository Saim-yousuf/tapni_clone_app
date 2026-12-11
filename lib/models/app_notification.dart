class AppNotification {
  final String id;
  final String type;
  final String action;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.type,
    required this.action,
    required this.title,
    required this.body,
    required this.data,
    required this.createdAt,
    required this.isRead,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return AppNotification(
      id: json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      action: json['action']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      data: data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{},
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }

  AppNotification copyWith({bool? isRead}) => AppNotification(
    id: id,
    type: type,
    action: action,
    title: title,
    body: body,
    data: data,
    createdAt: createdAt,
    isRead: isRead ?? this.isRead,
  );

  String value(String key) => data[key]?.toString() ?? '';

  Map<String, dynamic> get routeData => {
    ...data,
    'type': type,
    'action': action,
  };
}
