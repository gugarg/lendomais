import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/leitura_service.dart';

/// Tela detalhada de estatísticas do leitor (#13).
// Tela dedicada a apresentar estatísticas avançadas e consolidadas das leituras do usuário
class EstatisticasScreen extends StatelessWidget {
  const EstatisticasScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = Provider.of<LeituraService>(context);

    final totalLivros = service.leituras.length;
    final concluidos = service.totalLivrosConcluidos;
    final lendo = service.totalLivrosLendo;
    final paginasTotais = service.totalPaginasLidas;
    final generoFavorito = service.generoMaisLido;
    final mediaDias = service.mediaDiasConclusao;
    final generos = service.generosDistintos;

    // Renderiza a listagem de painéis, cards de somatório de páginas e nuvem de gêneros explorados
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estatísticas'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Text(
            'Resumo das suas leituras',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          // Grid de estatísticas
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _StatCard(
                titulo: 'Total de Livros',
                valor: '$totalLivros',
                icone: Icons.library_books,
                cor: Colors.blue,
              ),
              _StatCard(
                titulo: 'Concluídos',
                valor: '$concluidos',
                icone: Icons.check_circle,
                cor: theme.colorScheme.primary,
              ),
              _StatCard(
                titulo: 'Lendo Agora',
                valor: '$lendo',
                icone: Icons.auto_stories,
                cor: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Card: Para total de páginas lidas
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.purple.withOpacity(0.1),
                child: const Icon(Icons.pages, color: Colors.purple),
              ),
              title: const Text('Total de Páginas Lidas'),
              subtitle: Text(
                _formatarNumero(paginasTotais),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Card: Para média de dias até concluir
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.indigo.withOpacity(0.1),
                child: const Icon(Icons.timer, color: Colors.indigo),
              ),
              title: const Text('Média para Concluir'),
              subtitle: Text(
                mediaDias > 0 ? '${mediaDias.toStringAsFixed(1)} dias' : 'Sem dados ainda',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Card: Para gênero mais lido
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.teal.withOpacity(0.1),
                child: const Icon(Icons.category, color: Colors.teal),
              ),
              title: const Text('Gênero Favorito'),
              subtitle: Text(
                generoFavorito,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Exibe chips contendo gêneros distintos criados pelo usuário
          if (generos.isNotEmpty) ...[
            Text(
              'Gêneros Explorados',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: generos.map((g) {
                final isTop = g == generoFavorito;
                return Chip(
                  label: Text(g),
                  avatar: isTop ? const Icon(Icons.star, size: 16) : null,
                  backgroundColor: isTop
                      ? theme.colorScheme.primaryContainer
                      : null,
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // Reduz a escrita numérica adicionando a letra 'k' para valores de milhar ou superiores
  String _formatarNumero(int numero) {
    if (numero >= 1000) {
      return '${(numero / 1000).toStringAsFixed(1)}k';
    }
    return numero.toString();
  }
}

// Card interno reutilizável para exibição visual estruturada de uma métrica de estatística
class _StatCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  const _StatCard({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Retorna a estilização em container quadrado com cantos arredondados e cores correspondentes à métrica
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cor.withOpacity(isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icone, color: cor, size: 24),
          const Spacer(),
          Text(
            valor,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
          Text(
            titulo,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
