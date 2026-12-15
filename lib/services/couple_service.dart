import 'package:supabase_flutter/supabase_flutter.dart';

class CoupleService {
  CoupleService([SupabaseClient? client])
      : _supabase = client ?? Supabase.instance.client;

  final SupabaseClient _supabase;

  /// Retorna o casal do usuário logado, ou null se ainda não tem.
  /// O resultado traz 'id' e 'invite_code'.
  Future<Map<String, dynamic>?> getMyCouple() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return null;

    final membership = await _supabase
        .from('couple_members')
        .select('couple_id')
        .eq('user_id', userId)
        .maybeSingle();

    if (membership == null) return null;

    return await _supabase
        .from('couples')
        .select()
        .eq('id', membership['couple_id'])
        .maybeSingle();
  }

  /// Cria um casal novo e devolve id e código de convite.
  Future<Map<String, dynamic>> createCouple() async {
    final response = await _supabase.rpc('create_couple');
    return Map<String, dynamic>.from(response as Map);
  }

  /// Entra num casal usando o código. Devolve o id do casal.
  Future<String> joinCouple(String code) async {
    try {
      final response = await _supabase.rpc(
        'join_couple',
        params: {'code': code.trim()},
      );
      return response.toString();
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }
}