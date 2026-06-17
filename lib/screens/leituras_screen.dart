import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/leitura_service.dart';
import '../widgets/leitura_card.dart';
import '../widgets/leitura_grid_card.dart';
import '../widgets/empty_state_widget.dart';
import 'form_leitura_screen.dart';

// Tela que apresenta a biblioteca de leituras com opções de filtro, busca textual e ordenação dinâmica
class LeiturasScreen extends StatefulWidget {
  const LeiturasScreen({Key? key}) : super(key: key);

  @override
  State<LeiturasScreen> createState() => _LeiturasScreenState();
}

class _LeiturasScreenState extends State<LeiturasScreen> {
  String _filtroStatus = 'Todos';
  String _busca = '';
  bool _isGridView = false; // (#9) Toggle lista/grid
  OrdemLeitura _ordemAtual = OrdemLeitura.recentes; // (#10) Ordenação

  static const _nomeOrdem = {
    OrdemLeitura.recentes: 'Mais recentes',
    OrdemLeitura.alfabeticaAZ: 'A → Z',
    OrdemLeitura.alfabeticaZA: 'Z → A',
    OrdemLeitura.progresso: 'Por progresso',
    OrdemLeitura.genero: 'Por gênero',
  };

  @override
  Widget build(BuildContext context) {
    final leituraService = Provider.of<LeituraService>(context);
    
    var leiturasFiltradas = leituraService.filtrarPorStatus(_filtroStatus);
    if (_busca.isNotEmpty) {
      leiturasFiltradas = leiturasFiltradas
          .where((l) => l.tituloLivro.toLowerCase().contains(_busca.toLowerCase()))
          .toList();
    }
    leiturasFiltradas = leituraService.ordenar(leiturasFiltradas, _ordemAtual);

    // Constrói a árvore de componentes da biblioteca, chaveando entre lista ou grade dependendo do estado
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Leituras'),
        actions: [
          // Toggle Grid/Lista (#9)
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list : Icons.grid_view),
            tooltip: _isGridView ? 'Modo lista' : 'Modo grade',
            onPressed: () {
              setState(() => _isGridView = !_isGridView);
            },
          ),
          // Menu de ordenação (#10)
          PopupMenuButton<OrdemLeitura>(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar',
            onSelected: (ordem) {
              setState(() => _ordemAtual = ordem);
            },
            itemBuilder: (context) => OrdemLeitura.values.map((ordem) {
              return PopupMenuItem(
                value: ordem,
                child: Row(
                  children: [
                    if (ordem == _ordemAtual)
                      Icon(Icons.check, size: 18, color: Theme.of(context).colorScheme.primary)
                    else
                      const SizedBox(width: 18),
                    const SizedBox(width: 8),
                    Text(_nomeOrdem[ordem]!),
                  ],
                ),
              );
            }).toList(),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FormLeituraScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Campo de busca
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Buscar por título...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() => _busca = value);
              },
            ),
          ),

          // Chips de filtro
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: ['Todos', 'Lendo', 'Concluído'].map((status) {
                final isSelected = _filtroStatus == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _filtroStatus = status);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // Conteúdo
          Expanded(
            child: leiturasFiltradas.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.search_off,
                    titulo: 'Nenhuma leitura encontrada',
                    subtitulo: _busca.isNotEmpty
                        ? 'Tente buscar por outro título'
                        : 'Adicione um livro para começar!',
                    textoBotao: _busca.isEmpty ? 'Adicionar livro' : null,
                    onBotaoPressed: _busca.isEmpty
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const FormLeituraScreen()),
                            );
                          }
                        : null,
                  )
                : _isGridView
                    // Grid View (#9)
                    ? GridView.builder(
                        padding: const EdgeInsets.all(12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.55,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: leiturasFiltradas.length,
                        itemBuilder: (context, index) {
                          return LeituraGridCard(leitura: leiturasFiltradas[index]);
                        },
                      )
                    // Lista View
                    : ListView.builder(
                        itemCount: leiturasFiltradas.length,
                        itemBuilder: (context, index) {
                          return LeituraCard(leitura: leiturasFiltradas[index]);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormLeituraScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
