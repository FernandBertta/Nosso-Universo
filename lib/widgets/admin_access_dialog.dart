import 'package:flutter/material.dart';

import '../screens/admin_screen.dart';

const String _adminUsuario = 'Fernanda';
const String _adminSenha = '061.165.161.06';

/// Abre o diálogo protegido para acessar a área restrita de administração.
void abrirAcessoAdmin(
  BuildContext context, {
  Widget Function()? adminBuilder,
}) {
  final usuarioController = TextEditingController();
  final senhaController = TextEditingController();

  showDialog(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: const Color(0xFF161B2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.indigoAccent.withValues(alpha: 0.5)),
      ),
      title: const Text(
        'Área Restrita',
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: usuarioController,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Usuário',
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon:
                  const Icon(Icons.person_outline, color: Colors.white54),
              filled: true,
              fillColor: Colors.black26,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: senhaController,
            obscureText: true,
            style: const TextStyle(color: Colors.white, letterSpacing: 2),
            decoration: InputDecoration(
              hintText: 'Senha',
              hintStyle: const TextStyle(
                color: Colors.white38,
                letterSpacing: 1,
              ),
              prefixIcon: const Icon(Icons.lock_outline, color: Colors.white54),
              filled: true,
              fillColor: Colors.black26,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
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
            style: TextStyle(color: Colors.white54),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigoAccent,
          ),
          onPressed: () {
            final usuario = usuarioController.text.trim();
            final senha = senhaController.text.trim();

            if (usuario == _adminUsuario && senha == _adminSenha) {
              Navigator.pop(dialogContext);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      adminBuilder?.call() ?? const AdminScreen(),
                ),
              );
            } else {
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Usuário ou senha inválidos! 🚫'),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          child: const Text(
            'Entrar',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}
