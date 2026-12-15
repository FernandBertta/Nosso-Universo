import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CloudService extends ChangeNotifier {
  static final CloudService _instance = CloudService._internal();
  factory CloudService() => _instance;

  static const bool modoTesteDesbloqueado = false;

  CloudService._internal() {
    _verificarSessao();
  }

  final SupabaseClient supabase = Supabase.instance.client;

  bool isLoggedIn = false;
  bool isGuestLocal = false;
  String userName = '';
  int xp = 0;
  bool chapter2Unlocked = false;
  int diaAtualDoUsuario = 1;

  int get diaEfetivo => modoTesteDesbloqueado ? 20 : diaAtualDoUsuario;

  Map<String, dynamic> minhasRespostas = {};
  final List<Map<String, dynamic>> acessosLocais = [];

  bool temFotoRecusada = false;
  String mensagemRecusa = '';

  void _verificarSessao() {
    final session = supabase.auth.currentSession;
    if (session != null) {
      isLoggedIn = true;
      isGuestLocal = false;
      _carregarDadosDoUsuario();
      calcularDiaAtual();
    }
  }

  void _carregarDadosDoUsuario() {
    final user = supabase.auth.currentUser;
    if (user != null) {
      final meta = user.userMetadata ?? const <String, dynamic>{};
      userName = (meta['name'] as String?) ?? 'Viajante';
      xp = (meta['xp'] as num?)?.toInt() ?? 0;
      chapter2Unlocked = meta['chapter2'] == true;
      notifyListeners();
    }
  }

  Future<void> registrarAcesso({
    required String nome,
    String origem = 'login',
  }) async {
    // UTC: o mesmo instante é reconhecido no registro remoto (ver buscarAcessos).
    final agora = DateTime.now().toUtc().toIso8601String();
    final userId = supabase.auth.currentUser?.id;

    acessosLocais.insert(0, {
      'user_id': userId,
      'nome': nome,
      'origem': origem,
      'acessado_em': agora,
    });

    try {
      if (userId != null) {
        await supabase.from('registro_acessos').insert({
          'user_id': userId,
          'nome': nome,
          'origem': origem,
          'acessado_em': agora,
        });
      }
    } catch (e) {
      debugPrint('Aviso ao registrar acesso na nuvem: $e');
    }
  }

  // ------------------------------------------------------------------ Login

  Future<String?> entrarComEmailSenha(String email, String password) async {
    final emailTrimado = email.trim();

    // A senha não é "trimada": espaços podem fazer parte dela.
    if (emailTrimado.isEmpty || password.isEmpty) {
      return 'Por favor, informe e-mail e senha.';
    }

    try {
      await supabase.auth.signInWithPassword(
        email: emailTrimado,
        password: password,
      );
      _finalizarLogin(emailTrimado);
      return null;
    } on AuthException catch (e) {
      // Só tenta criar conta quando as credenciais são inválidas.
      // Outros erros (e-mail não confirmado, limite de tentativas...) são exibidos.
      if (_credenciaisInvalidas(e)) {
        return _cadastrar(emailTrimado, password);
      }
      return _mensagemAuth(e);
    } catch (e) {
      debugPrint('Falha de conexão no login: $e');
      return 'Falha na conexão. Tente novamente.';
    }
  }

  Future<String?> _cadastrar(
    String email,
    String password, {
    String? nome,
  }) async {
    try {
      final nomeFinal = (nome != null && nome.trim().isNotEmpty)
          ? nome.trim()
          : email.split('@').first;

      final response = await supabase.auth.signUp(
        email: email,
        password: password,
        data: {'name': nomeFinal, 'xp': 0, 'chapter2': false},
      );

      if (response.session != null) {
        _finalizarLogin(email);
        return null;
      }

      // Com confirmação de e-mail ligada, o Supabase devolve um usuário sem
      // "identities" quando o e-mail já existe (senha errada, no nosso caso).
      if (response.user?.identities?.isEmpty ?? false) {
        return 'E-mail ou senha incorretos.';
      }
      return 'Conta criada! Confirme seu e-mail para entrar.';
    } on AuthException catch (e) {
      return _mensagemAuth(e);
    } catch (e) {
      debugPrint('Erro ao criar conta: $e');
      return 'Falha na conexão. Tente novamente.';
    }
  }

  bool _credenciaisInvalidas(AuthException e) =>
      e.code == 'invalid_credentials' ||
      e.message.toLowerCase().contains('invalid login credentials');

  String _mensagemAuth(AuthException e) {
    final msg = e.message.toLowerCase();
    if (_credenciaisInvalidas(e) || e.code == 'user_already_exists') {
      return 'E-mail ou senha incorretos.';
    }
    if (e.code == 'email_not_confirmed' || msg.contains('not confirmed')) {
      return 'Confirme seu e-mail antes de entrar.';
    }
    if (e.code == 'weak_password' || msg.contains('password')) {
      return 'Senha fraca. Use pelo menos 6 caracteres.';
    }
    return 'Erro ao autenticar: ${e.message}';
  }

  void _finalizarLogin(String email) {
    isLoggedIn = true;
    isGuestLocal = false;
    _carregarDadosDoUsuario();
    registrarAcesso(nome: email, origem: 'login_email');
    calcularDiaAtual();
    notifyListeners();
  }

  Future<String?> login(String email, String password) async {
    return entrarComEmailSenha(email, password);
  }

  Future<String?> criarConta(String email, String password, String name) async {
    return _cadastrar(email.trim(), password, nome: name);
  }

  // --------------------------------------------------------------------- XP

  Future<void> addXp(int amount) async {
    xp += amount;
    notifyListeners();
    await _salvarPerfil();
  }

  Future<void> _salvarPerfil() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      await supabase.auth.updateUser(
        UserAttributes(
          data: {'name': userName, 'xp': xp, 'chapter2': chapter2Unlocked},
        ),
      );
    } catch (e) {
      // O XP local é reconciliado depois por _auditarECorrigirXp.
      debugPrint('Erro ao salvar perfil: $e');
    }
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
    } catch (e) {
      debugPrint('Erro ao sair: $e');
    }
    isLoggedIn = false;
    isGuestLocal = false;
    userName = '';
    xp = 0;
    chapter2Unlocked = false;

    diaAtualDoUsuario = 1;
    temFotoRecusada = false;
    mensagemRecusa = '';
    minhasRespostas.clear();

    notifyListeners();
  }

  /// Concede o XP das fotos aprovadas e as marca como concluídas.
  ///
  /// Cada missão é "reivindicada" com um update condicional (só vale se o
  /// status ainda for 'aprovada'), então dois dispositivos não concedem XP
  /// em duplicidade. O XP é somado e salvo uma única vez no final.
  Future<void> processarAprovacoesPendentes(String userId) async {
    try {
      final recemAprovadas = await supabase
          .from('respostas_missoes')
          .select('id')
          .eq('user_id', userId)
          .eq('status', 'aprovada');

      int ganho = 0;
      for (final missao in recemAprovadas) {
        final reivindicada = await supabase
            .from('respostas_missoes')
            .update({'status': 'concluida'})
            .eq('id', missao['id'])
            .eq('status', 'aprovada')
            .select('id');
        if (reivindicada.isNotEmpty) ganho += 20;
      }

      if (ganho > 0) await addXp(ganho);
    } catch (e) {
      debugPrint('Erro ao processar aprovações: $e');
    }
  }

  Future<void> _auditarECorrigirXp(List<dynamic> respostas) async {
    try {
      int xpCalculado = 0;
      for (var resp in respostas) {
        if (resp['status'] == 'concluida' || resp['status'] == 'aprovada') {
          if (resp['tipo_missao'] == 'foto') {
            xpCalculado += 20;
          } else {
            xpCalculado += 15;
          }
        }
      }

      if (xp < xpCalculado) {
        xp = xpCalculado;
        notifyListeners();
        await _salvarPerfil();
      }
    } catch (e) {
      debugPrint('Erro na auditoria de XP: $e');
    }
  }

  // --------------------------------------------------------------- Missões

  Future<void> verificarRecusas(String userId) async {
    try {
      final recusadas = await supabase
          .from('respostas_missoes')
          .select('dia_missao')
          .eq('user_id', userId)
          .eq('status', 'recusada')
          .order('dia_missao', ascending: true);

      if (recusadas.isNotEmpty) {
        temFotoRecusada = true;
        mensagemRecusa =
            'Sua foto do Dia ${recusadas[0]['dia_missao']} não foi reconhecida pelas estrelas. Tente reenviar! ⚠️';
      } else {
        temFotoRecusada = false;
        mensagemRecusa = '';
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao verificar recusas: $e');
    }
  }

  Future<void> calcularDiaAtual() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      await processarAprovacoesPendentes(userId);
      await verificarRecusas(userId);

      final respostas = await supabase
          .from('respostas_missoes')
          .select(
            'dia_missao, created_at, status, pergunta, resposta_texto, foto_url, tipo_missao',
          )
          .eq('user_id', userId);

      minhasRespostas.clear();

      final Map<int, int> missoesPorDia = {
        1: 3,
        2: 2,
        3: 3,
        4: 3,
        5: 2,
        6: 3,
        7: 2,
        8: 3,
        9: 2,
        10: 3,
        11: 2,
        12: 3,
        13: 3,
        14: 2,
        15: 3,
        16: 2,
        17: 3,
        18: 2,
        19: 2,
      };

      // Perguntas distintas por dia: envios duplicados não adiantam o dia.
      final Map<int, Set<String>> feitasPorDia = {};
      final Map<int, DateTime> ultimaRespostaDoDia = {};

      for (var resp in respostas) {
        minhasRespostas[resp['pergunta']] = resp;

        if (resp['status'] == 'concluida' || resp['status'] == 'aprovada') {
          final int? dia = resp['dia_missao'] as int?;
          final DateTime? data = DateTime.tryParse(
            '${resp['created_at']}',
          )?.toLocal();
          if (dia == null || data == null) continue;

          feitasPorDia
              .putIfAbsent(dia, () => <String>{})
              .add('${resp['pergunta']}');

          if (ultimaRespostaDoDia[dia] == null ||
              data.isAfter(ultimaRespostaDoDia[dia]!)) {
            ultimaRespostaDoDia[dia] = data;
          }
        }
      }

      await _auditarECorrigirXp(respostas);

      int diaCalculado = 1;

      for (int i = 1; i <= 19; i++) {
        final int feitas = feitasPorDia[i]?.length ?? 0;
        final int totalEsperado = missoesPorDia[i] ?? 99;

        if (feitas < totalEsperado) {
          diaCalculado = i;
          break;
        } else {
          final DateTime dataTermino = ultimaRespostaDoDia[i]!;
          final DateTime agora = DateTime.now();

          final DateTime diaTerminoCalendario = DateTime(
            dataTermino.year,
            dataTermino.month,
            dataTermino.day,
          );
          final DateTime hojeCalendario = DateTime(
            agora.year,
            agora.month,
            agora.day,
          );

          if (hojeCalendario.isAfter(diaTerminoCalendario)) {
            diaCalculado = i + 1;
          } else {
            diaCalculado = i;
            break;
          }
        }
      }

      diaAtualDoUsuario = diaCalculado;
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao calcular a trava dos dias: $e');
    }
  }

  Future<bool> salvarRespostaTexto(
    int dia,
    String pergunta,
    String resposta,
  ) async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        return false;
      }

      await supabase.from('respostas_missoes').insert({
        'user_id': userId,
        'dia_missao': dia,
        'tipo_missao': 'texto',
        'pergunta': pergunta,
        'resposta_texto': resposta,
        'status': 'concluida',
        'categoria': 'texto_simples',
        'posicao_mapa': 'mapa_$dia',
      });

      await calcularDiaAtual();
      return true;
    } catch (e) {
      debugPrint('Erro ao salvar resposta de texto: $e');
      return false;
    }
  }

  Future<bool> salvarRespostaFoto(int dia, String pergunta, XFile foto) async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        return false;
      }

      final nomeOriginal = foto.name;
      String extensao = 'jpg';
      if (nomeOriginal.contains('.')) {
        extensao = nomeOriginal.split('.').last.toLowerCase();
      }

      // Antes: 'dia_${dia}_$extensao' (faltava o ponto) e 'image/jpg' (MIME inválido).
      final caminhoArquivo = '$userId/dia_$dia.$extensao';
      final bytes = await foto.readAsBytes();
      final storage = supabase.storage.from('fotos_missoes');

      // 1) Upload primeiro: se falhar, a resposta anterior continua intacta.
      await storage.uploadBinary(
        caminhoArquivo,
        bytes,
        fileOptions: FileOptions(
          contentType: foto.mimeType ?? _mimePorExtensao(extensao),
          upsert: true,
        ),
      );

      // Parâmetro de versão evita servir a foto antiga do cache.
      final urlFoto =
          '${storage.getPublicUrl(caminhoArquivo)}?v=${DateTime.now().millisecondsSinceEpoch}';

      // 2) Insere a nova resposta e só então remove as anteriores.
      final nova = await supabase
          .from('respostas_missoes')
          .insert({
            'user_id': userId,
            'dia_missao': dia,
            'tipo_missao': 'foto',
            'pergunta': pergunta,
            'foto_url': urlFoto,
            'status': 'pendente',
            'categoria': 'memoria_estelar',
            'posicao_mapa': 'estrela_$dia',
          })
          .select('id')
          .single();

      await supabase
          .from('respostas_missoes')
          .delete()
          .eq('user_id', userId)
          .eq('dia_missao', dia)
          .eq('tipo_missao', 'foto')
          .neq('id', nova['id']);

      await calcularDiaAtual();
      return true;
    } catch (e) {
      debugPrint('Erro ao salvar resposta de foto: $e');
      return false;
    }
  }

  String _mimePorExtensao(String extensao) {
    switch (extensao) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'heic':
        return 'image/heic';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  // ----------------------------------------------------------------- Álbum

  Future<List<Map<String, dynamic>>> buscarFotosDoUsuario() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final respostas = await supabase
          .from('respostas_missoes')
          .select('foto_url, pergunta, created_at')
          .eq('user_id', userId)
          .eq('tipo_missao', 'foto')
          .eq('status', 'concluida')
          .order('created_at', ascending: true);

      return (respostas as List)
          .where(
            (e) =>
                e['foto_url'] != null && e['foto_url'].toString().isNotEmpty,
          )
          .map(
            (e) => <String, dynamic>{
              'url': e['foto_url'] as String,
              'legenda': e['pergunta'] as String,
              'data': e['created_at'] as String,
            },
          )
          .toList();
    } catch (e) {
      debugPrint('Erro ao buscar fotos do usuário: $e');
      return [];
    }
  }

  Future<bool> verificarAlbumLiberado() async {
    if (modoTesteDesbloqueado) return true;
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return false;

      final resposta = await supabase
          .from('respostas_missoes')
          .select('id')
          .eq('user_id', userId)
          .eq('pergunta', 'Escolha uma lembrança para colocar na constelação.')
          .limit(1);

      return resposta.isNotEmpty;
    } catch (e) {
      debugPrint('Erro ao verificar álbum: $e');
      return false;
    }
  }

  // ----------------------------------------------------------------- Admin

  /// Compara pelo instante (UTC): a string de data local e a devolvida pelo
  /// banco têm formatos diferentes, então comparar texto não funciona.
  String _chaveAcesso(Map<String, dynamic> a) {
    final instante = DateTime.tryParse('${a['acessado_em']}')?.toUtc();
    return '${a['nome']}|${instante?.microsecondsSinceEpoch ?? a['acessado_em']}';
  }

  Map<String, String> _nomesPorUid(List<Map<String, dynamic>> acessos) {
    final Map<String, String> nomes = {};
    for (final a in acessos) {
      final uid = a['user_id']?.toString();
      final nome = a['nome']?.toString();
      if (uid != null && nome != null && nome.isNotEmpty) {
        nomes.putIfAbsent(uid, () => nome);
      }
    }
    return nomes;
  }

  Future<List<Map<String, dynamic>>> buscarAcessos() async {
    final List<Map<String, dynamic>> lista = [...acessosLocais];
    final vistos = lista.map(_chaveAcesso).toSet();
    try {
      final acessos = await supabase
          .from('registro_acessos')
          .select('user_id, nome, origem, acessado_em')
          .order('acessado_em', ascending: false)
          .limit(50);

      for (final item in acessos) {
        if (vistos.add(_chaveAcesso(item))) {
          lista.add(Map<String, dynamic>.from(item));
        }
      }
    } catch (e) {
      debugPrint('Erro ao buscar acessos: $e');
    }
    return lista;
  }

  Future<List<Map<String, dynamic>>> buscarProgressoUsuarios() async {
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select('user_id, dia_missao')
          .order('dia_missao', ascending: false);

      final nomesPorUid = _nomesPorUid(await buscarAcessos());

      final Map<String, int> progresso = {};
      for (var r in respostas) {
        final String uid = r['user_id'].toString();
        final int dia = r['dia_missao'] as int;
        if (!progresso.containsKey(uid) || progresso[uid]! < dia) {
          progresso[uid] = dia;
        }
      }

      final List<Map<String, dynamic>> listaFinal = [];
      for (var entry in progresso.entries) {
        final uid = entry.key;
        final String idCurto =
            (uid.length >= 4 ? uid.substring(0, 4) : uid).toUpperCase();
        listaFinal.add({
          'uid': uid,
          'nome': nomesPorUid[uid] ?? 'Viajante #$idCurto',
          'dia_atual': entry.value,
        });
      }
      return listaFinal;
    } catch (e) {
      debugPrint('Erro ao buscar progresso dos usuários: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> buscarHistoricoUsuario(String uid) async {
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select(
            'dia_missao, tipo_missao, pergunta, resposta_texto, foto_url, status, created_at',
          )
          .eq('user_id', uid)
          .order('dia_missao', ascending: true)
          .order('created_at', ascending: true);
      return List<Map<String, dynamic>>.from(respostas);
    } catch (e) {
      debugPrint('Erro ao buscar histórico: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> buscarMissoesPendentes() async {
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select('id, dia_missao, pergunta, foto_url, status, created_at')
          .eq('status', 'pendente')
          .eq('tipo_missao', 'foto')
          .order('created_at', ascending: true);
      return List<Map<String, dynamic>>.from(respostas);
    } catch (e) {
      debugPrint('Erro ao buscar missões pendentes: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> buscarTodasFotosMissoes() async {
    final List<Map<String, dynamic>> resultado = [];
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select(
            'id, user_id, dia_missao, pergunta, foto_url, status, created_at',
          )
          .eq('tipo_missao', 'foto')
          .order('created_at', ascending: false);

      resultado.addAll(List<Map<String, dynamic>>.from(respostas));
    } catch (e) {
      debugPrint('Erro ao buscar fotos: $e');
    }

    resultado.sort((a, b) {
      final aPendente = a['status'] == 'pendente' ? 0 : 1;
      final bPendente = b['status'] == 'pendente' ? 0 : 1;
      if (aPendente != bPendente) return aPendente.compareTo(bPendente);
      return (a['dia_missao'] as int? ?? 0).compareTo(
        b['dia_missao'] as int? ?? 0,
      );
    });

    return resultado;
  }

  Future<List<Map<String, dynamic>>> buscarRespostasQuestionarios() async {
    final List<Map<String, dynamic>> resultado = [];
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select(
            'id, user_id, dia_missao, pergunta, resposta_texto, status, created_at',
          )
          .eq('tipo_missao', 'texto')
          .order('dia_missao', ascending: true)
          .order('created_at', ascending: true);

      final nomesPorUid = _nomesPorUid(await buscarAcessos());

      for (final r in respostas) {
        final item = Map<String, dynamic>.from(r);
        final uid = item['user_id']?.toString();
        item['nome_usuario'] =
            (uid != null ? nomesPorUid[uid] : null) ?? 'Viajante';
        resultado.add(item);
      }
    } catch (e) {
      debugPrint('Erro ao buscar questionários: $e');
    }

    for (final entry in minhasRespostas.values) {
      if (entry is Map && entry['tipo_missao'] == 'texto') {
        final jaExiste = resultado.any(
          (r) =>
              r['pergunta'] == entry['pergunta'] &&
              r['resposta_texto'] == entry['resposta_texto'],
        );
        if (!jaExiste) {
          resultado.add({
            ...Map<String, dynamic>.from(entry),
            'nome_usuario': userName.isNotEmpty ? userName : 'Viajante',
          });
        }
      }
    }

    resultado.sort(
      (a, b) =>
          (a['dia_missao'] as int? ?? 0).compareTo(b['dia_missao'] as int? ?? 0),
    );
    return resultado;
  }

  Future<bool> julgarMissao(String missaoId, String novoStatus) async {
    try {
      await supabase
          .from('respostas_missoes')
          .update({'status': novoStatus})
          .eq('id', missaoId);
      return true;
    } catch (e) {
      debugPrint('Erro ao julgar missão: $e');
      return false;
    }
  }
}
