import '../core/supabase_config.dart';

class CollectionRequestRepository {
  Future<String> createRequest({
    required String requesterType,
    required String requesterName,
    required String phone,
    required String city,
    required String address,
    required double quantityKg,
  }) async {
    final client = FrutemBackend.client;
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('يلزم تسجيل الدخول قبل إرسال طلب الاستلام.');
    }

    final row = await client
        .from('collection_requests')
        .insert({
          'user_id': user.id,
          'requester_type': requesterType,
          'requester_name': requesterName.trim(),
          'phone': phone.trim(),
          'city': city.trim(),
          'address': address.trim(),
          'quantity_kg': quantityKg,
        })
        .select('id')
        .single();

    return row['id'] as String;
  }

  Future<List<Map<String, dynamic>>> getMyRequests() async {
    final client = FrutemBackend.client;
    final user = client.auth.currentUser;
    if (user == null) {
      throw StateError('سجّل الدخول لعرض طلباتك.');
    }

    final rows = await client
        .from('collection_requests')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }
}
