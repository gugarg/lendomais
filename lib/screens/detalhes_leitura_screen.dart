import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/leitura.dart';
import '../services/leitura_service.dart';
import '../widgets/progress_bottom_sheet.dart';
import 'form_leitura_screen.dart';

// Tela detalhada que exibe todas as informações de um livro registrado, incluindo progresso, datas e observações
class DetalhesLeituraScreen extends StatelessWidget {
  final Leitura leitura;

  const DetalhesLeituraScreen({Key? key, required this.leitura}) : super(key: key);

  // Exibe um diálogo de alerta para que o usuário confirme se realmente quer remover a leitura
  void _excluir(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Leitura'),
        content: const Text('Tem certeza que deseja remover este livro do seu histórico?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      if (!context.mounted) return;
      Provider.of<LeituraService>(context, listen: false).removerLeitura(leitura.id!);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Livro excluído com sucesso!'),
          backgroundColor: Colors.lightGreen,
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Busca a versão mais recente da leitura
    final leituraAtualizada = Provider.of<LeituraService>(context).leituras.firstWhere(
          (l) => l.id == leitura.id,
          orElse: () => leitura,
        );

    final theme = Theme.of(context);
    final percent = (leituraAtualizada.percentualConcluido * 100).toStringAsFixed(1);

    // Constrói a árvore de componentes visuais detalhados da leitura do livro
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FormLeituraScreen(leitura: leituraAtualizada),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _excluir(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Capa do livro (#12)
            if (leituraAtualizada.capaPath != null &&
                leituraAtualizada.capaPath!.isNotEmpty &&
                File(leituraAtualizada.capaPath!).existsSync())
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 220,
                    child: Image.file(
                      File(leituraAtualizada.capaPath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            if (leituraAtualizada.capaPath != null &&
                leituraAtualizada.capaPath!.isNotEmpty)
              const SizedBox(height: 20),

            // Título e autor
            Text(
              leituraAtualizada.tituloLivro,
              style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'por ${leituraAtualizada.autor}',
              style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),

            // Chips de status e gênero
            Row(
              children: [
                Chip(label: Text(leituraAtualizada.statusLeitura)),
                const SizedBox(width: 8),
                if (leituraAtualizada.genero.isNotEmpty)
                  Chip(label: Text(leituraAtualizada.genero)),
              ],
            ),
            const SizedBox(height: 24),

            // Card de progresso
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Progresso de Leitura',
                          style: theme.textTheme.titleLarge,
                        ),
                        // Botão de atualização rápida (#4)
                        if (leituraAtualizada.statusLeitura != 'Concluído')
                          IconButton.filledTonal(
                            onPressed: () => ProgressBottomSheet.show(context, leituraAtualizada),
                            icon: const Icon(Icons.edit_note, size: 20),
                            tooltip: 'Atualizar progresso',
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${leituraAtualizada.paginasLidas} de ${leituraAtualizada.paginasTotais} páginas'),
                        Text(
                          '$percent%',
                          style: TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: leituraAtualizada.percentualConcluido,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ],
                ),
              ),
            ),

            // Datas
            if (leituraAtualizada.dataInicio != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            'Início: ${_formatarData(leituraAtualizada.dataInicio!)}',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                      if (leituraAtualizada.dataConclusao != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.check_circle, size: 18, color: Colors.green),
                            const SizedBox(width: 8),
                            Text(
                              'Concluído: ${_formatarData(leituraAtualizada.dataConclusao!)}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            // Observações
            if (leituraAtualizada.observacoes != null && leituraAtualizada.observacoes!.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Observações',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(leituraAtualizada.observacoes!),
              ),
            ]
          ],
        ),
      ),
    );
  }

  // Converte a data fornecida para string formatada no padrão brasileiro (DD/MM/AAAA)
  String _formatarData(DateTime data) {
    return '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';
  }
}
