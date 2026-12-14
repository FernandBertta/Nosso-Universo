import 'dart:ui';

import 'package:flutter/material.dart';

import '../../services/cloud_service.dart';
import '../../widgets/cosmic_background.dart';
import '../../widgets/mission_components.dart';

class Chapter1Screen extends StatefulWidget {
  const Chapter1Screen({super.key});

  @override
  State<Chapter1Screen> createState() => _Chapter1ScreenState();
}

class _Chapter1ScreenState extends State<Chapter1Screen>
    with SingleTickerProviderStateMixin {
  bool secretFound = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cloud = CloudService();

    return ListenableBuilder(
      listenable: cloud,
      builder: (context, _) {
        final int diaAtualDoUsuario = cloud.diaEfetivo;

        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'Capítulo 1',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            centerTitle: true,
          ),
          body: CosmicPhotoBackground(
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 10.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: ScaleTransition(
                        scale: _pulseAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.amberAccent.withOpacity(0.2),
                                blurRadius: 30,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              'assets/logo.png',
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Nosso Universo',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.amber,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Descobrindo Você',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 40),
                    _buildDayHeader('🌱 DIA 1'),
                    _buildGlassCard(
                      title: 'Detalhes',
                      description:
                          'Qual é uma coisa pequena que você faz e acha que ninguém percebe?',
                      icon: Icons.search,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 1,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Detalhes',
                        pergunta:
                            'Qual é uma coisa pequena que você faz e acha que ninguém percebe?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Sua Essência',
                      description: 'Qual hábito seu combina muito com você?',
                      icon: Icons.fingerprint,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 1,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Sua Essência',
                        pergunta: 'Qual hábito seu combina muito com você?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Missão do Universo',
                      description:
                          'Tire uma foto de algo que representa seu dia hoje.',
                      icon: Icons.camera_alt_outlined,
                      xpReward: 20,
                      isLocked: diaAtualDoUsuario < 1,
                      onTap: () => MissionActions.mostrarOpcoesFoto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Missão do Universo (Dia 1)',
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildDayHeader('🌱 DIA 2'),
                    _buildGlassCard(
                      title: 'Simplicidade',
                      description:
                          'Qual coisa simples faz você pensar “a vida é boa”?',
                      icon: Icons.wb_sunny_outlined,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 2,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Simplicidade',
                        pergunta:
                            'Qual coisa simples faz você pensar “a vida é boa”?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Alegria',
                      description: 'O que sempre consegue melhorar seu humor?',
                      icon: Icons.mood,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 2,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Alegria',
                        pergunta: 'O que sempre consegue melhorar seu humor?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildDayHeader('🌱 DIA 3'),
                    _buildGlassCard(
                      title: 'Lembrança Boa',
                      description: 'Qual elogio você nunca esqueceu?',
                      icon: Icons.favorite_border,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 3,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Lembrança Boa',
                        pergunta: 'Qual elogio você nunca esqueceu?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Raízes',
                      description:
                          'Qual característica sua veio da sua história?',
                      icon: Icons.history_edu,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 3,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Raízes',
                        pergunta:
                            'Qual característica sua veio da sua história?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Missão do Universo',
                      description:
                          'Capture uma coisa pequena que te fez sorrir.',
                      icon: Icons.camera_alt_outlined,
                      xpReward: 20,
                      isLocked: diaAtualDoUsuario < 3,
                      onTap: () => MissionActions.mostrarOpcoesFoto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Missão do Universo (Dia 3)',
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildDayHeader('🌱 DIA 4'),
                    _buildGlassCard(
                      title: 'Sua Melhor Versão',
                      description:
                          'Qual versão sua você mais gosta de lembrar?',
                      icon: Icons.star_border,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 4,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Sua Melhor Versão',
                        pergunta: 'Qual versão sua você mais gosta de lembrar?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Compreensão',
                      description:
                          'Qual coisa você gostaria que as pessoas entendessem melhor sobre você?',
                      icon: Icons.psychology_outlined,
                      xpReward: 15,
                      isLocked: diaAtualDoUsuario < 4,
                      onTap: () => MissionActions.abrirMissaoTexto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Compreensão',
                        pergunta:
                            'Qual coisa você gostaria que as pessoas entendessem melhor sobre você?',
                        accentColor: Colors.amberAccent,
                        buttonColor: const Color(0xFFE94560),
                        buttonTextColor: Colors.white,
                      ),
                    ),
                    _buildGlassCard(
                      title: 'Missão do Universo',
                      description:
                          'Tire uma foto de um lugar onde você se sente bem.',
                      icon: Icons.camera_alt_outlined,
                      xpReward: 20,
                      isLocked: diaAtualDoUsuario < 4,
                      onTap: () => MissionActions.mostrarOpcoesFoto(
                        context: context,
                        diaAtual: diaAtualDoUsuario,
                        titulo: 'Missão do Universo (Dia 4)',
                      ),
                    ),
                    const SizedBox(height: 60),
                    GestureDetector(
                      onTap: () {
                        setState(() => secretFound = true);
                        _mostrarSegredo(context);
                      },
                      child: Center(
                        child: ScaleTransition(
                          scale: _pulseAnimation,
                          child: Icon(
                            Icons.favorite,
                            color: secretFound
                                ? const Color(0xFFE94560)
                                : Colors.white.withOpacity(0.02),
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, bottom: 15),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildGlassCard({
    required String title,
    required String description,
    required IconData icon,
    required int xpReward,
    required bool isLocked,
    required VoidCallback onTap,
  }) {
    final respostaSalva = CloudService().minhasRespostas[description];
    final respostaTexto = respostaSalva?['resposta_texto'];
    final respostaFoto = respostaSalva?['foto_url'];
    final status = respostaSalva?['status'];

    final bool isPendente = status == 'pendente';
    final bool isRecusada = status == 'recusada';
    final bool jaRespondido = respostaSalva != null && !isRecusada;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: (isLocked || jaRespondido)
                  ? () {
                      if (isLocked) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Esta missão ainda não está pronta. Volte amanhã! ⏳',
                            ),
                          ),
                        );
                      }
                    }
                  : onTap,
              highlightColor: Colors.white.withOpacity(0.1),
              splashColor: Colors.white.withOpacity(0.2),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isLocked
                      ? Colors.white.withOpacity(0.03)
                      : Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isRecusada
                        ? Colors.redAccent.withOpacity(0.5)
                        : isPendente
                            ? Colors.amber.withOpacity(0.5)
                            : (jaRespondido
                                ? Colors.green.withOpacity(0.3)
                                : (isLocked
                                    ? Colors.white.withOpacity(0.02)
                                    : Colors.white.withOpacity(0.1))),
                    width:
                        (jaRespondido || isPendente || isRecusada) ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: -5,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isLocked
                                ? Colors.transparent
                                : Colors.amberAccent.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isRecusada
                                ? Icons.refresh
                                : (jaRespondido
                                    ? Icons.check_circle
                                    : (isLocked ? Icons.lock_outline : icon)),
                            color: isRecusada
                                ? Colors.redAccent
                                : (jaRespondido
                                    ? Colors.green
                                    : (isLocked
                                        ? Colors.white24
                                        : Colors.amberAccent)),
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: TextStyle(
                                  color:
                                      isLocked ? Colors.white38 : Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                description,
                                style: TextStyle(
                                  color: isLocked
                                      ? Colors.white24
                                      : Colors.white70,
                                  fontSize: 13,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!isLocked &&
                            !jaRespondido &&
                            !isRecusada &&
                            !isPendente)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE94560).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '+$xpReward XP',
                              style: const TextStyle(
                                color: Color(0xFFE94560),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (respostaSalva != null) ...[
                      const SizedBox(height: 15),
                      const Divider(color: Colors.white12),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(
                            isRecusada
                                ? Icons.error_outline
                                : (isPendente
                                    ? Icons.hourglass_empty
                                    : Icons.check),
                            color: isRecusada
                                ? Colors.redAccent
                                : (isPendente ? Colors.amber : Colors.green),
                            size: 14,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            isRecusada
                                ? 'Memória não reconhecida. Toque para tentar novamente.'
                                : (isPendente
                                    ? 'Aguardando aprovação...'
                                    : 'Resposta:'),
                            style: TextStyle(
                              color: isRecusada
                                  ? Colors.redAccent
                                  : (isPendente ? Colors.amber : Colors.green),
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (!isRecusada) ...[
                        if (respostaTexto != null && respostaTexto.isNotEmpty)
                          Text(
                            '"$respostaTexto"',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        if (respostaFoto != null && respostaFoto.isNotEmpty)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              respostaFoto,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarSegredo(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: AlertDialog(
          backgroundColor: const Color(0xFF161B2E).withOpacity(0.9),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: BorderSide(
              color: const Color(0xFFE94560).withOpacity(0.5),
            ),
          ),
          title: const Center(
            child: Icon(Icons.favorite, color: Color(0xFFE94560), size: 50),
          ),
          content: const Text(
            '"Se você encontrou isso...\nEu queria dizer que você deixa meus dias muito melhores."',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontStyle: FontStyle.italic,
              fontSize: 18,
              height: 1.6,
            ),
          ),
          actions: [
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'Guardar Lembrança',
                  style: TextStyle(
                    color: Color(0xFFE94560),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
