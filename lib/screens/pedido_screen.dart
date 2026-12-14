import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../services/cloud_service.dart';
import '../theme/glass_container.dart';
import '../widgets/cosmic_background.dart';

class PedidoScreen extends StatefulWidget {
  final Future<void> Function()? onAceitar;
  final bool habilitarVideo;

  const PedidoScreen({
    super.key,
    this.onAceitar,
    this.habilitarVideo = true,
  });

  @override
  State<PedidoScreen> createState() => _PedidoScreenState();
}

class _PedidoScreenState extends State<PedidoScreen>
    with TickerProviderStateMixin {
  static const String _mensagemFinal =
      'Missão concluída. '
      'Saber que tenho você ao meu lado é a maior certeza de que tomei a decisão certa. '
      'Sou muito grata por ter sido escolhida por você, e te garanto que essa foi apenas a primeira de muitas alegrias que vamos viver. '
      'Acredito no nosso futuro e estou pronta para construir a nossa família e ver tudo dar certo. '
      'Você é uma mulher incrível, linda, inteligente e admirável em cada detalhe. Escolho você hoje e sempre. Te amo, linda.';

  static const Color _ouroCosmico = Color(0xFFFFD700);
  static const Color _rosaEstelar = Color(0xFFE94560);
  static const Color _roxoNebulosa = Color(0xFF3A1C71);
  static const Color _azulProfundo = Color(0xFF090D16);

  static const List<String> _fotos3D = [
    'assets/3.png',
    'assets/4.png',
    'assets/6.png',
    'assets/8.png',
    'assets/9.png',
    'assets/11.png',
    'assets/15.png',
    'assets/17.png',
    'assets/18.png',
    'assets/1.png',
    'assets/logo.png',
  ];

  static const double _naoLargura = 128;
  static const double _naoAltura = 52;
  static const double _simLargura = 160;
  static const double _simAltura = 54;

  final Random _random = Random();
  late final AnimationController _heartController;
  late final AnimationController _cosmosController;
  late final PageController _pageController;

  Timer? _carrosselTimer;
  int _fotoAtual = 0;

  VideoPlayerController? _videoController;
  bool _videoInicializado = false;
  bool _videoComSom = true;

  double? _naoLeft;
  double? _naoTop;
  bool _aceito = false;

  @override
  void initState() {
    super.initState();
    _heartController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _cosmosController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _pageController = PageController();

    if (widget.habilitarVideo) {
      _inicializarVideo();
    }
  }

  void _iniciarCarrossel3D() {
    _carrosselTimer?.cancel();
    if (_fotos3D.length <= 1) return;

    _carrosselTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_aceito || !_pageController.hasClients) return;
      final proximo = (_fotoAtual + 1) % _fotos3D.length;
      _pageController.animateToPage(
        proximo,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  Future<void> _inicializarVideo() async {
    try {
      final controller = VideoPlayerController.asset('assets/Pedido.mp4');
      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() {
        _videoController = controller;
        _videoInicializado = true;
      });

      if (_aceito) {
        await controller.setVolume(_videoComSom ? 1.0 : 0.0);
        await controller.play();
      }
    } catch (e) {
      debugPrint('Erro ao carregar vídeo assets/Pedido.mp4: $e');
    }
  }

  @override
  void dispose() {
    _carrosselTimer?.cancel();
    _pageController.dispose();
    _videoController?.dispose();
    _heartController.dispose();
    _cosmosController.dispose();
    super.dispose();
  }

  void _esquivar(Size arena) {
    if (_aceito) return;

    const margem = 12.0;
    final maxLeft = max(margem, arena.width - _naoLargura - margem);
    final maxTop = max(margem, arena.height - _naoAltura - margem);

    final simRect = Rect.fromLTWH(
      (arena.width - _simLargura) / 2 - 16,
      8,
      _simLargura + 32,
      _simAltura + 24,
    );

    double novoLeft = _naoLeft ?? margem;
    double novoTop = _naoTop ?? maxTop;

    for (int tentativa = 0; tentativa < 25; tentativa++) {
      final candidatoLeft =
          margem + _random.nextDouble() * max(1, maxLeft - margem);
      final candidatoTop =
          margem + _random.nextDouble() * max(1, maxTop - margem);

      final candidatoRect = Rect.fromLTWH(
        candidatoLeft,
        candidatoTop,
        _naoLargura,
        _naoAltura,
      );

      final longeDoSim = !candidatoRect.overlaps(simRect);
      final longeDoAtual = _naoLeft == null ||
          _naoTop == null ||
          (Offset(candidatoLeft, candidatoTop) - Offset(_naoLeft!, _naoTop!))
                  .distance >
              70;

      if (longeDoSim && longeDoAtual) {
        novoLeft = candidatoLeft;
        novoTop = candidatoTop;
        break;
      }

      if (longeDoSim) {
        novoLeft = candidatoLeft;
        novoTop = candidatoTop;
      }
    }

    setState(() {
      _naoLeft = novoLeft;
      _naoTop = novoTop;
    });
  }

  Future<void> _aoClicarSim() async {
    if (_aceito) return;
    setState(() => _aceito = true);
    _iniciarCarrossel3D();

    if (_videoController != null && _videoInicializado) {
      try {
        await _videoController!.setVolume(_videoComSom ? 1.0 : 0.0);
        await _videoController!.play();
      } catch (_) {}
    }

    if (widget.onAceitar != null) {
      await widget.onAceitar!();
      return;
    }

    await CloudService().salvarRespostaTexto(
      20,
      'Pedido Final: Namora comigo',
      'SIM ❤️',
    );
  }

  Future<void> _alternarReproducao() async {
    final controller = _videoController;
    if (controller == null || !_videoInicializado) return;

    if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
    if (mounted) setState(() {});
  }

  Future<void> _alternarSom() async {
    final controller = _videoController;
    if (controller == null || !_videoInicializado) return;

    _videoComSom = !_videoComSom;
    await controller.setVolume(_videoComSom ? 1.0 : 0.0);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: _ouroCosmico),
      ),
      body: CosmicPhotoBackground(
        imagePath: 'assets/pedido.png',
        overlayOpacity: 0.45,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.35),
                      radius: 1.25,
                      colors: [
                        _roxoNebulosa.withValues(alpha: 0.22),
                        _azulProfundo.withValues(alpha: 0.48),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _cosmosController,
                  builder: (context, _) {
                    return CustomPaint(
                      painter: _Estrelas3DPainter(
                        progresso: _cosmosController.value,
                        corEstrela: _ouroCosmico,
                      ),
                    );
                  },
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: _aceito ? _buildCelebracao() : _buildPergunta(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPergunta() {
    return Column(
      key: const ValueKey('pergunta'),
      children: [
        const SizedBox(height: 12),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _ouroCosmico.withValues(alpha: 0.16),
                blurRadius: 24,
                spreadRadius: 1,
              ),
            ],
          ),
          child: GlassContainer(
            padding: 24,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: Tween<double>(begin: 0.92, end: 1.08).animate(
                    CurvedAnimation(
                      parent: _heartController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _rosaEstelar.withValues(alpha: 0.55),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite,
                      color: _rosaEstelar,
                      size: 52,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  '✦ Nosso Universo em Cada Estrela ✦',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _ouroCosmico,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Você encontrou todas as estrelas.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Nosso caminho começa aqui',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.amberAccent,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Namora comigo, linda 💐 ?',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                    shadows: [
                      Shadow(
                        color: _ouroCosmico.withValues(alpha: 0.35),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final arena = Size(constraints.maxWidth, constraints.maxHeight);
              final simLeft = max(0.0, (arena.width - _simLargura) / 2);
              final naoLeftInicial = max(
                12.0,
                (arena.width - _naoLargura) / 2,
              );
              final naoTopInicial = min(
                max(88.0, arena.height * 0.42),
                max(88.0, arena.height - _naoAltura - 12),
              );

              return Stack(
                children: [
                  Positioned(
                    left: simLeft,
                    top: 12,
                    width: _simLargura,
                    height: _simAltura,
                    child: ElevatedButton.icon(
                      onPressed: _aoClicarSim,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _rosaEstelar,
                        foregroundColor: Colors.white,
                        elevation: 10,
                        shadowColor: _rosaEstelar.withValues(alpha: 0.65),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                          side: BorderSide(
                            color: _ouroCosmico.withValues(alpha: 0.65),
                            width: 1.2,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome, size: 19),
                      label: const Text(
                        'Sim',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 140),
                    curve: Curves.easeOutCubic,
                    left: _naoLeft ?? naoLeftInicial,
                    top: _naoTop ?? naoTopInicial,
                    width: _naoLargura,
                    height: _naoAltura,
                    child: MouseRegion(
                      onEnter: (_) => _esquivar(arena),
                      onHover: (_) => _esquivar(arena),
                      child: Listener(
                        onPointerDown: (_) => _esquivar(arena),
                        child: OutlinedButton(
                          onPressed: () => _esquivar(arena),
                          style: OutlinedButton.styleFrom(
                            backgroundColor:
                                Colors.black.withValues(alpha: 0.45),
                            foregroundColor: Colors.white70,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            'Não',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGaleria3D() {
    if (_fotos3D.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          '✦ 3D • NOSSAS MEMÓRIAS ✦',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _ouroCosmico,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 230,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _ouroCosmico.withValues(alpha: 0.55),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: _roxoNebulosa.withValues(alpha: 0.5),
                blurRadius: 22,
                spreadRadius: 1,
              ),
              BoxShadow(
                color: _ouroCosmico.withValues(alpha: 0.18),
                blurRadius: 16,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: _fotos3D.length,
                  onPageChanged: (index) {
                    if (mounted) setState(() => _fotoAtual = index);
                  },
                  itemBuilder: (context, index) {
                    return Image.asset(
                      _fotos3D[index],
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: _azulProfundo,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.auto_awesome,
                          color: _ouroCosmico,
                          size: 36,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  left: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      onPressed: () {
                        final anterior =
                            (_fotoAtual - 1 + _fotos3D.length) % _fotos3D.length;
                        _pageController.animateToPage(
                          anterior,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.45),
                      ),
                      icon: const Icon(
                        Icons.chevron_left,
                        color: _ouroCosmico,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: IconButton(
                      onPressed: () {
                        final proximo = (_fotoAtual + 1) % _fotos3D.length;
                        _pageController.animateToPage(
                          proximo,
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      },
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.45),
                      ),
                      icon: const Icon(
                        Icons.chevron_right,
                        color: _ouroCosmico,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          children: List.generate(_fotos3D.length, (index) {
            final ativa = index == _fotoAtual;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: ativa ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: ativa
                    ? _ouroCosmico
                    : Colors.white.withValues(alpha: 0.35),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCelebracao() {
    final controller = _videoController;

    return Center(
      key: const ValueKey('celebracao'),
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _ouroCosmico.withValues(alpha: 0.2),
                  blurRadius: 28,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: GlassContainer(
              padding: 24,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.9, end: 1.12).animate(
                      CurvedAnimation(
                        parent: _heartController,
                        curve: Curves.easeInOut,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: _rosaEstelar.withValues(alpha: 0.6),
                            blurRadius: 22,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: _rosaEstelar,
                        size: 56,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    '✦ CONSTELAÇÃO COMPLETA ✦',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _ouroCosmico,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    _mensagemFinal,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildGaleria3D(),
                  if (_videoInicializado && controller != null) ...[
                    const SizedBox(height: 22),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: _ouroCosmico.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            GestureDetector(
                              onTap: _alternarReproducao,
                              child: AspectRatio(
                                aspectRatio: controller.value.aspectRatio > 0
                                    ? controller.value.aspectRatio
                                    : 16 / 9,
                                child: VideoPlayer(controller),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: _alternarReproducao,
                                    style: IconButton.styleFrom(
                                      backgroundColor:
                                          Colors.black.withValues(alpha: 0.55),
                                    ),
                                    icon: Icon(
                                      controller.value.isPlaying
                                          ? Icons.pause
                                          : Icons.play_arrow,
                                      color: _ouroCosmico,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  IconButton(
                                    onPressed: _alternarSom,
                                    style: IconButton.styleFrom(
                                      backgroundColor:
                                          Colors.black.withValues(alpha: 0.55),
                                    ),
                                    icon: Icon(
                                      _videoComSom
                                          ? Icons.volume_up
                                          : Icons.volume_off,
                                      color: _ouroCosmico,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        _carrosselTimer?.cancel();
                        _videoController?.pause();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amberAccent,
                        foregroundColor: Colors.black,
                        elevation: 6,
                        shadowColor: _ouroCosmico.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Nosso Futuro',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Estrelas3DPainter extends CustomPainter {
  final double progresso;
  final Color corEstrela;

  const _Estrelas3DPainter({
    required this.progresso,
    required this.corEstrela,
  });

  static const List<List<double>> _estrelas = [
    [0.12, 0.16, 1.8, 0.0, 0.6],
    [0.28, 0.09, 2.5, 1.2, 1.0],
    [0.74, 0.14, 2.0, 2.1, 0.8],
    [0.88, 0.24, 1.6, 0.7, 0.5],
    [0.18, 0.42, 2.3, 3.0, 0.9],
    [0.82, 0.48, 2.6, 1.8, 1.1],
    [0.09, 0.72, 1.7, 2.5, 0.7],
    [0.91, 0.76, 2.2, 0.4, 0.9],
    [0.36, 0.86, 1.5, 1.5, 0.6],
    [0.65, 0.88, 2.4, 2.8, 1.0],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final anguloBase = progresso * 2 * pi;

    for (final estrela in _estrelas) {
      final baseX = estrela[0] * size.width;
      final baseY = estrela[1] * size.height;
      final raio = estrela[2];
      final fase = estrela[3];
      final profundidade = estrela[4];

      final deslocX = cos(anguloBase + fase) * 5.0 * profundidade;
      final deslocY = sin(anguloBase + fase) * 4.0 * profundidade;
      final brilho =
          (0.35 + 0.65 * (0.5 + 0.5 * sin(anguloBase * 2 + fase))).clamp(0.2, 1.0);

      final paint = Paint()
        ..color = corEstrela.withValues(alpha: brilho * 0.85)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2);

      canvas.drawCircle(
        Offset(baseX + deslocX, baseY + deslocY),
        raio * (0.85 + 0.25 * profundidade),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Estrelas3DPainter oldDelegate) {
    return oldDelegate.progresso != progresso ||
        oldDelegate.corEstrela != corEstrela;
  }
}