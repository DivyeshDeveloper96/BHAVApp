import 'package:bhavapp/modules/sadhana/model/sadhana_models.dart';

/// Where the Mangala Arati was attended.
enum AttendanceLocation { home, temple, both }

/// Everything the weekly report form collects. Mutable on purpose: the form
/// edits it in place and the controller notifies the UI.
///
/// Step 1 is built. Fields for steps 2 to 4 are added as those screens come.
class SadhanaEntry {
  /// Weekly rounds target when the user has not set one. TODO(product): confirm.
  static const defaultTarget = 112;
  static const maxEarlyRounds = 16;
  static const maxHoursPerWeek = 168;

  // Japa
  int? japaCompleted;
  int? japaTarget;
  int earlyRounds;

  // Sleep, as minutes after midnight.
  int wakeMinutes;
  int sleepMinutes;

  // Mangala Arati, Monday first.
  List<bool> mangalaDays;
  AttendanceLocation location;

  // Book study
  int bookHours;
  int bookMinutes;
  String bookName;

  // Lecture hearing
  int lectureHours;
  int lectureMinutes;

  SadhanaEntry({
    this.japaCompleted,
    this.japaTarget = defaultTarget,
    this.earlyRounds = 0,
    this.wakeMinutes = 4 * 60 + 30,
    this.sleepMinutes = 21 * 60 + 30,
    List<bool>? mangalaDays,
    this.location = AttendanceLocation.both,
    this.bookHours = 0,
    this.bookMinutes = 0,
    this.bookName = '',
    this.lectureHours = 0,
    this.lectureMinutes = 0,
  }) : mangalaDays = mangalaDays ?? List<bool>.filled(7, false);

  int get daysAttended => mangalaDays.where((d) => d).length;

  bool get targetAchieved =>
      (japaTarget ?? 0) > 0 && (japaCompleted ?? 0) >= (japaTarget ?? 0);

  /// Validation messages for step 1, keyed by field. Empty when valid.
  Map<String, String> step1Errors() {
    final errors = <String, String>{};

    if (japaCompleted == null) {
      errors['japaCompleted'] = 'Enter the rounds completed';
    } else if (japaCompleted! > 999) {
      errors['japaCompleted'] = 'Enter 999 or fewer';
    }
    if (japaTarget == null) {
      errors['japaTarget'] = 'Enter your target';
    } else if (japaTarget! > 999) {
      errors['japaTarget'] = 'Enter 999 or fewer';
    }

    if (earlyRounds < 0 || earlyRounds > maxEarlyRounds) {
      errors['earlyRounds'] = 'Choose 0 to $maxEarlyRounds rounds';
    } else if (japaCompleted != null && earlyRounds > japaCompleted!) {
      errors['earlyRounds'] = "Can't be more than rounds completed";
    }

    void time(String key, int hours, int minutes) {
      if (hours < 0 || hours > maxHoursPerWeek) {
        errors['${key}Hours'] = 'Enter 0 to $maxHoursPerWeek';
      }
      if (minutes < 0 || minutes > 59) {
        errors['${key}Minutes'] = 'Enter 0 to 59';
      }
    }

    time('book', bookHours, bookMinutes);
    time('lecture', lectureHours, lectureMinutes);
    return errors;
  }

  Map<String, dynamic> toJson() => {
    'japaCompleted': japaCompleted,
    'japaTarget': japaTarget,
    'earlyRounds': earlyRounds,
    'wakeMinutes': wakeMinutes,
    'sleepMinutes': sleepMinutes,
    'mangalaDays': mangalaDays,
    'location': location.name,
    'bookHours': bookHours,
    'bookMinutes': bookMinutes,
    'bookName': bookName,
    'lectureHours': lectureHours,
    'lectureMinutes': lectureMinutes,
  };

  /// Reads a saved draft. Unknown or missing fields fall back to defaults, so
  /// an older draft still opens after the form gains new fields.
  factory SadhanaEntry.fromJson(Map<String, dynamic> j) {
    int? i(String k) => (j[k] as num?)?.toInt();
    final days = (j['mangalaDays'] as List?)?.map((e) => e == true).toList();
    return SadhanaEntry(
      japaCompleted: i('japaCompleted'),
      japaTarget: j.containsKey('japaTarget') ? i('japaTarget') : defaultTarget,
      earlyRounds: i('earlyRounds') ?? 0,
      wakeMinutes: i('wakeMinutes') ?? 4 * 60 + 30,
      sleepMinutes: i('sleepMinutes') ?? 21 * 60 + 30,
      mangalaDays: (days != null && days.length == 7) ? days : null,
      location: AttendanceLocation.values.firstWhere(
        (l) => l.name == j['location'],
        orElse: () => AttendanceLocation.both,
      ),
      bookHours: i('bookHours') ?? 0,
      bookMinutes: i('bookMinutes') ?? 0,
      bookName: (j['bookName'] as String?) ?? '',
      lectureHours: i('lectureHours') ?? 0,
      lectureMinutes: i('lectureMinutes') ?? 0,
    );
  }
}

/// A saved, unfinished report for one week.
class StoredDraft {
  final DateTime weekStart;

  /// The step the user should continue from.
  final int step;
  final SadhanaEntry entry;

  const StoredDraft({
    required this.weekStart,
    required this.step,
    required this.entry,
  });

  Map<String, dynamic> toJson() => {
    'weekStart': SadhanaFormat.isoDate(weekStart),
    'step': step,
    'entry': entry.toJson(),
  };

  factory StoredDraft.fromJson(Map<String, dynamic> j) {
    final d = DateTime.parse(j['weekStart'] as String);
    return StoredDraft(
      weekStart: DateTime(d.year, d.month, d.day),
      step: (j['step'] as num?)?.toInt() ?? 1,
      entry: SadhanaEntry.fromJson(
        Map<String, dynamic>.from(j['entry'] as Map? ?? const {}),
      ),
    );
  }
}
