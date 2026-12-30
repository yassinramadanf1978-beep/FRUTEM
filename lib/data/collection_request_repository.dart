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
    if (user == null) throw StateError('يلزم تسجيل الدخول قبل إرسال طلب الاستلام.');

    final row = await client.from('collection_requests').insert({
      'user_id': user.id,
      'requester_type': requesterType,
      'requester_name': requesterName.trim(),
      'phone': phone.trim(),
      'city': city.trim(),
      'address': address.trim(),
      'quantity_kg': quantityKg,
    }).select('id').single();
    return row['id'] as String;
  }

  Future<List<Map<String, dynamic>>> getMyRequests() async {
    final client = FrutemBackend.client;
    final user = client.auth.currentUser;
    if (user == null) throw StateError('سجّل الدخول لعرض طلباتك.');
    final rows = await client.from('collection_requests').select()
        .eq('user_id', user.id).order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<bool> isAdmin() async {
    final client = FrutemBackend.client;
    final user = client.auth.currentUser;
    if (user == null) return false;
    final row = await client.from('profiles').select('role')
        .eq('id', user.id).maybeSingle();
    return row?['role'] == 'admin';
  }

  Future<List<Map<String, dynamic>>> getAllRequests() async {
    final rows = await FrutemBackend.client.from('collection_requests')
        .select('id, requester_type, requester_name, phone, city, address, quantity_kg, status, scheduled_at, truck_id, created_at')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> getTrucks() async {
    final rows = await FrutemBackend.client.from('trucks')
        .select('id, label, driver_name, driver_phone, active')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<void> updateRequest(String id, {String? status, String? truckId, DateTime? scheduledAt}) async {
    final changes = <String, dynamic>{};
    if (status != null) changes['status'] = status;
    if (truckId != null) changes['truck_id'] = truckId;
    if (scheduledAt != null) changes['scheduled_at'] = scheduledAt.toUtc().toIso8601String();
    if (changes.isEmpty) return;
    changes['updated_at'] = DateTime.now().toUtc().toIso8601String();
    await FrutemBackend.client.from('collection_requests').update(changes).eq('id', id);
  }

  Future<void> addTruck({required String label, String? driverName, String? driverPhone}) async {
    await FrutemBackend.client.from('trucks').insert({
      'label': label.trim(),
      'driver_name': driverName?.trim().isEmpty == true ? null : driverName?.trim(),
      'driver_phone': driverPhone?.trim().isEmpty == true ? null : driverPhone?.trim(),
    });
  }
}
