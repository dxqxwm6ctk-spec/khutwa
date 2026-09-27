import '../core/api_client.dart';
import '../models/therapist_document.dart';

/// Wraps `/api/therapists/me/documents` (therapist-only): the licence, ID,
/// degree and clearance an admin reviews before approving the account.
class DocumentsRepository {
  DocumentsRepository(this._api);

  final ApiClient _api;

  Future<List<TherapistDocument>> list() async {
    final json = await _api.get('/therapists/me/documents') as List<dynamic>;
    return json.map((e) => TherapistDocument.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<TherapistDocument> upload({required String kind, required List<int> bytes, required String filename, required String mimeType}) async {
    final json = await _api.postFile('/therapists/me/documents',
        bytes: bytes, filename: filename, mimeType: mimeType, fields: {'kind': kind}) as Map<String, dynamic>;
    return TherapistDocument.fromJson(json);
  }

  Future<void> delete(String id) => _api.delete('/therapists/me/documents/$id');

  /// A 10-minute link (path) that opens the document without an auth header.
  Future<String> link(String id) async {
    final json = await _api.post('/therapists/me/documents/$id/link') as Map<String, dynamic>;
    return json['url'] as String;
  }
}
