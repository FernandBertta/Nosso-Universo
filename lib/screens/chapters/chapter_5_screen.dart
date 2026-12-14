import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../services/cloud_service.dart';
import '../../widgets/cosmic_background.dart';
import '../../widgets/mission_components.dart';
import '../gallery_screen.dart';
import '../pedido_screen.dart';

class Chapter5Screen extends StatefulWidget {
  const Chapter5Screen({super.key});

  @override
  State<Chapter5Screen> createState() => _Chapter5ScreenState();
}

class _Chapter5ScreenState extends State<Chapter5Screen> {
  List<Map<String, dynamic>> albumDeFotos = [];
  bool carregandoAlbum = true;
  bool albumLiberado = false;
  bool pedidoLiberado = false;

  int get diaAtualDoUsuario => CloudService().diaAtualDoUsuario;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final liberado = await CloudService().verificarAlbumLiberado();
    final fotos = await CloudService().buscarFotosDoUsuario();
    if (mounted) {
      setState(() {
        albumLiberado = liberado;
        albumDeFotos = fotos;
        carregandoAlbum = false;
      });
    }
  }

  String _formatarData(String isoString) {
    try {
      final DateTime data = DateTime.parse(isoString).toLocal();
      return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
    } catch (e) {
      return '';
    }
  }

  Future<void> _abrirConstelacao() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.black.withValues(alpha: 0.25),
            elevation: 0,
            iconTheme: const IconThemeData(color: Colors.white),
            title: const Text(
              'A Constelação',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            centerTitle: true,
          ),
          body: const CosmicPhotoBackground(
            child: SafeArea(child: GalleryScreen()),
          ),
        ),
      ),
    );

    if (!albumLiberado) {
      final sucesso = await CloudService().salvarRespostaTexto(
        diaAtualDoUsuario,
        'Escolha uma lembrança para colocar na constelação.',
        'Constelação formada com todas as nossas memórias.',
      );
      if (sucesso && mounted) {
        await CloudService().addXp(15);
        await _carregarDados();
      }
    }
  }

  Future<void> _abrirPedido() async {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Sincronizando portal com os servidores estelares... 📡✨',
        ),
        backgroundColor: Colors.indigo,
        duration: Duration(seconds: 2),
      ),
    );

    DateTime agora;
    try {
      final response = await http.get(
        Uri.parse(
          'https://timeapi.io/api/Time/current/zone?timeZone=America/Sao_Paulo',
        ),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        agora = DateTime.parse(data['dateTime']);
      } else {
        agora = DateTime.now();
      }
    } catch (e) {
      agora = DateTime.now();
    }

    // TRAVA BLINDADA - DIA 01/01/2027 (ignorada no modo de testes)
    final dataLiberacao = DateTime(2027, 1, 1);

    if (!CloudService.modoTesteDesbloqueado && agora.isBefore(dataLiberacao)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              'O alinhamento estelar final ocorrerá apenas em 01/01/2027! O portal permanece selado até lá... ⏳✨',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: Colors.deepPurpleAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Destrancando a última estrela do universo... 🌌'),
          backgroundColor: Color(0xFFE94560),
          duration: Duration(seconds: 3),
        ),
      );
    }

    await Future.delayed(const Duration(milliseconds: 1800));

    if (mounted) {
      setState(() {
        pedidoLiberado = true;
      });
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const PedidoScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cloud = CloudService();

    return ListenableBuilder(
      listenable: cloud,
      builder: (context, _) {
        final int diaAtual = cloud.diaEfetivo;

        void abrirTexto(String titulo, String pergunta) {
          MissionActions.abrirMissaoTexto(
            context: context,
            diaAtual: diaAtual,
            titulo: titulo,
            pergunta: pergunta,
            accentColor: Colors.amber,
            buttonColor: Colors.amber,
            buttonTextColor: Colors.black,
            successMessage: 'Memória selada no portal! +15 XP ✨',
            onSaved: _carregarDados,
          );
        }

        void abrirFoto(String titulo) {
          MissionActions.mostrarOpcoesFoto(
            context: context,
            diaAtual: diaAtual,
            titulo: titulo,
          );
        }

        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: const Text(
              'Capítulo 5',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            centerTitle: true,
          ),
          body: CosmicPhotoBackground(
            child: SafeArea(
              child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.auto_awesome, color: Colors.amber, size: 40),
                const SizedBox(height: 10),
                const Text(
                  'O Portal Final',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                const Text(
                  'A jornada converge para este momento.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 18',
                  icon: Icons.star_border,
                  iconColor: Colors.amber,
                ),
                MissionCard(
                  icon: Icons.camera_alt,
                  title: 'A Nossa História',
                  subtitle: 'Escolha uma foto que representa a nossa história.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 18,
                  onTap: () => abrirFoto(
                    'Escolha uma foto que representa a nossa história.',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.music_note,
                  title: 'Trilha do Portal',
                  subtitle: 'Escolha uma música para guardar no portal.',
                  xp: '+15 XP',
                  isLocked: diaAtual < 18,
                  onTap: () => abrirTexto(
                    'Trilha do Portal',
                    'Escolha uma música para guardar no portal.',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 19',
                  icon: Icons.star_border,
                  iconColor: Colors.amber,
                ),
                MissionCard(
                  icon: Icons.mail_outline,
                  title: 'Para o Futuro',
                  subtitle: 'Escreva uma mensagem para abrir no futuro.',
                  xp: '+15 XP',
                  isLocked: diaAtual < 19,
                  onTap: () => abrirTexto(
                    'Para o Futuro',
                    'Escreva uma mensagem para abrir no futuro.',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.star,
                  title: 'A Constelação',
                  subtitle: 'Alinhar as estrelas e revelar o portal final.',
                  xp: '+15 XP',
                  isLocked: diaAtual < 19,
                  onTap: _abrirConstelacao,
                ),
                const SizedBox(height: 50),
                if (albumLiberado) ...[
                  const Divider(color: Colors.white24, thickness: 1),
                  const SizedBox(height: 30),
                  const Text(
                    '“Você encontrou algumas memórias perdidas...”',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 20,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'E então você percebe...\nVocê estava criando a nossa história sem saber.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 40),
                  if (carregandoAlbum)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.amber),
                    )
                  else if (albumDeFotos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        'Nenhuma foto processada nas estrelas ainda...',
                        style: TextStyle(
                          color: Colors.white54,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.8,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                      ),
                      itemCount: albumDeFotos.length,
                      itemBuilder: (context, index) {
                        final foto = albumDeFotos[index];
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9F9F9),
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.5),
                                blurRadius: 10,
                                offset: const Offset(2, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(2),
                                  child: Image.network(
                                    foto['url'],
                                    fit: BoxFit.cover,
                                    loadingBuilder:
                                        (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: CircularProgressIndicator(
                                            color: Colors.amberAccent,
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                foto['legenda'] ?? 'Nossa memória',
                                style: const TextStyle(
                                  color: Colors.black87,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatarData(foto['data']),
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 9,
                                  fontStyle: FontStyle.italic,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 60),
                  const MissionDayHeader(
                    dia: 'DIA 20',
                    icon: Icons.star_border,
                    iconColor: Colors.amber,
                  ),
                  MissionCard(
                    icon: Icons.favorite,
                    title: 'A Última Estrela',
                    subtitle: 'Alinhamento previsto para 01/01/2027. Prepare-se.',
                    xp: '??? XP',
                    isLocked: false,
                    onTap: _abrirPedido,
                  ),
                  if (pedidoLiberado) ...[
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 40,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161B2E),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFE94560).withOpacity(0.5),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFE94560).withOpacity(0.2),
                            blurRadius: 40,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.favorite,
                            color: Color(0xFFE94560),
                            size: 50,
                          ),
                          const SizedBox(height: 30),
                          const Text(
                            '“Você encontrou todas as estrelas.”',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Cada pergunta, cada memória e cada detalhe eram partes da nossa história.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Nosso caminho começa aqui',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.amber,
                              fontSize: 20,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w600,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const PedidoScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE94560),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.favorite),
                              label: const Text(
                                'Sei que esta curiosa, clica aqui 👀',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
                const SizedBox(height: 60),
              ],
            ),
          ),
        ),
      ),
    );
      },
    );
  }
}
