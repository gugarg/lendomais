import 'package:flutter/material.dart';

/// Widget reutilizável para estados vazios com ilustração e CTA (#3).
// Componente visual reutilizável para indicar estados vazios com ícone, título, descrição e botão de ação
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String titulo;
  final String subtitulo;
  final String? textoBotao;
  final VoidCallback? onBotaoPressed;

  const EmptyStateWidget({
    Key? key,
    required this.icon,
    required this.titulo,
    required this.subtitulo,
    this.textoBotao,
    this.onBotaoPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Renderiza a interface centralizada do estado vazio contendo os elementos de feedback e CTA
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 64,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              titulo,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitulo,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (textoBotao != null && onBotaoPressed != null) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onBotaoPressed,
                icon: const Icon(Icons.add),
                label: Text(textoBotao!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
