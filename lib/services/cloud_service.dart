import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Singleton responsável pela autenticação, XP, progresso diário e
/// persistência de missões no Supabase.
class CloudService extends ChangeNotifier {
  static final CloudService _instance = CloudService._internal();
  factory CloudService() => _instance;

  /// Ative `true` para liberar todos os capítulos, dias e o portal final em testes.
  static const bool modoTesteDesbloqueado = true;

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
      userName = user.userMetadata?['name'] ?? 'Viajante';
      xp = user.userMetadata?['xp'] ?? 0;
      chapter2Unlocked = user.userMetadata?['chapter2'] ?? false;
      notifyListeners();
    }
  }

  String _gerarEmailTecnico(String nome) {
    final normalizado = nome
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final slug = normalizado.isEmpty ? 'viajante' : normalizado;
    return '$slug@nossouniverso.app';
  }

  Future<void> registrarAcesso({
    required String nome,
    String origem = 'login',
  }) async {
    final agora = DateTime.now().toIso8601String();
    final userId = supabase.auth.currentUser?.id;

    acessosLocais.insert(0, {
      'user_id': userId,
      'nome': nome,
      'origem': origem,
      'acessado_em': agora,
    });

    try {
      await supabase.from('registro_acessos').insert({
        if (userId != null) 'user_id': userId,
        'nome': nome,
        'origem': origem,
        'acessado_em': agora,
      });
    } catch (e) {
      print('Aviso ao registrar acesso na nuvem: $e');
    }
  }

  /// Realiza o login sem exigir verificação de e-mail e registra quem acessou.
  Future<String?> entrarSemVerificarEmail({
    required String nome,
    String? email,
    String? password,
  }) async {
    final nomeLimpo = nome.trim();
    if (nomeLimpo.isEmpty) {
      return 'Informe seu nome para continuar.';
    }

    final emailInformado = (email ?? '').trim();
    final senhaInformada = password ?? '';
    final emailFinal =
        emailInformado.isNotEmpty ? emailInformado : _gerarEmailTecnico(nomeLimpo);
    final senhaFinal =
        senhaInformada.isNotEmpty ? senhaInformada : 'Universo#2026';

    try {
      await supabase.auth.signInWithPassword(
        email: emailFinal,
        password: senhaFinal,
      );
      isLoggedIn = true;
      isGuestLocal = false;
      _carregarDadosDoUsuario();
      if (userName == 'Viajante' || userName.isEmpty) {
        userName = nomeLimpo;
      }
      await registrarAcesso(nome: nomeLimpo, origem: 'login_direto');
      await calcularDiaAtual();
      notifyListeners();
      return null;
    } on AuthException catch (_) {
      // Tenta criar a conta automaticamente sem exigir verificação de e-mail.
      try {
        final response = await supabase.auth.signUp(
          email: emailFinal,
          password: senhaFinal,
          data: {'name': nomeLimpo, 'xp': 0, 'chapter2': false},
        );
        if (response.session != null) {
          isLoggedIn = true;
          isGuestLocal = false;
          userName = nomeLimpo;
          xp = 0;
          chapter2Unlocked = false;
          diaAtualDoUsuario = 1;
          temFotoRecusada = false;
          mensagemRecusa = '';
          minhasRespostas.clear();
          await registrarAcesso(nome: nomeLimpo, origem: 'cadastro_direto');
          await calcularDiaAtual();
          notifyListeners();
          return null;
        }
      } catch (_) {}

      // Tenta sessão anônima no Supabase caso esteja habilitada no painel.
      try {
        await supabase.auth.signInAnonymously(
          data: {'name': nomeLimpo, 'xp': 0, 'chapter2': false},
        );
        isLoggedIn = true;
        isGuestLocal = false;
        userName = nomeLimpo;
        xp = 0;
        chapter2Unlocked = false;
        diaAtualDoUsuario = 1;
        temFotoRecusada = false;
        mensagemRecusa = '';
        minhasRespostas.clear();
        await registrarAcesso(nome: nomeLimpo, origem: 'sessao_anonima');
        await calcularDiaAtual();
        notifyListeners();
        return null;
      } catch (_) {}

      // Fallback garantido para nunca travar por confirmação de e-mail.
      isLoggedIn = true;
      isGuestLocal = true;
      userName = nomeLimpo;
      xp = 0;
      chapter2Unlocked = false;
      diaAtualDoUsuario = 1;
      temFotoRecusada = false;
      mensagemRecusa = '';
      minhasRespostas.clear();
      await registrarAcesso(nome: nomeLimpo, origem: 'acesso_sem_verificacao');
      notifyListeners();
      return null;
    } catch (e) {
      isLoggedIn = true;
      isGuestLocal = true;
      userName = nomeLimpo;
      await registrarAcesso(nome: nomeLimpo, origem: 'acesso_local');
      notifyListeners();
      return null;
    }
  }

  Future<String?> login(String email, String password) async {
    return entrarSemVerificarEmail(
      nome: email.split('@').first,
      email: email,
      password: password,
    );
  }

  Future<String?> criarConta(String email, String password, String name) async {
    return entrarSemVerificarEmail(
      nome: name,
      email: email,
      password: password,
    );
  }

  Future<void> addXp(int amount) async {
    xp += amount;
    notifyListeners();

    final user = supabase.auth.currentUser;
    if (user != null) {
      await supabase.auth.updateUser(
        UserAttributes(
          data: {'name': userName, 'xp': xp, 'chapter2': chapter2Unlocked},
        ),
      );
    }
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
    } catch (_) {}
    isLoggedIn = false;
    isGuestLocal = false;
    userName = '';
    xp = 0;
    chapter2Unlocked = false;

    // Limpeza da memória para evitar bug de tela
    diaAtualDoUsuario = 1;
    temFotoRecusada = false;
    mensagemRecusa = '';
    minhasRespostas.clear();

    notifyListeners();
  }

  // ==========================================
  // 1. PROCESSAMENTO DE APROVAÇÕES BLINDADO
  // ==========================================
  Future<void> processarAprovacoesPendentes(String userId) async {
    try {
      final recemAprovadas = await supabase
          .from('respostas_missoes')
          .select('id, dia_missao')
          .eq('user_id', userId)
          .eq('status', 'aprovada');

      if (recemAprovadas.isNotEmpty) {
        for (var missao in recemAprovadas) {
          await addXp(20);
          await supabase
              .from('respostas_missoes')
              .update({'status': 'concluida'})
              .eq('id', missao['id']);
        }
      }
    } catch (e) {
      print('Erro ao processar aprovações: $e');
    }
  }

  // ==========================================
  // 2. AUDITORIA AUTOMÁTICA DE XP (SEGURO ANTI-TRAVAMENTO)
  // ==========================================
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
        final user = supabase.auth.currentUser;
        if (user != null) {
          await supabase.auth.updateUser(
            UserAttributes(
              data: {'name': userName, 'xp': xp, 'chapter2': chapter2Unlocked},
            ),
          );
        }
      }
    } catch (e) {
      print('Erro na auditoria de XP: $e');
    }
  }

  Future<void> verificarRecusas(String userId) async {
    try {
      final recusadas = await supabase
          .from('respostas_missoes')
          .select('dia_missao')
          .eq('user_id', userId)
          .eq('status', 'recusada');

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
      print('Erro ao verificar recusas: $e');
    }
  }

  // ==========================================
  // 3. MOTOR DE DIAS BLINDADO (RECONHECE 'APROVADA' NA HORA)
  // ==========================================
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

      final Map<int, int> feitasPorDia = {};
      final Map<int, DateTime> ultimaRespostaDoDia = {};

      for (var resp in respostas) {
        minhasRespostas[resp['pergunta']] = resp;

        // Aceita concluida ou aprovada instantaneamente
        if (resp['status'] == 'concluida' || resp['status'] == 'aprovada') {
          final int dia = resp['dia_missao'];
          final DateTime data = DateTime.parse(resp['created_at']).toLocal();

          feitasPorDia[dia] = (feitasPorDia[dia] ?? 0) + 1;

          if (ultimaRespostaDoDia[dia] == null ||
              data.isAfter(ultimaRespostaDoDia[dia]!)) {
            ultimaRespostaDoDia[dia] = data;
          }
        }
      }

      await _auditarECorrigirXp(respostas);

      int diaCalculado = 1;

      for (int i = 1; i <= 19; i++) {
        final int feitas = feitasPorDia[i] ?? 0;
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
      print('Erro ao calcular a trava dos dias: $e');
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
        if (isGuestLocal || modoTesteDesbloqueado) {
          minhasRespostas[pergunta] = {
            'dia_missao': dia,
            'tipo_missao': 'texto',
            'pergunta': pergunta,
            'resposta_texto': resposta,
            'status': 'concluida',
            'created_at': DateTime.now().toIso8601String(),
          };
          notifyListeners();
          return true;
        }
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
      return false;
    }
  }

  Future<bool> salvarRespostaFoto(int dia, String pergunta, XFile foto) async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        if (isGuestLocal || modoTesteDesbloqueado) {
          minhasRespostas[pergunta] = {
            'dia_missao': dia,
            'tipo_missao': 'foto',
            'pergunta': pergunta,
            'status': 'concluida',
            'created_at': DateTime.now().toIso8601String(),
          };
          notifyListeners();
          return true;
        }
        return false;
      }

      await supabase
          .from('respostas_missoes')
          .delete()
          .eq('user_id', userId)
          .eq('dia_missao', dia)
          .eq('tipo_missao', 'foto');

      final nomeOriginal = foto.name;
      String extensao = 'jpg';
      if (nomeOriginal.contains('.')) {
        extensao = nomeOriginal.split('.').last;
      }

      final caminhoArquivo = '$userId/dia_${dia}_$extensao';
      final bytes = await foto.readAsBytes();

      await supabase.storage.from('fotos_missoes').uploadBinary(
            caminhoArquivo,
            bytes,
            fileOptions: FileOptions(
              contentType: 'image/$extensao',
              upsert: true,
            ),
          );

      final urlFoto =
          supabase.storage.from('fotos_missoes').getPublicUrl(caminhoArquivo);

      await supabase.from('respostas_missoes').insert({
        'user_id': userId,
        'dia_missao': dia,
        'tipo_missao': 'foto',
        'pergunta': pergunta,
        'foto_url': urlFoto,
        'status': 'pendente',
        'categoria': 'memoria_estelar',
        'posicao_mapa': 'estrela_$dia',
      });

      await calcularDiaAtual();
      return true;
    } catch (e) {
      return false;
    }
  }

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
            (e) => {
              'url': e['foto_url'] as String,
              'legenda': e['pergunta'] as String,
              'data': e['created_at'] as String,
            },
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> verificarAlbumLiberado() async {
    if (modoTesteDesbloqueado) return true;
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) {
        return minhasRespostas.containsKey(
          'Escolha uma lembrança para colocar na constelação.',
        );
      }

      final resposta = await supabase
          .from('respostas_missoes')
          .select('id')
          .eq('user_id', userId)
          .eq('pergunta', 'Escolha uma lembrança para colocar na constelação.')
          .limit(1);

      return resposta.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> buscarAcessos() async {
    final List<Map<String, dynamic>> lista = [...acessosLocais];
    try {
      final acessos = await supabase
          .from('registro_acessos')
          .select('user_id, nome, origem, acessado_em')
          .order('acessado_em', ascending: false)
          .limit(50);

      for (final item in acessos) {
        final jaExiste = lista.any(
          (local) =>
              local['nome'] == item['nome'] &&
              local['acessado_em'] == item['acessado_em'],
        );
        if (!jaExiste) {
          lista.add(Map<String, dynamic>.from(item));
        }
      }
    } catch (_) {}
    return lista;
  }

  Future<List<Map<String, dynamic>>> buscarProgressoUsuarios() async {
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select('user_id, dia_missao')
          .order('dia_missao', ascending: false);

      final Map<String, String> nomesPorUid = {};
      final acessos = await buscarAcessos();
      for (final a in acessos) {
        final uid = a['user_id']?.toString();
        final nome = a['nome']?.toString();
        if (uid != null && nome != null && nome.isNotEmpty) {
          nomesPorUid.putIfAbsent(uid, () => nome);
        }
      }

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
        final String idCurto = entry.key.substring(0, 4).toUpperCase();
        listaFinal.add({
          'uid': entry.key,
          'nome': nomesPorUid[entry.key] ?? 'Viajante #$idCurto',
          'dia_atual': entry.value,
        });
      }
      return listaFinal;
    } catch (e) {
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
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> buscarTodasFotosMissoes() async {
    final List<Map<String, dynamic>> resultado = [];
    try {
      final respostas = await supabase
          .from('respostas_missoes')
          .select('id, user_id, dia_missao, pergunta, foto_url, status, created_at')
          .eq('tipo_missao', 'foto')
          .order('created_at', ascending: false);

      resultado.addAll(List<Map<String, dynamic>>.from(respostas));
    } catch (_) {}

    // Ordena deixando as pendentes no topo da galeria de aprovação.
    resultado.sort((a, b) {
      final aPendente = a['status'] == 'pendente' ? 0 : 1;
      final bPendente = b['status'] == 'pendente' ? 0 : 1;
      if (aPendente != bPendente) return aPendente.compareTo(bPendente);
      return (a['dia_missao'] as int? ?? 0).compareTo(b['dia_missao'] as int? ?? 0);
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

      final acessos = await buscarAcessos();
      final Map<String, String> nomesPorUid = {};
      for (final a in acessos) {
        final uid = a['user_id']?.toString();
        final nome = a['nome']?.toString();
        if (uid != null && nome != null && nome.isNotEmpty) {
          nomesPorUid.putIfAbsent(uid, () => nome);
        }
      }

      for (final r in respostas) {
        final item = Map<String, dynamic>.from(r);
        final uid = item['user_id']?.toString();
        item['nome_usuario'] =
            (uid != null ? nomesPorUid[uid] : null) ?? 'Fernanda';
        resultado.add(item);
      }
    } catch (_) {}

    // Inclui eventuais respostas salvas apenas localmente em modo visitante.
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
            'nome_usuario': userName.isNotEmpty ? userName : 'Fernanda',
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
      return false;
    }
  }
}
