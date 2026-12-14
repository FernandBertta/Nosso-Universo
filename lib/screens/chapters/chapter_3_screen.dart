import 'package:flutter/material.dart';

import '../../services/cloud_service.dart';
import '../../widgets/cosmic_background.dart';
import '../../widgets/mission_components.dart';

class Chapter3Screen extends StatelessWidget {
  const Chapter3Screen({super.key});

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
            accentColor: const Color(0xFFE94560),
            buttonColor: const Color(0xFFE94560),
            buttonTextColor: Colors.white,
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
              'Capítulo 3',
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
                const Text(
                  'Nosso Universo',
                  style: TextStyle(
                    color: Color(0xFFE94560),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Nossa História',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                const Text(
                  'A aventura é sobre nós.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 9',
                  icon: Icons.favorite,
                  iconColor: Color(0xFFE94560),
                ),
                MissionCard(
                  icon: Icons.all_inclusive,
                  title: 'Para Sempre',
                  subtitle:
                      'Qual foi um momento em que você pensou “quero guardar isso para sempre”?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 9,
                  onTap: () => abrirTexto(
                    'Para Sempre',
                    'Qual foi um momento em que você pensou “quero guardar isso para sempre”?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.memory,
                  title: 'Lembrança Viva',
                  subtitle:
                      'Qual lembrança nossa aparece na sua cabeça do nada?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 9,
                  onTap: () => abrirTexto(
                    'Lembrança Viva',
                    'Qual lembrança nossa aparece na sua cabeça do nada?',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 10',
                  icon: Icons.favorite,
                  iconColor: Color(0xFFE94560),
                ),
                MissionCard(
                  icon: Icons.forum_outlined,
                  title: 'Palavras Marcantes',
                  subtitle: 'Qual conversa nossa marcou você?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 10,
                  onTap: () => abrirTexto(
                    'Palavras Marcantes',
                    'Qual conversa nossa marcou você?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.remove_red_eye,
                  title: 'Primeiro Olhar',
                  subtitle: 'Qual detalhe meu você reparou primeiro?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 10,
                  onTap: () => abrirTexto(
                    'Primeiro Olhar',
                    'Qual detalhe meu você reparou primeiro?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.photo_library,
                  title: 'Nossa Lembrança',
                  subtitle:
                      'Escolha uma foto nossa que guarda uma lembrança boa.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 10,
                  onTap: () => abrirFoto(
                    'Escolha uma foto nossa que guarda uma lembrança boa.',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 11',
                  icon: Icons.favorite,
                  iconColor: Color(0xFFE94560),
                ),
                MissionCard(
                  icon: Icons.face_retouching_natural,
                  title: 'A Nossa Cara',
                  subtitle: 'Qual foi o momento mais “a nossa cara” até hoje?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 11,
                  onTap: () => abrirTexto(
                    'A Nossa Cara',
                    'Qual foi o momento mais “a nossa cara” até hoje?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Dia Especial',
                  subtitle:
                      'Qual dia simples comigo virou uma memória especial?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 11,
                  onTap: () => abrirTexto(
                    'Dia Especial',
                    'Qual dia simples comigo virou uma memória especial?',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 12',
                  icon: Icons.favorite,
                  iconColor: Color(0xFFE94560),
                ),
                MissionCard(
                  icon: Icons.translate,
                  title: 'Nosso Idioma',
                  subtitle:
                      'Qual coisa nossa você acha que ninguém entenderia, mas pra gente faz sentido?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 12,
                  onTap: () => abrirTexto(
                    'Nosso Idioma',
                    'Qual coisa nossa você acha que ninguém entenderia, mas pra gente faz sentido?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.history,
                  title: 'Túnel do Tempo',
                  subtitle: 'Qual momento você gostaria de reviver?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 12,
                  onTap: () => abrirTexto(
                    'Túnel do Tempo',
                    'Qual momento você gostaria de reviver?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.camera_alt,
                  title: 'Reflexo de Nós',
                  subtitle: 'Tire uma foto de algo que lembre nós duas.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 12,
                  onTap: () =>
                      abrirFoto('Tire uma foto de algo que lembre nós duas.'),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 13',
                  icon: Icons.favorite,
                  iconColor: Color(0xFFE94560),
                ),
                MissionCard(
                  icon: Icons.ac_unit,
                  title: 'Cena Congelada',
                  subtitle:
                      'Se você pudesse congelar uma cena nossa, qual seria?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 13,
                  onTap: () => abrirTexto(
                    'Cena Congelada',
                    'Se você pudesse congelar uma cena nossa, qual seria?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.music_note,
                  title: 'Sentidos',
                  subtitle: 'Qual cheiro, música ou lugar lembra a gente?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 13,
                  onTap: () => abrirTexto(
                    'Sentidos',
                    'Qual cheiro, música ou lugar lembra a gente?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.star,
                  title: 'Nossa Estrela',
                  subtitle:
                      'Monte uma estrela da nossa constelação com uma memória.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 13,
                  onTap: () => abrirFoto(
                    'Monte uma estrela da nossa constelação com uma memória.',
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
}
