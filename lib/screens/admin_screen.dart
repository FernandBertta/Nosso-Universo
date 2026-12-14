import 'package:flutter/material.dart';

import '../services/cloud_service.dart';
import '../widgets/cosmic_background.dart';

class AdminScreen extends StatefulWidget {
  final Future<List<Map<String, dynamic>>> Function()? carregarFotos;
  final Future<List<Map<String, dynamic>>> Function()? carregarQuestionarios;
  final Future<List<Map<String, dynamic>>> Function()? carregarAcessos;
  final Future<bool> Function(String id, String status)? onJulgarMissao;

  const AdminScreen({
    super.key,
    this.carregarFotos,
    this.carregarQuestionarios,
    this.carregarAcessos,
    this.onJulgarMissao,
  });

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  List<Map<String, dynamic>> fotosMissoes = [];
  List<Map<String, dynamic>> respostasQuestionarios = [];
  List<Map<String, dynamic>> acessos = [];
  bool carregando = true;
  String _filtroFotos = 'todas';

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() => carregando = true);

    final cloud = widget.carregarFotos == null ||
            widget.carregarQuestionarios == null ||
            widget.carregarAcessos == null
        ? CloudService()
        : null;

    final listaFotos = widget.carregarFotos != null
        ? await widget.carregarFotos!()
        : await cloud!.buscarTodasFotosMissoes();
    final listaQuestionarios = widget.carregarQuestionarios != null
        ? await widget.carregarQuestionarios!()
        : await cloud!.buscarRespostasQuestionarios();
    final listaAcessos = widget.carregarAcessos != null
        ? await widget.carregarAcessos!()
        : await cloud!.buscarAcessos();

    if (mounted) {
      setState(() {
        fotosMissoes = listaFotos;
        respostasQuestionarios = listaQuestionarios;
        acessos = listaAcessos;
        carregando = false;
      });
    }
  }

  Future<void> _julgar(String id, String status) async {
    final sucesso = widget.onJulgarMissao != null
        ? await widget.onJulgarMissao!(id, status)
        : await CloudService().julgarMissao(id, status);

    if (!mounted) return;

    if (sucesso) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'aprovada'
                ? 'Foto aprovada com sucesso! ✨'
                : 'Foto recusada.',
          ),
          backgroundColor: status == 'aprovada' ? Colors.green : Colors.redAccent,
        ),
      );
      await _carregarDados();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar o status da foto.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  String _formatarDataHora(dynamic iso) {
    try {
      final dt = DateTime.parse(iso.toString()).toLocal();
      final d = dt.day.toString().padLeft(2, '0');
      final m = dt.month.toString().padLeft(2, '0');
      final h = dt.hour.toString().padLeft(2, '0');
      final min = dt.minute.toString().padLeft(2, '0');
      return '$d/$m às $h:$min';
    } catch (_) {
      return '';
    }
  }

  Color _corStatus(String status) {
    switch (status) {
      case 'aprovada':
      case 'concluida':
        return Colors.greenAccent;
      case 'recusada':
        return Colors.redAccent;
      default:
        return Colors.amberAccent;
    }
  }

  String _labelStatus(String status) {
    switch (status) {
      case 'aprovada':
        return 'APROVADA';
      case 'concluida':
        return 'CONCLUÍDA';
      case 'recusada':
        return 'RECUSADA';
      default:
        return 'PENDENTE';
    }
  }

  List<Map<String, dynamic>> get _fotosFiltradas {
    if (_filtroFotos == 'pendentes') {
      return fotosMissoes.where((f) => f['status'] == 'pendente').toList();
    }
    if (_filtroFotos == 'aprovadas') {
      return fotosMissoes
          .where((f) => f['status'] == 'aprovada' || f['status'] == 'concluida')
          .toList();
    }
    return fotosMissoes;
  }

  void _abrirFotoTelaCheia(Map<String, dynamic> missao) {
    final url = missao['foto_url']?.toString() ?? '';
    final status = missao['status']?.toString() ?? 'pendente';
    final id = missao['id']?.toString() ?? '';

    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: const Color(0xFF121626),
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'DIA ${missao['dia_missao']} • ${_labelStatus(status)}',
                      style: TextStyle(
                        color: _corStatus(status),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white70),
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                missao['pergunta']?.toString() ?? '',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 200,
                    child: Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white38,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (id.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Colors.redAccent.withValues(alpha: 0.2),
                          foregroundColor: Colors.redAccent,
                        ),
                        icon: const Icon(Icons.close),
                        label: const Text('Recusar'),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _julgar(id, 'recusada');
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.withValues(alpha: 0.25),
                          foregroundColor: Colors.greenAccent,
                        ),
                        icon: const Icon(Icons.check),
                        label: const Text('Aprovar'),
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          _julgar(id, 'aprovada');
                        },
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

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.black.withValues(alpha: 0.35),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            'Área Restrita • Fernanda',
            style: TextStyle(
              color: Colors.amber,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white70),
              tooltip: 'Atualizar',
              onPressed: _carregarDados,
            ),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.amberAccent,
            labelColor: Colors.amberAccent,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(
                icon: Icon(Icons.photo_library_outlined),
                text: 'Fotos das Missões',
              ),
              Tab(
                icon: Icon(Icons.question_answer_outlined),
                text: 'Questionários',
              ),
            ],
          ),
        ),
        body: CosmicPhotoBackground(
          child: SafeArea(
            child: carregando
                ? const Center(
                    child: CircularProgressIndicator(color: Colors.amber),
                  )
                : TabBarView(
                    children: [
                      _buildSecaoGaleriaFotos(),
                      _buildSecaoQuestionarios(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecaoGaleriaFotos() {
    final fotos = _fotosFiltradas;
    final totalPendentes =
        fotosMissoes.where((f) => f['status'] == 'pendente').length;

    return RefreshIndicator(
      color: Colors.amber,
      onRefresh: _carregarDados,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _buildChipFiltro('todas', 'Todas (${fotosMissoes.length})'),
              const SizedBox(width: 8),
              _buildChipFiltro('pendentes', 'Pendentes ($totalPendentes)'),
              const SizedBox(width: 8),
              _buildChipFiltro('aprovadas', 'Aprovadas'),
            ],
          ),
          const SizedBox(height: 16),
          if (fotos.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.photo_camera_back_outlined,
                    color: Colors.white38,
                    size: 46,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Nenhuma foto enviada nesta categoria.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ],
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.68,
              ),
              itemCount: fotos.length,
              itemBuilder: (context, index) {
                final missao = fotos[index];
                final status = missao['status']?.toString() ?? 'pendente';
                final id = missao['id']?.toString() ?? '';
                final url = missao['foto_url']?.toString() ?? '';
                final corStatus = _corStatus(status);

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: corStatus.withValues(alpha: 0.45),
                    ),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'DIA ${missao['dia_missao']}',
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: corStatus.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _labelStatus(status),
                              style: TextStyle(
                                color: corStatus,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _abrirFotoTelaCheia(missao),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: url.isNotEmpty
                                ? Image.network(
                                    url,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: Colors.white10,
                                      child: const Icon(
                                        Icons.broken_image_outlined,
                                        color: Colors.white38,
                                      ),
                                    ),
                                  )
                                : Container(
                                    color: Colors.white10,
                                    child: const Icon(
                                      Icons.image_outlined,
                                      color: Colors.white38,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        missao['pergunta']?.toString() ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: id.isEmpty
                                  ? null
                                  : () => _julgar(id, 'recusada'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                foregroundColor: Colors.redAccent,
                                side: BorderSide(
                                  color: Colors.redAccent.withValues(alpha: 0.5),
                                ),
                              ),
                              child: const Icon(Icons.close, size: 18),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: id.isEmpty
                                  ? null
                                  : () => _julgar(id, 'aprovada'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                backgroundColor:
                                    Colors.green.withValues(alpha: 0.35),
                                foregroundColor: Colors.greenAccent,
                              ),
                              child: const Icon(Icons.check, size: 18),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildChipFiltro(String valor, String label) {
    final selecionado = _filtroFotos == valor;
    return ChoiceChip(
      label: Text(label),
      selected: selecionado,
      onSelected: (_) => setState(() => _filtroFotos = valor),
      selectedColor: Colors.amberAccent.withValues(alpha: 0.25),
      backgroundColor: Colors.black.withValues(alpha: 0.4),
      labelStyle: TextStyle(
        color: selecionado ? Colors.amberAccent : Colors.white70,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      side: BorderSide(
        color: selecionado ? Colors.amberAccent : Colors.white24,
      ),
    );
  }

  Widget _buildSecaoQuestionarios() {
    return RefreshIndicator(
      color: Colors.amber,
      onRefresh: _carregarDados,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (acessos.isNotEmpty) ...[
            const Text(
              'Últimos Acessos Registrados',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 68,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: acessos.length,
                itemBuilder: (context, index) {
                  final item = acessos[index];
                  return Container(
                    width: 155,
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.amber.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          (item['nome'] ?? 'Viajante').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          _formatarDataHora(item['acessado_em']),
                          style: const TextStyle(
                            color: Colors.amberAccent,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Respostas aos Questionários',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                '${respostasQuestionarios.length} respostas',
                style: const TextStyle(
                  color: Colors.amberAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (respostasQuestionarios.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white12),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.menu_book_outlined,
                    color: Colors.white38,
                    size: 46,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Nenhuma resposta registrada aos questionários ainda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ],
              ),
            )
          else
            ...respostasQuestionarios.map((item) {
              final dia = item['dia_missao']?.toString() ?? '-';
              final pergunta = item['pergunta']?.toString() ?? '';
              final resposta = item['resposta_texto']?.toString() ?? '';
              final nome = item['nome_usuario']?.toString() ?? 'Fernanda';
              final data = _formatarDataHora(item['created_at']);

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.indigoAccent.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DIA $dia • $nome',
                          style: const TextStyle(
                            color: Colors.amberAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        if (data.isNotEmpty)
                          Text(
                            data,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      pergunta,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '"$resposta"',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
