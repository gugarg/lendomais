import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/meta_service.dart';

// Card interativo que exibe o progresso e o status da meta anual de leitura do usuário
class MetaCard extends StatelessWidget {
  final int livrosConcluidos;

  const MetaCard({Key? key, required this.livrosConcluidos}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final metaService = Provider.of<MetaService>(context);
    final meta = metaService.metaAtual;

    if (meta == null) {
      return _buildDefinirMeta(context, theme);
    }

    final progresso = metaService.progressoMeta(livrosConcluidos);
    final atingiu = livrosConcluidos >= meta.metaLivros;
    final anoAtual = DateTime.now().year;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Progresso circular
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progresso,
                    strokeWidth: 6,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: atingiu ? Colors.amber : theme.colorScheme.primary,
                  ),
                  Center(
                    child: Text(
                      atingiu ? '🏆' : '${(progresso * 100).toInt()}%',
                      style: atingiu
                          ? const TextStyle(fontSize: 28)
                          : theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),

            // Textos
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Meta $anoAtual',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    atingiu
                        ? 'Parabéns! Meta alcançada! 🎉'
                        : '$livrosConcluidos de ${meta.metaLivros} livros',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (!atingiu)
                    Text(
                      'Faltam ${meta.metaLivros - livrosConcluidos} livros',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.outline,
                      ),
                    ),
                ],
              ),
            ),

            // Botão editar meta
            IconButton(
              onPressed: () => _editarMeta(context, meta.metaLivros),
              icon: const Icon(Icons.edit_outlined, size: 20),
              tooltip: 'Editar meta',
            ),
          ],
        ),
      ),
    );
  }

  // Constrói o visual do card quando o usuário ainda não possui meta cadastrada para o ano
  Widget _buildDefinirMeta(BuildContext context, ThemeData theme) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _editarMeta(context, 12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.emoji_events_outlined,
                  color: theme.colorScheme.primary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Definir Meta de Leitura',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Quantos livros quer ler esse ano?',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }

  // Apresenta uma modal de diálogo interativa com Slider para o usuário escolher seu objetivo literário
  void _editarMeta(BuildContext context, int valorInicial) {
    int valor = valorInicial;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Meta Anual de Leitura'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$valor livros',
                style: Theme.of(ctx).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(ctx).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Slider(
                value: valor.toDouble(),
                min: 1,
                max: 100,
                divisions: 99,
                label: '$valor',
                onChanged: (v) {
                  setDialogState(() => valor = v.toInt());
                },
              ),
              Text(
                'Deslize para escolher a quantidade',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Provider.of<MetaService>(ctx, listen: false).definirMeta(valor);
                Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
