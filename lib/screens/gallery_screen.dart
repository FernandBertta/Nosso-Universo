import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Galeria que carrega dinamicamente os arquivos PNG da pasta `assets/`.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  late final Future<List<String>> _fotosFuture;

  @override
  void initState() {
    super.initState();
    _fotosFuture = _carregarPngsAssets();
  }

  Future<List<String>> _carregarPngsAssets() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final todosAssets = manifest.listAssets();

    final pngs = todosAssets
        .where(
          (caminho) =>
              caminho.startsWith('assets/') &&
              caminho.toLowerCase().endsWith('.png'),
        )
        .toList();

    final apenasGaleria = pngs
        .where(
          (caminho) =>
              caminho.toLowerCase() != 'assets/logo.png' &&
              caminho.toLowerCase() != 'assets/pedido.png',
        )
        .toList();

    final listaFinal = apenasGaleria.isNotEmpty ? apenasGaleria : pngs;
    listaFinal.sort(_compararNatural);
    return listaFinal;
  }

  int _compararNatural(String a, String b) {
    final nomeA = a.split('/').last;
    final nomeB = b.split('/').last;
    final numA = int.tryParse(nomeA.replaceAll(RegExp(r'[^0-9]'), ''));
    final numB = int.tryParse(nomeB.replaceAll(RegExp(r'[^0-9]'), ''));

    if (numA != null && numB != null && numA != numB) {
      return numA.compareTo(numB);
    }
    return nomeA.compareTo(nomeB);
  }

  void _abrirVisualizador(List<String> fotos, int indiceInicial) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => _FotoTelaCheiaScreen(
          fotos: fotos,
          indiceInicial: indiceInicial,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _fotosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.amberAccent),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Não foi possível carregar as imagens PNG da pasta assets.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8)),
              ),
            ),
          );
        }

        final fotos = snapshot.data ?? [];
        if (fotos.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Nenhum arquivo PNG encontrado na pasta assets.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Galeria de Memórias',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${fotos.length} fotos PNG',
                      style: const TextStyle(
                        color: Colors.amberAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                itemCount: fotos.length,
                itemBuilder: (context, index) {
                  final caminho = fotos[index];
                  final nomeArquivo = caminho.split('/').last;

                  return GestureDetector(
                    onTap: () => _abrirVisualizador(fotos, index),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.15),
                        ),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                caminho,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            nomeArquivo,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FotoTelaCheiaScreen extends StatefulWidget {
  final List<String> fotos;
  final int indiceInicial;

  const _FotoTelaCheiaScreen({
    required this.fotos,
    required this.indiceInicial,
  });

  @override
  State<_FotoTelaCheiaScreen> createState() => _FotoTelaCheiaScreenState();
}

class _FotoTelaCheiaScreenState extends State<_FotoTelaCheiaScreen> {
  late final PageController _pageController;
  late int _indiceAtual;

  @override
  void initState() {
    super.initState();
    _indiceAtual = widget.indiceInicial;
    _pageController = PageController(initialPage: widget.indiceInicial);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nomeAtual = widget.fotos[_indiceAtual].split('/').last;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.7),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '$nomeAtual (${_indiceAtual + 1}/${widget.fotos.length})',
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.fotos.length,
        onPageChanged: (novoIndice) {
          setState(() => _indiceAtual = novoIndice);
        },
        itemBuilder: (context, index) {
          return InteractiveViewer(
            minScale: 0.8,
            maxScale: 4.0,
            child: Center(
              child: Image.asset(
                widget.fotos[index],
                fit: BoxFit.contain,
              ),
            ),
          );
        },
      ),
    );
  }
}
