import 'package:flutter/widgets.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';

import '../models/bi.dart';

/// The backend's therapist categories (`Therapist.category`), with their
/// labels and icons.
const kSpecialties = <(String, Bi, IconData)>[
  ('back', Bi('عظام ومفاصل', 'Bones & joints'), TablerIcons.bone),
  ('neuro', Bi('أعصاب', 'Neuro'), TablerIcons.brain),
  ('sports', Bi('رياضي', 'Sports'), TablerIcons.run),
  ('peds', Bi('أطفال', 'Children'), TablerIcons.horse_toy),
  ('postop', Bi('بعد الجراحة', 'Post-surgery'), TablerIcons.bandage),
  (kCupping, Bi('حجامة جافة', 'Dry cupping'), TablerIcons.circles),
];

/// Dry cupping practitioners aren't licensed by the Ministry of Health —
/// the app labels them so wherever they appear (see [KCuppingNotice]).
const kCupping = 'cupping';

Bi specialtyLabel(String id) =>
    kSpecialties.firstWhere((s) => s.$1 == id, orElse: () => (id, Bi(id, id), TablerIcons.category)).$2;
