import 'package:supabase_flutter/supabase_flutter.dart';

class WishlistService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getWishlist(String coupleId) async {
    final response = await _supabase
        .from('wishlist')
        .select()
        .eq('couple_id', coupleId)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<Map<String, dynamic>> addWishlist(
    String coupleId,
    String title,
    String category,
  ) async {
    final response = await _supabase
        .from('wishlist')
        .insert({
          'couple_id': coupleId,
          'title': title,
          'category': category,
          'is_completed': false,
        })
        .select()
        .single();
    return response;
  }

  Future<void> toggleWishlist(String id, bool isCompleted) async {
    await _supabase
        .from('wishlist')
        .update({'is_completed': isCompleted})
        .eq('id', id);
  }

  Future<void> deleteWishlist(String id) async {
    await _supabase.from('wishlist').delete().eq('id', id);
  }
}