import 'dart:io';
import 'package:flutter/material.dart';
import '../models/leitura.dart';
import '../screens/detalhes_leitura_screen.dart';
import 'progress_bottom_sheet.dart';

/// Card horizontal destacado para o livro que o usuário está lendo (#6).
// Card horizontal destacado exibido na home para acesso rápido à leitura mais recente
class ContinuarLendoCard extends StatelessWidget {
  final Leitura leitura;

  const ContinuarLendoCard({Key? key, required this.leitura}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percentual = leitura.percentualConcluido;

    // Renderiza a estrutura visual do card com progresso e atalho de edição de páginas lidas
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetalhesLeituraScreen(leitura: leitura),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Capa ou placeholder
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 60,
                  height: 80,
                  child: _buildCapa(theme),
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continuar lendo',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      leitura.tituloLivro,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      leitura.autor,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // Barra de progresso
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                                value: percentual,
                                minHeight: 6,
                                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                              ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(percentual * 100).toInt()}%',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Botão atualizar
              IconButton.filled(
                onPressed: () => ProgressBottomSheet.show(context, leitura),
                icon: const Icon(Icons.edit_note, size: 22),
                tooltip: 'Atualizar progresso',
                style: IconButton.styleFrom(
                  backgroundColor: theme.colorScheme.primaryContainer,
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper para desenhar a imagem da capa recuperada localmente ou o placeholder padrão
  Widget _buildCapa(ThemeData theme) {
    if (leitura.capaPath != null && leitura.capaPath!.isNotEmpty) {
      final file = File(leitura.capaPath!);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    return Container(
      color: theme.colorScheme.primaryContainer.withOpacity(0.3),
      child: Icon(
        Icons.menu_book_rounded,
        color: theme.colorScheme.primary.withOpacity(0.5),
      ),
    );
  }
}
