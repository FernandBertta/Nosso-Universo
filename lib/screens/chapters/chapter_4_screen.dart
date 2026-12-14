import 'package:flutter/material.dart';

import '../../services/cloud_service.dart';
import '../../widgets/cosmic_background.dart';
import '../../widgets/mission_components.dart';

class Chapter4Screen extends StatelessWidget {
  const Chapter4Screen({super.key});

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
            accentColor: Colors.deepPurpleAccent,
            buttonColor: Colors.deepPurpleAccent,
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
              'Capítulo 4',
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
                    color: Colors.deepPurpleAccent,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 3,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Futuro',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 5),
                const Text(
                  'Criando expectativas e sonhos.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white54,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 14',
                  icon: Icons.nights_stay,
                  iconColor: Colors.deepPurpleAccent,
                ),
                MissionCard(
                  icon: Icons.event,
                  title: 'Nossa Tradição',
                  subtitle: 'Qual tradição você gostaria que fosse só nossa?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 14,
                  onTap: () => abrirTexto(
                    'Nossa Tradição',
                    'Qual tradição você gostaria que fosse só nossa?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.weekend,
                  title: 'Domingo Perfeito',
                  subtitle:
                      'Como seria um domingo perfeito nosso daqui alguns anos?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 14,
                  onTap: () => abrirTexto(
                    'Domingo Perfeito',
                    'Como seria um domingo perfeito nosso daqui alguns anos?',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 15',
                  icon: Icons.nights_stay,
                  iconColor: Colors.deepPurpleAccent,
                ),
                MissionCard(
                  icon: Icons.cloud,
                  title: 'Sonho Compartilhado',
                  subtitle: 'Qual sonho seu você gostaria que eu acompanhasse?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 15,
                  onTap: () => abrirTexto(
                    'Sonho Compartilhado',
                    'Qual sonho seu você gostaria que eu acompanhasse?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.emoji_events,
                  title: 'Nossa Conquista',
                  subtitle:
                      'Qual lugar você imagina a gente olhando e falando “conseguimos”?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 15,
                  onTap: () => abrirTexto(
                    'Nossa Conquista',
                    'Qual lugar você imagina a gente olhando e falando “conseguimos”?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.map,
                  title: 'Próximo Destino',
                  subtitle: 'Escolha um lugar que você quer conhecer comigo.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 15,
                  onTap: () => abrirFoto(
                    'Escolha um lugar que você quer conhecer comigo.',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 16',
                  icon: Icons.nights_stay,
                  iconColor: Colors.deepPurpleAccent,
                ),
                MissionCard(
                  icon: Icons.coffee,
                  title: 'Alegria Simples',
                  subtitle:
                      'Qual coisa simples você quer continuar fazendo comigo por muito tempo?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 16,
                  onTap: () => abrirTexto(
                    'Alegria Simples',
                    'Qual coisa simples você quer continuar fazendo comigo por muito tempo?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.volunteer_activism,
                  title: 'Essência Intacta',
                  subtitle: 'O que você espera que nunca se perca entre nós?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 16,
                  onTap: () => abrirTexto(
                    'Essência Intacta',
                    'O que você espera que nunca se perca entre nós?',
                  ),
                ),
                const SizedBox(height: 40),
                const MissionDayHeader(
                  dia: 'DIA 17',
                  icon: Icons.nights_stay,
                  iconColor: Colors.deepPurpleAccent,
                ),
                MissionCard(
                  icon: Icons.menu_book,
                  title: 'Próximo Capítulo',
                  subtitle:
                      'Se nossa relação fosse uma aventura, qual seria o próximo capítulo?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 17,
                  onTap: () => abrirTexto(
                    'Próximo Capítulo',
                    'Se nossa relação fosse uma aventura, qual seria o próximo capítulo?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.handshake,
                  title: 'Nossa Promessa',
                  subtitle:
                      'Qual promessa pequena você gostaria que a gente fizesse?',
                  xp: '+15 XP',
                  isLocked: diaAtual < 17,
                  onTap: () => abrirTexto(
                    'Nossa Promessa',
                    'Qual promessa pequena você gostaria que a gente fizesse?',
                  ),
                ),
                const SizedBox(height: 15),
                MissionCard(
                  icon: Icons.camera_alt,
                  title: 'Visão de Futuro',
                  subtitle:
                      'Faça uma foto pensando em um momento que ainda queremos viver.',
                  xp: '+20 XP',
                  isPhoto: true,
                  isLocked: diaAtual < 17,
                  onTap: () => abrirFoto(
                    'Faça uma foto pensando em um momento que ainda queremos viver.',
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
