import 'package:intl/intl.dart';

enum ReportStatus { pending, submitted }

/// One weekly sadhana report in the history list.
class SadhanaReport {
  final String id;
  final DateTime start;
  final DateTime end;
  final ReportStatus status;
  final int japaRounds;
  final double sevaHours;

  const SadhanaReport({
    required this.id,
    required this.start,
    required this.end,
    required this.status,
    this.japaRounds = 0,
    this.sevaHours = 0,
  });

  /// "16 Nov – 22 Nov 2026"
  String get rangeLabel => SadhanaFormat.range(start, end);

  /// "112 Japa · 3.5h Seva"
  String get summaryLabel =>
      '$japaRounds Japa · ${SadhanaFormat.hours(sevaHours)}h Seva';

  /// TODO(api): confirm the field names with the backend.
  factory SadhanaReport.fromJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['period_start'] as String);
    final end = DateTime.parse(json['period_end'] as String);
    final status =
        (json['status'] as String?)?.toLowerCase() == 'submitted'
            ? ReportStatus.submitted
            : ReportStatus.pending;
    return SadhanaReport(
      id: '${json['id'] ?? ''}',
      start: DateTime(start.year, start.month, start.day),
      end: DateTime(end.year, end.month, end.day),
      status: status,
      japaRounds: (json['japa_rounds'] as num?)?.toInt() ?? 0,
      sevaHours: (json['seva_hours'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// A report started but not submitted.
class SadhanaDraft {
  final DateTime start;
  final DateTime end;
  final int step;
  static const totalSteps = 4;

  const SadhanaDraft({
    required this.start,
    required this.end,
    required this.step,
  });

  /// "Draft saved for 23–29 Nov (Step 2 of 4)"
  String get label =>
      'Draft saved for ${SadhanaFormat.shortRange(start, end)} (Step $step of $totalSteps)';
}

/// Everything the Sadhana home screen shows.
class SadhanaOverview {
  /// The week being reported now.
  final DateTime periodStart;
  final DateTime periodEnd;
  final ReportStatus currentStatus;
  final SadhanaDraft? draft;
  final List<SadhanaReport> previous;

  const SadhanaOverview({
    required this.periodStart,
    required this.periodEnd,
    required this.currentStatus,
    this.draft,
    this.previous = const [],
  });

  bool get actionNeeded => currentStatus == ReportStatus.pending;

  SadhanaOverview withDraft(SadhanaDraft? draft) => SadhanaOverview(
    periodStart: periodStart,
    periodEnd: periodEnd,
    currentStatus: currentStatus,
    draft: draft,
    previous: previous,
  );

  String get periodLabel => SadhanaFormat.range(periodStart, periodEnd);

  /// "Due Sunday, 29 Nov"
  String get dueLabel => 'Due ${DateFormat('EEEE, d MMM').format(periodEnd)}';

  /// Parses a list of reports (newest first or any order) into an overview for
  /// the week containing [now]. TODO(api): replace when the backend returns
  /// an overview object.
  factory SadhanaOverview.fromReports(
    List<SadhanaReport> reports,
    DateTime now,
  ) {
    final week = SadhanaWeek.containing(now);
    final current = reports.where((r) => r.start == week.start);
    final status =
        current.isNotEmpty ? current.first.status : ReportStatus.pending;
    final previous =
        reports.where((r) => r.start.isBefore(week.start)).toList()
          ..sort((a, b) => b.start.compareTo(a.start));
    return SadhanaOverview(
      periodStart: week.start,
      periodEnd: week.end,
      currentStatus: status,
      previous: previous,
    );
  }
}

/// A Monday to Sunday week.
class SadhanaWeek {
  final DateTime start;
  final DateTime end;
  const SadhanaWeek(this.start, this.end);

  static SadhanaWeek containing(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final monday = day.subtract(Duration(days: day.weekday - DateTime.monday));
    return SadhanaWeek(monday, monday.add(const Duration(days: 6)));
  }

  SadhanaWeek shiftWeeks(int weeks) => SadhanaWeek(
    start.add(Duration(days: 7 * weeks)),
    end.add(Duration(days: 7 * weeks)),
  );
}

/// Date and number formats used on the Sadhana screens.
class SadhanaFormat {
  const SadhanaFormat._();

  static final _day = DateFormat('dd MMM');
  static final _full = DateFormat('dd MMM yyyy');

  /// "23 Nov – 29 Nov 2026"
  static String range(DateTime start, DateTime end) =>
      '${_day.format(start)} – ${_full.format(end)}';

  /// "23–29 Nov", or "28 Dec–3 Jan" across months.
  static String shortRange(DateTime start, DateTime end) {
    if (start.month == end.month) {
      return '${start.day}–${end.day} ${DateFormat('MMM').format(end)}';
    }
    return '${start.day} ${DateFormat('MMM').format(start)}–${end.day} ${DateFormat('MMM').format(end)}';
  }

  /// 2026-11-23
  static String isoDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  /// Minutes after midnight -> ("04:30", "AM") or ("09:30", "PM").
  static (String, String) time12(int minutes) {
    final h24 = (minutes ~/ 60) % 24;
    final m = minutes % 60;
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return (
      '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}',
      h24 < 12 ? 'AM' : 'PM',
    );
  }

  /// 3.5 -> "3.5", 4.0 -> "4.0"
  static String hours(double h) => h.toStringAsFixed(1);
}

/// Sample content from the Stitch design, used to review the screen before the
/// API exists. Dates follow today's date.
class SadhanaSampleData {
  const SadhanaSampleData._();

  static SadhanaOverview build(DateTime now) {
    final week = SadhanaWeek.containing(now);
    SadhanaReport past(int weeksBack, int japa, double seva) {
      final w = week.shiftWeeks(-weeksBack);
      return SadhanaReport(
        id: 'sample-$weeksBack',
        start: w.start,
        end: w.end,
        status: ReportStatus.submitted,
        japaRounds: japa,
        sevaHours: seva,
      );
    }

    return SadhanaOverview(
      periodStart: week.start,
      periodEnd: week.end,
      currentStatus: ReportStatus.pending,
      draft: SadhanaDraft(start: week.start, end: week.end, step: 2),
      previous: [past(1, 112, 3.5), past(2, 112, 4.0), past(3, 108, 2.5)],
    );
  }
}
