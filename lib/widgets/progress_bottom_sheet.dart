import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/leitura.dart';
import '../services/leitura_service.dart';

/// Modal deslizante (Bottom Sheet) que permite a atualização interativa do progresso de leitura.
class ProgressBottomSheet extends StatefulWidget {
  final Leitura leitura;

  const ProgressBottomSheet({Key? key, required this.leitura}) : super(key: key);

  /// Exibe a modal do bottom sheet na tela com as configurações visuais pré-definidas.
  static Future<bool?> show(BuildContext context, Leitura leitura) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProgressBottomSheet(leitura: leitura),
    );
  }

  @override
  State<ProgressBottomSheet> createState() => _ProgressBottomSheetState();
}

class _ProgressBottomSheetState extends State<ProgressBottomSheet> {
  late int _paginasLidas;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _paginasLidas = widget.leitura.paginasLidas;
    _controller = TextEditingController(text: _paginasLidas.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Persiste o progresso de páginas lidas editado pelo usuário.
  void _salvar() async {
    final service = Provider.of<LeituraService>(context, listen: false);
    await service.atualizarProgresso(widget.leitura.id!, _paginasLidas);
    if (mounted) Navigator.pop(context, true);
  }

  /// Define as páginas lidas no máximo histórico do livro marcando a leitura como finalizada.
  void _marcarConcluido() async {
    final service = Provider.of<LeituraService>(context, listen: false);
    await service.atualizarProgresso(widget.leitura.id!, widget.leitura.paginasTotais);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.leitura.paginasTotais;
    final percentual = total > 0 ? (_paginasLidas / total) : 0.0;

    // Renderiza a interface da modal contendo controles rápidos de acréscimo de páginas e inputs manuais.
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indicador de arraste
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Título
            Text(
              'Atualizar Progresso',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.leitura.tituloLivro,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),

            // Percentual grande
            Center(
              child: Text(
                '${(percentual * 100).toInt()}%',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Botões rápidos
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonal(
                  onPressed: () {
                    setState(() {
                      _paginasLidas = (_paginasLidas + 5).clamp(0, total);
                      _controller.text = _paginasLidas.toString();
                    });
                  },
                  child: const Text('+ 5 págs'),
                ),
                const SizedBox(width: 16),
                FilledButton.tonal(
                  onPressed: () {
                    setState(() {
                      _paginasLidas = (_paginasLidas + 10).clamp(0, total);
                      _controller.text = _paginasLidas.toString();
                    });
                  },
                  child: const Text('+ 10 págs'),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Slider
            Slider(
              value: _paginasLidas.toDouble(),
              min: 0,
              max: total.toDouble(),
              divisions: total > 0 ? total : 1,
              label: '$_paginasLidas',
              onChanged: (value) {
                setState(() {
                  _paginasLidas = value.toInt();
                  _controller.text = _paginasLidas.toString();
                });
              },
            ),

            // Páginas e campo numérico
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$_paginasLidas de $total páginas',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value);
                      if (parsed != null) {
                        setState(() {
                          _paginasLidas = parsed.clamp(0, total);
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Botões
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _marcarConcluido,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Concluído'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _salvar,
                    child: const Text('Salvar'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
