import 'dart:io';
import 'package:flutter/material.dart';
import '../models/leitura.dart';
import '../screens/detalhes_leitura_screen.dart';
import 'progress_bottom_sheet.dart';

// Card representativo de uma leitura na lista do usuário, exibindo o status, progresso e detalhes do livro
class LeituraCard extends StatelessWidget {
  final Leitura leitura;

  const LeituraCard({Key? key, required this.leitura}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    Color statusColor;
    switch (leitura.statusLeitura) {
      case 'Lendo':
        statusColor = Colors.blue;
        break;
      case 'Concluído':
        statusColor = theme.colorScheme.primary; // Teal
        break;
      case 'Pausado':
        statusColor = Colors.amber;
        break;
      default:
        statusColor = Colors.grey;
    }

    // Estrutura visual do card com eventos de clique para navegação aos detalhes do livro
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DetalhesLeituraScreen(leitura: leitura),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Thumbnail da capa (#12)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 50,
                  height: 68,
                  child: _buildCapa(theme, statusColor),
                ),
              ),
              const SizedBox(width: 12),

              // Conteúdo
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Título + badge status
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            leitura.tituloLivro,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(isDark ? 0.2 : 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: statusColor.withOpacity(0.3)),
                          ),
                          child: Text(
                            leitura.statusLeitura,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: isDark ? statusColor.withAlpha(200) : statusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      leitura.autor,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Progresso
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${leitura.paginasLidas} / ${leitura.paginasTotais} págs',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  Text(
                                    '${(leitura.percentualConcluido * 100).toInt()}%',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              LinearProgressIndicator(
                                value: leitura.percentualConcluido,
                                backgroundColor: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                                color: statusColor,
                                borderRadius: BorderRadius.circular(4),
                                minHeight: 5,
                              ),
                            ],
                          ),
                        ),
                        // Botão rápido de atualização (#4)
                        if (leitura.statusLeitura != 'Concluído') ...[
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 32,
                            height: 32,
                            child: IconButton.filledTonal(
                              onPressed: () => ProgressBottomSheet.show(context, leitura),
                              icon: const Icon(Icons.edit_note, size: 16),
                              tooltip: 'Atualizar progresso',
                              padding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper para renderizar a miniatura da capa do livro ou um ícone padrão com cor condicional
  Widget _buildCapa(ThemeData theme, Color statusColor) {
    if (leitura.capaPath != null && leitura.capaPath!.isNotEmpty) {
      final file = File(leitura.capaPath!);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }
    return Container(
      color: statusColor.withOpacity(0.1),
      child: Icon(
        Icons.menu_book_rounded,
        color: statusColor.withOpacity(0.4),
        size: 24,
      ),
    );
  }
}
