import 'dart:io';
import 'package:flutter/material.dart';
import '../models/leitura.dart';
import '../screens/detalhes_leitura_screen.dart';
import 'progress_bottom_sheet.dart';

/// Card compacto para visualização em Grid (#9).
// Card visual em formato de grade para exibição otimizada dos livros na biblioteca do usuário
class LeituraGridCard extends StatelessWidget {
  final Leitura leitura;

  const LeituraGridCard({Key? key, required this.leitura}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Color statusColor;
    switch (leitura.statusLeitura) {
      case 'Lendo':
        statusColor = Colors.blue;
        break;
      case 'Concluído':
        statusColor = theme.colorScheme.primary;
        break;
      case 'Pausado':
        statusColor = Colors.amber;
        break;
      default:
        statusColor = Colors.grey;
    }

    // Estrutura a visualização do card compacto em grid, incluindo navegação e atalho com toque longo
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
        onLongPress: () {
          if (leitura.statusLeitura != 'Concluído') {
            ProgressBottomSheet.show(context, leitura);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Capa ou placeholder (#12)
            AspectRatio(
              aspectRatio: 3 / 4,
              child: _buildCapa(theme, statusColor),
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    leitura.tituloLivro,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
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
                  // Progresso circular + status
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          value: leitura.percentualConcluido,
                          strokeWidth: 3,
                          backgroundColor: theme.colorScheme.surfaceContainerHighest,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(leitura.percentualConcluido * 100).toInt()}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Gera o container de capa do livro com imagem física local ou com preenchimento em degradê
  Widget _buildCapa(ThemeData theme, Color statusColor) {
    if (leitura.capaPath != null && leitura.capaPath!.isNotEmpty) {
      final file = File(leitura.capaPath!);
      if (file.existsSync()) {
        return Image.file(file, fit: BoxFit.cover);
      }
    }

    // Placeholder colorido com ícone
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            statusColor.withOpacity(0.15),
            statusColor.withOpacity(0.05),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.menu_book_rounded,
          size: 40,
          color: statusColor.withOpacity(0.5),
        ),
      ),
    );
  }
}
