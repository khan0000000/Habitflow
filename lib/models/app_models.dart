class UserProfile {
  final String name, email, createdAt;
  const UserProfile({required this.name, required this.email, required this.createdAt});
  Map<String, dynamic> toMap() => {'name': name, 'email': email, 'createdAt': createdAt};
  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
    name: m['name'] as String? ?? '', email: m['email'] as String? ?? '',
    createdAt: m['createdAt'] as String? ?? '',
  );
  UserProfile copyWith({String? name, String? email, String? createdAt}) => UserProfile(
    name: name ?? this.name, email: email ?? this.email, createdAt: createdAt ?? this.createdAt);
}

class Habit {
  final String id, userEmail, name, emoji, createdAt;
  final List<String> times;
  final bool remindersOn;
  const Habit({required this.id, required this.userEmail, required this.name,
    required this.emoji, required this.times, required this.remindersOn, required this.createdAt});
  List<String> get slots => times.isEmpty ? ['day'] : times;
  Map<String, dynamic> toMap() => {'id': id, 'userEmail': userEmail, 'name': name,
    'emoji': emoji, 'times': times, 'remindersOn': remindersOn, 'createdAt': createdAt};
  factory Habit.fromMap(Map<String, dynamic> m) => Habit(
    id: m['id'] as String? ?? '', userEmail: m['userEmail'] as String? ?? '',
    name: m['name'] as String? ?? '', emoji: m['emoji'] as String? ?? '•',
    times: List<String>.from(m['times'] as List? ?? const []),
    remindersOn: m['remindersOn'] as bool? ?? false, createdAt: m['createdAt'] as String? ?? '');
  Habit copyWith({String? name, String? emoji, List<String>? times, bool? remindersOn}) => Habit(
    id: id, userEmail: userEmail, name: name ?? this.name, emoji: emoji ?? this.emoji,
    times: times ?? this.times, remindersOn: remindersOn ?? this.remindersOn, createdAt: createdAt);
}

class HabitLog {
  final String habitId, date;
  final List<String> done;
  final int total;
  const HabitLog({required this.habitId, required this.date, required this.done, required this.total});
  Map<String, dynamic> toMap() => {'habitId': habitId, 'date': date, 'done': done, 'total': total};
  factory HabitLog.fromMap(Map<String, dynamic> m) => HabitLog(
    habitId: m['habitId'] as String? ?? '', date: m['date'] as String? ?? '',
    done: List<String>.from(m['done'] as List? ?? const []), total: m['total'] as int? ?? 0);
  HabitLog copyWith({List<String>? done, int? total}) => HabitLog(
    habitId: habitId, date: date, done: done ?? this.done, total: total ?? this.total);
}

String dayKey(DateTime d) => "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";

int currentStreakFor(Habit habit, List<HabitLog> logs, DateTime today) {
  final byDate = <String, HabitLog>{for (final log in logs) log.date: log};
  var cursor = DateTime(today.year, today.month, today.day);
  final todayLog = byDate[dayKey(cursor)];
  if (todayLog == null || todayLog.total == 0 || todayLog.done.length < todayLog.total) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var count = 0;
  while (dayKey(cursor).compareTo(habit.createdAt) >= 0) {
    final log = byDate[dayKey(cursor)];
    if (log == null || log.total == 0 || log.done.length < log.total) break;
    count++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return count;
}
