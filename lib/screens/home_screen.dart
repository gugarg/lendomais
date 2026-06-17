import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/leitura_service.dart';
import '../services/meta_service.dart';
import '../widgets/continuar_lendo_card.dart';
import '../widgets/meta_card.dart';
import '../widgets/reading_chart.dart';
import '../widgets/empty_state_widget.dart';
import 'leituras_screen.dart';
import 'perfil_screen.dart';
import 'form_leitura_screen.dart';

// Tela principal que serve como contêiner para a barra de navegação inferior e abas do aplicativo
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Carrega assincronamente as leituras e a meta de leitura do usuário ao abrir a tela principal
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthService>(context, listen: false);
      final userId = auth.usuarioAtual?.id;
      Provider.of<LeituraService>(context, listen: false).updateUsuario(userId);
      if (userId != null) {
        Provider.of<MetaService>(context, listen: false).carregarMeta(userId);
      }
    });
  }

  // Lista com as telas correspondentes a cada aba da barra de navegação inferior
  final List<Widget> _telas = [
    const DashboardTab(),
    const LeiturasScreen(),
    const PerfilScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Renderiza a estrutura da tela com a aba ativa e a barra de navegação inferior estilizada
    return Scaffold(
      body: _telas[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book),
            label: 'Leituras',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

// Aba do painel inicial (Dashboard) contendo o resumo das leituras, metas e gráficos de progresso
class DashboardTab extends StatelessWidget {
  const DashboardTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final leituraService = Provider.of<LeituraService>(context);
    final theme = Theme.of(context);

    final livrosLendo = leituraService.livrosLendo;
    final temLeituras = leituraService.leituras.isNotEmpty;
    final anoAtual = DateTime.now().year;

    // Retorna a interface do dashboard se houver livros, caso contrário exibe a tela de estante vazia
    return SafeArea(
      child: temLeituras
          ? ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                // Saudação
                Text(
                  'Olá, ${auth.usuarioAtual?.nome ?? "Leitor"}! 👋',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Aqui está o resumo das suas leituras.',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                // Continuar Lendo (#6) — carrossel horizontal se > 1
                if (livrosLendo.isNotEmpty) ...[
                  if (livrosLendo.length == 1)
                    ContinuarLendoCard(leitura: livrosLendo.first)
                  else
                    SizedBox(
                      height: 140,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: livrosLendo.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          return SizedBox(
                            width: MediaQuery.of(context).size.width * 0.85,
                            child: ContinuarLendoCard(leitura: livrosLendo[index]),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 20),
                ],

                // Meta Anual (#8)
                MetaCard(livrosConcluidos: leituraService.totalLivrosConcluidos),
                const SizedBox(height: 20),

                // Estatísticas rápidas
                Row(
                  children: [
                    Expanded(
                      child: _EstatisticaCard(
                        titulo: 'Lendo',
                        valor: leituraService.totalLivrosLendo.toString(),
                        icone: Icons.auto_stories,
                        cor: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EstatisticaCard(
                        titulo: 'Concluídos',
                        valor: leituraService.totalLivrosConcluidos.toString(),
                        icone: Icons.check_circle,
                        cor: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _EstatisticaCard(
                        titulo: 'Páginas',
                        valor: _formatarNumero(leituraService.totalPaginasLidas),
                        icone: Icons.description,
                        cor: Colors.amber.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Gráfico (#5)
                ReadingChart(
                  dadosPorMes: leituraService.concluidosPorMes(anoAtual),
                  ano: anoAtual,
                ),
              ],
            )
          // Empty State (#3) — quando não tem nenhuma leitura
          : EmptyStateWidget(
              icon: Icons.library_books_outlined,
              titulo: 'Sua estante está vazia!',
              subtitulo: 'Comece registrando seu primeiro livro e acompanhe toda a sua jornada de leitura.',
              textoBotao: 'Adicionar meu primeiro livro',
              onBotaoPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormLeituraScreen()),
                );
              },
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

// Widget privado para exibição em formato de card pequeno de dados estatísticos (Páginas, Lendo, Concluídos)
class _EstatisticaCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;
  final Color cor;

  const _EstatisticaCard({
    required this.titulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Renderiza o painel estatístico compacto com ícones e valores reativos
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cor.withOpacity(isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: 24),
          const SizedBox(height: 10),
          Text(
            valor,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            titulo,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
