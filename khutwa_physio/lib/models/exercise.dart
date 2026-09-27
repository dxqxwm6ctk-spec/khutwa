import 'bi.dart';

/// How much of an exercise to do: sets of reps or of a hold, so many times a
/// day. Any field may be missing (walking, for example, only has a daily
/// count).
class Dose {
  const Dose({this.sets, this.reps, this.holdSeconds, this.timesPerDay});

  final int? sets;
  final int? reps;
  final int? holdSeconds;
  final int? timesPerDay;

  bool get isEmpty => sets == null && reps == null && holdSeconds == null && timesPerDay == null;

  Dose copyWith({int? sets, int? reps, int? holdSeconds, int? timesPerDay, bool clearReps = false, bool clearHold = false}) => Dose(
        sets: sets ?? this.sets,
        reps: clearReps ? null : (reps ?? this.reps),
        holdSeconds: clearHold ? null : (holdSeconds ?? this.holdSeconds),
        timesPerDay: timesPerDay ?? this.timesPerDay,
      );

  factory Dose.fromJson(Map<String, dynamic> json) => Dose(
        sets: (json['sets'] as num?)?.toInt(),
        reps: (json['reps'] as num?)?.toInt(),
        holdSeconds: (json['holdSeconds'] as num?)?.toInt(),
        timesPerDay: (json['timesPerDay'] as num?)?.toInt(),
      );

  Map<String, dynamic> toJson() => {
        if (sets != null) 'sets': sets,
        if (reps != null) 'reps': reps,
        if (holdSeconds != null) 'holdSeconds': holdSeconds,
        if (timesPerDay != null) 'timesPerDay': timesPerDay,
      };

  /// `3 × 10 تكرار · مرتين يومياً` / `3 × 10 reps · twice a day`.
  Bi get label {
    String part(bool ar) {
      final amount = holdSeconds != null
          ? (ar ? '$holdSeconds ثانية' : '$holdSeconds s')
          : reps != null
              ? (ar ? '$reps تكرار' : '$reps reps')
              : '';
      final main = sets != null && amount.isNotEmpty ? '$sets × $amount' : (sets != null ? (ar ? '$sets مجموعات' : '$sets sets') : amount);
      final daily = switch (timesPerDay) {
        null => '',
        1 => ar ? 'مرة يومياً' : 'once a day',
        2 => ar ? 'مرتين يومياً' : 'twice a day',
        final n => ar ? '$n مرات يومياً' : '$n times a day',
      };
      return [main, daily].where((s) => s.isNotEmpty).join(' · ');
    }

    return Bi(part(true), part(false));
  }
}

class Exercise {
  const Exercise({required this.id, required this.title, required this.meta, this.category = 'GENERAL', this.dose = const Dose()});

  final String id;
  final Bi title;

  /// The dose as text: the library default, or the therapist's for this patient.
  final Bi meta;

  /// KNEE, BACK, SHOULDER, NECK, BALANCE or GENERAL.
  final String category;

  /// The library's default dose, structured (the dose editor starts here).
  final Dose dose;

  /// The same exercise with the therapist's [dose] shown as its text.
  Exercise withDose(Dose d) => d.isEmpty ? this : Exercise(id: id, title: title, meta: d.label, category: category, dose: d);

  /// From `GET /api/exercises`: `{ id, titleAr, titleEn, metaAr, metaEn,
  /// kind, category, sets, reps, holdSeconds, timesPerDay }`.
  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
        id: json['id'] as String? ?? '',
        title: Bi(json['titleAr'] as String? ?? '', json['titleEn'] as String? ?? ''),
        meta: Bi(json['metaAr'] as String? ?? '', json['metaEn'] as String? ?? ''),
        category: json['category'] as String? ?? 'GENERAL',
        dose: Dose.fromJson(json),
      );
}
