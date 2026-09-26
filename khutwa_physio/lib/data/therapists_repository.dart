import '../core/api_client.dart';
import '../models/provider.dart';
import '../models/review.dart';

/// Wraps `GET /api/therapists` and `GET /api/therapists/:id`.
class TherapistsRepository {
  TherapistsRepository(this._api);

  final ApiClient _api;

  Future<List<Provider>> list({String? category, String? gender, String? q}) async {
    final params = <String, String>{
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

  /// `GET /api/therapists/me` — the signed-in therapist's full own profile,
  /// including the private fields (toggles, licence, bank) that the public
  /// detail endpoint strips.
  Future<Map<String, dynamic>> me() async {
    return await _api.get('/therapists/me') as Map<String, dynamic>;
  }

  /// `PATCH /api/therapists/me` — the current therapist updates their own
  /// availability/auto-accept. THERAPIST-only on the backend.
  Future<Map<String, dynamic>> updateSelf({bool? isAvailable, bool? autoAcceptRequests}) async {
    final body = <String, dynamic>{
      'isAvailable': ?isAvailable,
      'autoAcceptRequests': ?autoAcceptRequests,
    };
    return await _api.patch('/therapists/me', body) as Map<String, dynamic>;
  }
}
