import 'package:flutter_test/flutter_test.dart';
import 'package:khutwa_physio/models/exercise.dart';

void main() {
  test('dose labels read naturally in both languages', () {
    const reps = Dose(sets: 3, reps: 10, timesPerDay: 2);
    expect(reps.label.ar, '3 × 10 تكرار · مرتين يومياً');
    expect(reps.label.en, '3 × 10 reps · twice a day');

    const hold = Dose(sets: 2, holdSeconds: 30, timesPerDay: 3);
    expect(hold.label.ar, '2 × 30 ثانية · 3 مرات يومياً');
    expect(hold.label.en, '2 × 30 s · 3 times a day');

    expect(const Dose(timesPerDay: 1).label.ar, 'مرة يومياً');
    expect(const Dose().isEmpty, isTrue);
  });

  test("a therapist's dose replaces the library text", () {
    final e = Exercise.fromJson({
      'id': 'x',
      'titleAr': 'تمرين الجسر',
      'titleEn': 'Glute bridge',
      'metaAr': '3 × 10 تكرار',
      'metaEn': '3 × 10 reps',
      'category': 'BACK',
      'sets': 3,
      'reps': 10,
    });
    expect(e.category, 'BACK');
    expect(e.dose.sets, 3);
    expect(e.withDose(const Dose()).meta.en, '3 × 10 reps');
    expect(e.withDose(const Dose(sets: 4, holdSeconds: 20)).meta.en, '4 × 20 s');
  });
}
