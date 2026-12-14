import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/cloud_service.dart';

/// Cabeçalho de dia compartilhado entre os capítulos 2 a 5.
class MissionDayHeader extends StatelessWidget {
  final String dia;
  final IconData icon;
  final Color iconColor;

  const MissionDayHeader({
    super.key,
    required this.dia,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0),
      child: Row(
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 10),
          Text(
            dia,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card de missão padrão usado nos capítulos 2 a 5.
class MissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String xp;
  final VoidCallback onTap;
  final bool isPhoto;
  final bool isLocked;

  const MissionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.xp,
    required this.onTap,
    this.isPhoto = false,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final respostaSalva = CloudService().minhasRespostas[subtitle];
    final respostaTexto = respostaSalva?['resposta_texto'];
    final respostaFoto = respostaSalva?['foto_url'];
    final status = respostaSalva?['status'];
    final bool isPendente = status == 'pendente';
    final bool isRecusada = status == 'recusada';
    final bool jaRespondido = respostaSalva != null && !isRecusada;

    return InkWell(
      onTap: (isLocked || jaRespondido)
          ? () {
              if (isLocked) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'A energia do portal ainda não se estabilizou. Volte amanhã! ⏳',
                    ),
                  ),
                );
              }
            }
          : onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isLocked
              ? Colors.black.withOpacity(0.28)
              : Colors.black.withOpacity(0.42),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isRecusada
                ? Colors.redAccent.withOpacity(0.55)
                : isPendente
                    ? Colors.amber.withOpacity(0.55)
                    : (jaRespondido
                        ? Colors.green.withOpacity(0.35)
                        : (isLocked
                            ? Colors.white.withOpacity(0.08)
                            : Colors.white.withOpacity(0.18))),
            width: (jaRespondido || isPendente || isRecusada) ? 1.5 : 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isLocked
                        ? Colors.transparent
                        : (isPhoto
                            ? Colors.amber.withOpacity(0.14)
                            : Colors.white.withOpacity(0.08)),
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
                                : (isPhoto
                                    ? Colors.amber
                                    : Colors.lightBlueAccent))),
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
                          color: isLocked ? Colors.white38 : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: isLocked
                              ? Colors.white24
                              : Colors.white.withOpacity(0.7),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLocked && !jaRespondido && !isRecusada && !isPendente)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isPhoto
                          ? Colors.amber.withOpacity(0.2)
                          : Colors.lightBlueAccent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      xp,
                      style: TextStyle(
                        color: isPhoto ? Colors.amber : Colors.lightBlueAccent,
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
                        : (isPendente ? Icons.hourglass_empty : Icons.check),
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
    );
  }
}

/// Diálogos compartilhados para envio de respostas em texto e foto nas missões.
class MissionActions {
  static void abrirMissaoTexto({
    required BuildContext context,
    required int diaAtual,
    required String titulo,
    required String pergunta,
    required Color accentColor,
    Color buttonColor = Colors.amberAccent,
    Color buttonTextColor = Colors.black,
    String successMessage = 'Memória guardada com sucesso! +15 XP ✨',
    Future<void> Function()? onSaved,
  }) {
    final respostaController = TextEditingController();

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (dialogContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AlertDialog(
          backgroundColor: const Color(0xFF161B2E).withOpacity(0.45),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: BorderSide(color: Colors.white.withOpacity(0.22)),
          ),
          title: Text(titulo, style: TextStyle(color: accentColor)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                pergunta,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: respostaController,
                maxLines: 3,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Sua resposta...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: Colors.black.withOpacity(0.32),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.white70),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                final resposta = respostaController.text.trim();
                if (resposta.isEmpty) return;

                Navigator.pop(dialogContext);
                final sucesso = await CloudService()
                    .salvarRespostaTexto(diaAtual, pergunta, resposta);

                if (sucesso && context.mounted) {
                  await CloudService().addXp(15);
                  if (onSaved != null) {
                    await onSaved();
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(successMessage),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                }
              },
              child: Text(
                'Guardar',
                style: TextStyle(
                  color: buttonTextColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void mostrarOpcoesFoto({
    required BuildContext context,
    required int diaAtual,
    required String titulo,
  }) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161B2E).withOpacity(0.55),
      elevation: 0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Colors.amber),
                title: const Text(
                  'Tirar nova foto',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _abrirCamera(context, diaAtual, titulo, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.amber),
                title: const Text(
                  'Escolher da galeria',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _abrirCamera(context, diaAtual, titulo, ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> _abrirCamera(
    BuildContext context,
    int diaAtual,
    String titulo,
    ImageSource fonte,
  ) async {
    final XFile? photo = await ImagePicker().pickImage(source: fonte);
    if (photo != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enviando foto para as estrelas... 🚀'),
          backgroundColor: Colors.indigoAccent,
        ),
      );

      final sucesso =
          await CloudService().salvarRespostaFoto(diaAtual, titulo, photo);

      if (context.mounted) {
        if (sucesso) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Foto recebida! Aguardando análise estelar. 📸'),
              backgroundColor: Color(0xFFE94560),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erro na transmissão. Tente novamente!'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}