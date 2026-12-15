import 'package:flutter/material.dart';

import '../services/cloud_service.dart';
import '../widgets/admin_access_dialog.dart';
import '../widgets/cosmic_background.dart';
import 'chapters/chapter_1_screen.dart';
import 'chapters/chapter_2_screen.dart';
import 'chapters/chapter_3_screen.dart';
import 'chapters/chapter_4_screen.dart';
import 'chapters/chapter_5_screen.dart';
import 'gallery_screen.dart';
import 'login_screen.dart';
import 'wishlist_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _abaAtual = 0;

  static const List<String> _fotosGaleria = [
    'assets/1.png',
    'assets/2.png',
    'assets/3.png',
    'assets/4.png',
    'assets/5.png',
    'assets/6.png',
    'assets/7.png',
    'assets/8.png',
    'assets/9.png',
    'assets/10.png',
    'assets/11.png',
    'assets/12.png',
    'assets/15.png',
    'assets/16.png',
    'assets/17.png',
    'assets/18.png',
  ];

  @override
  Widget build(BuildContext context) {
    final cloud = CloudService();

    return ListenableBuilder(
      listenable: cloud,
      builder: (context, _) {
        const int xpCap2 = 50;
        const int xpCap3 = 150;
        const int xpCap4 = 250;
        const int xpFinal = 400;

        // Modo de testes desativado para uso normal/produção
        const bool liberarTudo = false;
        final bool chapter2Liberado = liberarTudo || cloud.xp >= xpCap2;
        final bool chapter3Liberado = liberarTudo || cloud.xp >= xpCap3;
        final bool chapter4Liberado = liberarTudo || cloud.xp >= xpCap4;
        final bool finalLiberado = liberarTudo || cloud.xp >= xpFinal;

        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.black.withValues(alpha: 0.25),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.logout, color: Colors.white70),
              onPressed: () async {
                await cloud.logout();
                if (context.mounted) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                }
              },
            ),
            title: GestureDetector(
              onTap: () => abrirAcessoAdmin(context),
              onLongPress: () => abrirAcessoAdmin(context),
              child: const Text(
                'Nosso Universo',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            centerTitle: true,
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 20),
                  child: Text(
                    '🌟 ${cloud.xp} XP',
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: CosmicPhotoBackground(
            child: SafeArea(
              child: IndexedStack(
                index: _abaAtual,
                children: [
                  _buildJornada(
                    context: context,
                    cloud: cloud,
                    xpCap2: xpCap2,
                    xpCap3: xpCap3,
                    xpCap4: xpCap4,
                    xpFinal: xpFinal,
                    chapter2Liberado: chapter2Liberado,
                    chapter3Liberado: chapter3Liberado,
                    chapter4Liberado: chapter4Liberado,
                    finalLiberado: finalLiberado,
                  ),
                  const GalleryScreen(),
                ],
              ),
            ),
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _abaAtual,
            onTap: (indice) => setState(() => _abaAtual = indice),
            backgroundColor: Colors.black.withValues(alpha: 0.65),
            selectedItemColor: Colors.amberAccent,
            unselectedItemColor: Colors.white54,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.auto_awesome),
                label: 'Jornada',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.photo_library_outlined),
                activeIcon: Icon(Icons.photo_library),
                label: 'Galeria',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildJornada({
    required BuildContext context,
    required CloudService cloud,
    required int xpCap2,
    required int xpCap3,
    required int xpCap4,
    required int xpFinal,
    required bool chapter2Liberado,
    required bool chapter3Liberado,
    required bool chapter4Liberado,
    required bool finalLiberado,
  }) {
    final nomeUsuario =
        cloud.userName.isNotEmpty ? cloud.userName : 'Viajante';

    return RefreshIndicator(
      color: const Color(0xFFE94560),
      backgroundColor: const Color(0xFF161B2E),
      onRefresh: () async {
        await cloud.calcularDiaAtual();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (cloud.temFotoRecusada)
              Container(
                margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.2),
                  border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.5),
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: Colors.redAccent),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text(
                        cloud.mensagemRecusa,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
              child: Text(
                'Constelação de $nomeUsuario',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.16),
                ),
              ),
              child: _CarrosselGaleria3D(
                fotos: _fotosGaleria,
                onAbrirGaleria: () => setState(() => _abaAtual = 1),
              ),
            ),
            const SizedBox(height: 30),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Conquistas',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildConquista(
                    Icons.rocket_launch,
                    'Início',
                    cloud.xp >= 10,
                  ),
                  _buildConquista(
                    Icons.landscape,
                    'Exploradora',
                    chapter2Liberado,
                  ),
                  _buildConquista(
                    Icons.photo_album,
                    'Memórias',
                    chapter3Liberado,
                  ),
                  _buildConquista(
                    Icons.auto_awesome,
                    'Portal',
                    finalLiberado,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildWishlistCard(context: context, cloud: cloud),
            ),
            const SizedBox(height: 40),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'A Jornada',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _buildChapterCard(
                    context: context,
                    title: 'Capítulo 1: O Despertar',
                    description: 'Sua jornada começa aqui.',
                    icon: Icons.rocket_launch,
                    isLocked: false,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Chapter1Screen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildChapterCard(
                    context: context,
                    title: 'Capítulo 2: Estrelas Escondidas',
                    description: chapter2Liberado
                        ? 'O caminho foi aberto.'
                        : 'Bloqueado. A jornada ainda está no início.',
                    icon: Icons.landscape,
                    isLocked: !chapter2Liberado,
                    requiredXp: xpCap2,
                    onTap: () {
                      if (chapter2Liberado) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Chapter2Screen(),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildChapterCard(
                    context: context,
                    title: 'Capítulo 3: Nossa História',
                    description: chapter3Liberado
                        ? 'O caminho foi aberto.'
                        : 'Ainda não descoberto.',
                    icon: Icons.favorite,
                    isLocked: !chapter3Liberado,
                    requiredXp: xpCap3,
                    onTap: () {
                      if (chapter3Liberado) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Chapter3Screen(),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildChapterCard(
                    context: context,
                    title: 'Capítulo 4: Futuro',
                    description: chapter4Liberado
                        ? 'O caminho foi aberto.'
                        : 'Bloqueado. Construa mais o presente.',
                    icon: Icons.nights_stay,
                    isLocked: !chapter4Liberado,
                    requiredXp: xpCap4,
                    onTap: () {
                      if (chapter4Liberado) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Chapter4Screen(),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 15),
                  _buildChapterCard(
                    context: context,
                    title: 'Capítulo 5: O Portal',
                    description: finalLiberado
                        ? 'O destino final aguarda.'
                        : 'O portal permanece selado.',
                    icon: Icons.auto_awesome,
                    isLocked: !finalLiberado,
                    requiredXp: xpFinal,
                    onTap: () {
                      if (finalLiberado) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Chapter5Screen(),
                          ),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 40),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'By Fernanda Berta ',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          letterSpacing: 1,
                        ),
                      ),
                      Icon(
                        Icons.favorite,
                        color: Color(0xFFE94560),
                        size: 14,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
 bool mostrarListaDesejos = false;
  Widget _buildWishlistCard({
    required BuildContext context,
    required CloudService cloud,
  }) {
    return Visibility (
    visible: mostrarListaDesejos,
    child: GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const WishlistScreen(coupleId: 'padrao'),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
            width: 1.2,
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.star_border_rounded,
              color: Colors.amberAccent,
              size: 36,
            ),
            SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lista de Desejos',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Planos, viagens e sonhos compartilhados.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white54,
              size: 16,
            ),
          ],
        ),
      ),
    ));
  }

  Widget _buildConquista(IconData icon, String nome, bool liberada) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: liberada
                ? Colors.amber.withValues(alpha: 0.14)
                : Colors.white.withValues(alpha: 0.04),
            shape: BoxShape.circle,
            border: Border.all(
              color: liberada ? Colors.amber : Colors.white12,
              width: 2,
            ),
            boxShadow: liberada
                ? [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.2),
                      blurRadius: 15,
                    ),
                  ]
                : [],
          ),
          child: Icon(
            icon,
            color: liberada ? Colors.amber : Colors.white24,
            size: 28,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          nome,
          style: TextStyle(
            color: liberada ? Colors.white : Colors.white38,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildChapterCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required bool isLocked,
    required VoidCallback onTap,
    int? requiredXp,
  }) {
    return GestureDetector(
      onTap: isLocked
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Junte $requiredXp XP para liberar este capítulo! 🌟',
                  ),
                ),
              );
            }
          : onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isLocked
              ? Colors.black.withValues(alpha: 0.28)
              : Colors.black.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isLocked
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.22),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isLocked ? Icons.lock : icon,
              color: isLocked ? Colors.white24 : Colors.amberAccent,
              size: 36,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isLocked ? Colors.white38 : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: TextStyle(
                      color: isLocked ? Colors.white24 : Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (!isLocked)
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.white54,
                size: 16,
              )
            else if (requiredXp != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.white38, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '$requiredXp XP',
                      style: const TextStyle(
                        color: Colors.white38,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CarrosselGaleria3D extends StatefulWidget {
  final List<String> fotos;
  final VoidCallback onAbrirGaleria;

  const _CarrosselGaleria3D({
    required this.fotos,
    required this.onAbrirGaleria,
  });

  @override
  State<_CarrosselGaleria3D> createState() => _CarrosselGaleria3DState();
}

class _CarrosselGaleria3DState extends State<_CarrosselGaleria3D> {
  late final PageController _controller;
  double _paginaAtual = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: 0.42)
      ..addListener(() {
        if (mounted) {
          setState(() {
            _paginaAtual = _controller.page ?? 0.0;
          });
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: PageView.builder(
        controller: _controller,
        physics: const BouncingScrollPhysics(),
        itemCount: widget.fotos.length,
        itemBuilder: (context, index) {
          final distancia = (index - _paginaAtual).abs().clamp(0.0, 2.0);
          final escala = (1.0 - (distancia * 0.22)).clamp(0.68, 1.0);
          final rotacaoY = (index - _paginaAtual) * -0.22;
          final opacidade = (1.0 - (distancia * 0.30)).clamp(0.45, 1.0);
          final centralizado = distancia < 0.35;

          return Center(
            child: Opacity(
              opacity: opacidade,
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0014)
                  ..rotateY(rotacaoY)
                  ..scale(escala),
                child: GestureDetector(
                  onTap: () {
                    if (centralizado) {
                      widget.onAbrirGaleria();
                    } else {
                      _controller.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                      );
                    }
                  },
                  child: Container(
                    width: 150,
                    height: 170,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: centralizado
                            ? Colors.amberAccent
                            : Colors.white24,
                        width: centralizado ? 2 : 1,
                      ),
                      boxShadow: centralizado
                          ? [
                              BoxShadow(
                                color: Colors.amberAccent.withValues(
                                  alpha: 0.25,
                                ),
                                blurRadius: 14,
                              ),
                            ]
                          : [],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.asset(
                      widget.fotos[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}