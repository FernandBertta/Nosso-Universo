import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:nosso_universo/screens/admin_screen.dart';
import 'package:nosso_universo/screens/pedido_screen.dart';
import 'package:nosso_universo/widgets/admin_access_dialog.dart';
import 'package:nosso_universo/widgets/cosmic_background.dart';

void main() {
  testWidgets('Renderiza fundo com foto e conteúdo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CosmicPhotoBackground(
            child: Center(child: Text('Nosso Universo')),
          ),
        ),
      ),
    );

    expect(find.text('Nosso Universo'), findsOneWidget);
  });

  testWidgets('Botão Não esquiva e botão Sim exibe mensagem e Nosso Futuro', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PedidoScreen(
          habilitarVideo: false,
          onAceitar: () async {},
        ),
      ),
    );

    expect(find.text('Nosso caminho começa aqui'), findsOneWidget);
    expect(find.textContaining('Namora comigo'), findsOneWidget);
    expect(
      find.text('Você aceita escrever o próximo capítulo comigo?'),
      findsNothing,
    );

    final naoFinder = find.text('Não');
    final simFinder = find.text('Sim');

    expect(naoFinder, findsOneWidget);
    expect(simFinder, findsOneWidget);

    final posicaoInicialNao = tester.getTopLeft(naoFinder);
    await tester.tap(naoFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(tester.getTopLeft(naoFinder), isNot(equals(posicaoInicialNao)));
    expect(find.textContaining('Missão concluída'), findsNothing);

    await tester.tap(simFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(
      find.textContaining('Missão concluída.'),
      findsOneWidget,
    );
    expect(find.text('Nosso Futuro'), findsOneWidget);
  });

  testWidgets('Acesso admin valida Fernanda e 061.165.161.06', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: GestureDetector(
              onTap: () => abrirAcessoAdmin(
                context,
                adminBuilder: () => const Scaffold(
                  body: Center(child: Text('Painel Aberto')),
                ),
              ),
              child: const Text('Nosso Universo'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Nosso Universo'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Outro');
    await tester.enterText(find.byType(TextField).at(1), 'errada');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Painel Aberto'), findsNothing);
    expect(find.text('Usuário ou senha inválidos! 🚫'), findsOneWidget);

    await tester.tap(find.text('Nosso Universo'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Fernanda');
    await tester.enterText(find.byType(TextField).at(1), '061.165.161.06');
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('Painel Aberto'), findsOneWidget);
  });

  testWidgets('AdminScreen exibe galeria de fotos e painel de questionários', (
    WidgetTester tester,
  ) async {
    String? julgadoStatus = 'aprovada';

    await tester.pumpWidget(
      MaterialApp(
        home: AdminScreen(
          carregarFotos: () async => [
            {
              'id': 'f1',
              'dia_missao': 1,
              'pergunta': 'Foto do seu dia',
              'foto_url': '',
              'status': 'pendente',
            },
          ],
          carregarQuestionarios: () async => [
            {
              'dia_missao': 2,
              'pergunta': 'Qual coisa simples te faz sorrir?',
              'resposta_texto': 'Um café da tarde juntos.',
              'nome_usuario': 'Fernanda',
              'created_at': '2026-12-14T12:00:00Z',
            },
          ],
          carregarAcessos: () async => [],
          onJulgarMissao: (id, status) async {
            julgadoStatus = status;
            return true;
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Fotos das Missões'), findsOneWidget);
    expect(find.text('Questionários'), findsOneWidget);
    expect(find.text('Foto do seu dia'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
    expect(julgadoStatus, equals('aprovada'));

    await tester.tap(find.text('Questionários'));
    await tester.pumpAndSettle();

    expect(find.text('Qual coisa simples te faz sorrir?'), findsOneWidget);
    expect(find.text('"Um café da tarde juntos."'), findsOneWidget);
  });
}
