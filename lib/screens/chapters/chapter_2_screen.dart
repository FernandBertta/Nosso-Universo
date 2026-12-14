import 'package:flutter/material.dart';

import '../../services/cloud_service.dart';
import '../../widgets/cosmic_background.dart';
import '../../widgets/mission_components.dart';

class Chapter2Screen extends StatelessWidget {
  const Chapter2Screen({super.key});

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
            accentColor: Colors.amberAccent,
            buttonColor: Colors.amberAccent,
            buttonTextColor: Colors.black,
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
              'Capítulo 2',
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
                    color: Colors.amberAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Estrelas Escondidas',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Descobrindo partes mais profundas.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 5',
                  icon: Icons.auto_awesome,
                  iconColor: Colors.amberAccent,
                ),
                MissionCard(
                  icon: Icons.sentiment_very_dissatisfied,
                  title: 'Medos Secretos',
                  subtitle: 'Qual medo bobo você tem? 😂',
                  xp: '+15 XP',
                  isLocked: diaAtual < 5,
                  onTap: () =>
                      abrirTexto('Medos Secretos', 'Qual medo bobo você tem? 😂'),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.lightbulb_outline,
                  title: 'Autoconhecimento',
                  subtitle:
                      'Qual coisa você aprendeu sobre você nos últimos anos?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 5,
                  onTap: () => abrirTexto(
                    'Autoconhecimento',
                    'Qual coisa você aprendeu sobre você nos últimos anos?',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 6',
                  icon: Icons.auto_awesome,
                  iconColor: Colors.amberAccent,
                ),
                MissionCard(
                  icon: Icons.visibility_off,
                  title: 'Hábito Oculto',
                  subtitle: 'Qual hábito seu pouca gente conhece?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 6,
                  onTap: () => abrirTexto(
                    'Hábito Oculto',
                    'Qual hábito seu pouca gente conhece?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.fingerprint,
                  title: 'Sua Essência',
                  subtitle: 'Qual é uma coisa sua que você acha única?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 6,
                  onTap: () => abrirTexto(
                    'Sua Essência',
                    'Qual é uma coisa sua que você acha única?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.camera_alt,
                  title: 'A Beleza do Simples',
                  subtitle: 'Mostre uma coisa simples da sua rotina.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 6,
                  onTap: () =>
                      abrirFoto('Mostre uma coisa simples da sua rotina.'),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 7',
                  icon: Icons.auto_awesome,
                  iconColor: Colors.amberAccent,
                ),
                MissionCard(
                  icon: Icons.favorite_border,
                  title: 'Linguagem do Amor',
                  subtitle:
                      'Quando você gosta de alguém, qual é a sua forma de demonstrar?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 7,
                  onTap: () => abrirTexto(
                    'Linguagem do Amor',
                    'Quando você gosta de alguém, qual é a sua forma de demonstrar?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.volunteer_activism,
                  title: 'Sentir-se Especial',
                  subtitle: 'O que faz você se sentir escolhida e cuidada?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 7,
                  onTap: () => abrirTexto(
                    'Sentir-se Especial',
                    'O que faz você se sentir escolhida e cuidada?',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 8',
                  icon: Icons.auto_awesome,
                  iconColor: Colors.amberAccent,
                ),
                MissionCard(
                  icon: Icons.stars,
                  title: 'Visão de Futuro',
                  subtitle: 'Qual sonho seu você ainda quer realizar?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 8,
                  onTap: () => abrirTexto(
                    'Visão de Futuro',
                    'Qual sonho seu você ainda quer realizar?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.transform,
                  title: 'Evolução',
                  subtitle:
                      'Qual fase da sua vida você sente que mais te transformou?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 8,
                  onTap: () => abrirTexto(
                    'Evolução',
                    'Qual fase da sua vida você sente que mais te transformou?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.photo_library,
                  title: 'Cápsula do Tempo',
                  subtitle:
                      'Escolha uma foto que representa uma fase importante da sua vida.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 8,
                  onTap: () => abrirFoto(
                    'Escolha uma foto que representa uma fase importante da sua vida.',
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
