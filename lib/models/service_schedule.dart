class NamedSlot {
  final String time;
  final String end;
  final String label;
  final int durationMinutes;
  final int sortOrder;

  const NamedSlot({
    required this.time,
    this.end = '',
    this.label = '',
    this.durationMinutes = 0,
    this.sortOrder = 0,
  });

  factory NamedSlot.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const NamedSlot(time: '');
    return NamedSlot(
      time: json['time']?.toString().trim() ?? '',
      end: json['end']?.toString().trim() ?? '',
      label: json['label']?.toString().trim() ?? '',
      durationMinutes: (json['durationMinutes'] is num)
          ? (json['durationMinutes'] as num).toInt()
          : 0,
      sortOrder:
          (json['sortOrder'] is num) ? (json['sortOrder'] as num).toInt() : 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'time': time,
        'end': end,
        'label': label,
        'durationMinutes': durationMinutes,
        'sortOrder': sortOrder,
      };

  NamedSlot copyWith({
    String? time,
    String? end,
    String? label,
    int? durationMinutes,
    int? sortOrder,
  }) {
    return NamedSlot(
      time: time ?? this.time,
      end: end ?? this.end,
      label: label ?? this.label,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class ServiceSchedule {
  final int startHour;
  final int endHour;
  final int slotMinutes;
  final List<int> workingDays;

  /// Catering / event day-parts (Morning, Evening, …). Empty = clinic clock slots.
  final List<NamedSlot> namedSlots;

  const ServiceSchedule({
    this.startHour = 9,
    this.endHour = 18,
    this.slotMinutes = 30,
    this.workingDays = const [1, 2, 3, 4, 5, 6],
    this.namedSlots = const [],
  });

  bool get hasMealWindows =>
      namedSlots.any((s) => s.time.trim().isNotEmpty && s.label.trim().isNotEmpty);

  /// Default catering windows used when enabling meal mode.
  static const List<NamedSlot> defaultCateringSlots = [
    NamedSlot(
      time: '09:00',
      end: '13:00',
      label: 'Morning',
      durationMinutes: 240,
      sortOrder: 0,
    ),
    NamedSlot(
      time: '17:00',
      end: '21:00',
      label: 'Evening',
      durationMinutes: 240,
      sortOrder: 1,
    ),
  ];

  factory ServiceSchedule.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ServiceSchedule();
    final rawSlots = json['namedSlots'];
    final slots = <NamedSlot>[];
    if (rawSlots is List) {
      for (var i = 0; i < rawSlots.length; i++) {
        final e = rawSlots[i];
        if (e is! Map) continue;
        final slot = NamedSlot.fromJson(Map<String, dynamic>.from(e));
        if (slot.time.trim().isEmpty) continue;
        slots.add(slot.sortOrder == 0 && i > 0
            ? slot.copyWith(sortOrder: i)
            : slot);
      }
    }
    return ServiceSchedule(
      startHour:
          (json['startHour'] is num) ? (json['startHour'] as num).toInt() : 9,
      endHour: (json['endHour'] is num) ? (json['endHour'] as num).toInt() : 18,
      slotMinutes: (json['slotMinutes'] is num)
          ? (json['slotMinutes'] as num).toInt()
          : 30,
      workingDays: (json['workingDays'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          const [1, 2, 3, 4, 5, 6],
      namedSlots: slots,
    );
  }

  Map<String, dynamic> toJson() => {
        'startHour': startHour,
        'endHour': endHour,
        'slotMinutes': slotMinutes,
        'workingDays': workingDays,
        'namedSlots': namedSlots.map((s) => s.toJson()).toList(),
      };

  ServiceSchedule copyWith({
    int? startHour,
    int? endHour,
    int? slotMinutes,
    List<int>? workingDays,
    List<NamedSlot>? namedSlots,
  }) {
    return ServiceSchedule(
      startHour: startHour ?? this.startHour,
      endHour: endHour ?? this.endHour,
      slotMinutes: slotMinutes ?? this.slotMinutes,
      workingDays: workingDays ?? this.workingDays,
      namedSlots: namedSlots ?? this.namedSlots,
    );
  }

  /// Resolve a clock time to its meal-window label when present.
  String labelForTime(String time) {
    final t = time.trim();
    if (t.isEmpty) return '';
    for (final s in namedSlots) {
      if (s.time.trim() == t) return s.label.trim();
    }
    return '';
  }
}

class TimeSlot {
  final String time;
  final bool available;

  const TimeSlot({required this.time, required this.available});

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      time: json['time']?.toString() ?? '',
      available: json['available'] as bool? ?? false,
    );
  }
}
