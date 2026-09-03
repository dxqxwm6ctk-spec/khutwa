import '../core/api_client.dart';
import '../models/address.dart';
import '../models/family_member.dart';
import '../models/provider.dart';

/// Wraps `/api/patients/*` — addresses, family members, and bookmarks.
class PatientsRepository {
  PatientsRepository(this._api);

  final ApiClient _api;

  // ----- addresses -----

  Future<List<Address>> listAddresses() async {
    final json = await _api.get('/patients/addresses') as List<dynamic>;
    return json.map((e) => Address.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Address> createAddress({
    required String titleAr,
    required String titleEn,
    required String detailAr,
    required String detailEn,
    double? lat,
    double? lng,
    bool isDefault = false,
  }) async {
    final body = {
      'titleAr': titleAr,
      'titleEn': titleEn,
      'detailAr': detailAr,
      'detailEn': detailEn,
      'lat': ?lat,
      'lng': ?lng,
      'isDefault': isDefault,
    };
    final json = await _api.post('/patients/addresses', body) as Map<String, dynamic>;
    return Address.fromJson(json);
  }

  Future<void> deleteAddress(String id) => _api.delete('/patients/addresses/$id');

  // ----- family members -----

  Future<List<FamilyMember>> listFamilyMembers() async {
    final json = await _api.get('/patients/family') as List<dynamic>;
    return json.map((e) => FamilyMember.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FamilyMember> createFamilyMember({
    required String nameAr,
    required String nameEn,
    required String relationAr,
    required String relationEn,
    required int age,
    required String initials,
  }) async {
    final body = {
      'nameAr': nameAr,
      'nameEn': nameEn,
      'relationAr': relationAr,
      'relationEn': relationEn,
      'age': age,
      'initials': initials,
    };
    final json = await _api.post('/patients/family', body) as Map<String, dynamic>;
    return FamilyMember.fromJson(json);
  }

  Future<void> deleteFamilyMember(String id) => _api.delete('/patients/family/$id');

  // ----- bookmarks -----

  Future<List<Provider>> listBookmarks() async {
    final json = await _api.get('/patients/bookmarks') as List<dynamic>;
    return json.map((e) => Provider.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> addBookmark(String therapistId) =>
      _api.post('/patients/bookmarks', {'therapistId': therapistId});

  Future<void> removeBookmark(String therapistId) =>
      _api.delete('/patients/bookmarks/$therapistId');
}
