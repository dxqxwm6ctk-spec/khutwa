import '../core/api_client.dart';
import '../models/provider.dart';
import '../models/review.dart';

/// Wraps `GET /api/therapists` and `GET /api/therapists/:id`.
class TherapistsRepository {
  TherapistsRepository(this._api);

  final ApiClient _api;

  Future<List<Provider>> list({String? category, String? gender, String? q}) async {
    final params = <String, String>{
      // Lets the API compute each therapist's next free slot in local time.
      'utcOffset': '${DateTime.now().timeZoneOffset.inMinutes}',
      if (category != null && category != 'all') 'category': category,
      if (gender != null && gender != 'all') 'gender': gender == 'f' ? 'FEMALE' : 'MALE',
      if (q != null && q.isNotEmpty) 'q': q,
    };
    final query = params.isEmpty ? '' : '?${Uri(queryParameters: params).query}';
    final json = await _api.get('/therapists$query') as List<dynamic>;
    return json.map((e) => Provider.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Returns the therapist profile plus its embedded reviews.
  Future<(Provider, List<Review>)> detail(String id) async {
    final json = await _api.get('/therapists/$id') as Map<String, dynamic>;
    final provider = Provider.fromJson(json);
    final reviewsJson = json['reviews'] as List<dynamic>? ?? [];
    final reviews = reviewsJson.map((e) => Review.fromJson(e as Map<String, dynamic>)).toList();
    return (provider, reviews);
  }

  /// Booked [start, end) ranges for therapist [id] within [from, to),
  /// converted to local time.
  Future<List<(DateTime, DateTime)>> busy(String id, DateTime from, DateTime to) async {
    final query = Uri(queryParameters: {
      'from': from.toUtc().toIso8601String(),
      'to': to.toUtc().toIso8601String(),
    }).query;
    final json = await _api.get('/therapists/$id/busy?$query') as List<dynamic>;
    return [
      for (final r in json.cast<Map<String, dynamic>>())
        (DateTime.parse(r['start'] as String).toLocal(), DateTime.parse(r['end'] as String).toLocal()),
    ];
  }

  // ----- the therapist's own application to join -----

  /// `{ stage, submittedAt, reviewedAt, reviewNote, editable, profileComplete,
  /// missingDocuments, categories, zones }`.
  Future<Map<String, dynamic>> application() async =>
      await _api.get('/therapists/me/application') as Map<String, dynamic>;

  Future<Map<String, dynamic>> saveApplication(Map<String, dynamic> details) async =>
      await _api.put('/therapists/me/application', details) as Map<String, dynamic>;

  Future<Map<String, dynamic>> submitApplication() async =>
      await _api.post('/therapists/me/application/submit') as Map<String, dynamic>;

  // ----- profile photo -----

  /// `{ photoUpdatedAt, pendingAt, rejectNote, rejectedAt }`.
  Future<Map<String, dynamic>> photoStatus() async =>
      await _api.get('/therapists/me/photo/status') as Map<String, dynamic>;

  /// Sends a photo for admin approval; returns the new status.
  Future<Map<String, dynamic>> uploadPhoto(List<int> bytes, String filename) async =>
      await _api.postFile('/therapists/me/photo', bytes: bytes, filename: filename, mimeType: 'image/jpeg')
          as Map<String, dynamic>;

  // ----- the therapist's own blocked periods -----

  Future<List<(String, DateTime, DateTime)>> blocks(DateTime from, DateTime to) async {
    final query = Uri(queryParameters: {
      'from': from.toUtc().toIso8601String(),
      'to': to.toUtc().toIso8601String(),
    }).query;
    final json = await _api.get('/therapists/me/blocks?$query') as List<dynamic>;
    return [
      for (final b in json.cast<Map<String, dynamic>>())
        (b['id'] as String, DateTime.parse(b['start'] as String).toLocal(), DateTime.parse(b['end'] as String).toLocal()),
    ];
  }

  Future<void> addBlock(DateTime start, DateTime end) => _api.post('/therapists/me/blocks', {
        'start': start.toUtc().toIso8601String(),
        'end': end.toUtc().toIso8601String(),
      });

  Future<void> removeBlock(String id) => _api.delete('/therapists/me/blocks/$id');

  /// `GET /api/therapists/me` — the signed-in therapist's full own profile,
  /// including the private fields (toggles, licence, bank) that the public
  /// detail endpoint strips.
  Future<Map<String, dynamic>> me() async {
    return await _api.get('/therapists/me') as Map<String, dynamic>;
  }

  /// `PATCH /api/therapists/me` — the current therapist updates their own
  /// availability/auto-accept. THERAPIST-only on the backend.
  Future<Map<String, dynamic>> updateSelf({bool? isAvailable, bool? autoAcceptRequests, double? lat, double? lng, int? price}) async {
    final body = <String, dynamic>{
      'isAvailable': ?isAvailable,
      'autoAcceptRequests': ?autoAcceptRequests,
      'lat': ?lat,
      'lng': ?lng,
      'price': ?price,
    };
    return await _api.patch('/therapists/me', body) as Map<String, dynamic>;
  }
}
