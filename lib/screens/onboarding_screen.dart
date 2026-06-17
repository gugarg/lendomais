import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tela de onboarding para novos usuários (#2).
// Tela de apresentação e tutoriais iniciais para novos usuários
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onConcluido;

  const OnboardingScreen({Key? key, required this.onConcluido}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _paginaAtual = 0;

  static const _slides = [
    _SlideData(
      emoji: '📚',
      titulo: 'Registre seus Livros',
      descricao: 'Organize todas as suas leituras em um só lugar. '
          'Adicione livros, acompanhe páginas e mantenha seu histórico completo.',
      cor: Color(0xFF4FC3F7),
    ),
    _SlideData(
      emoji: '📊',
      titulo: 'Acompanhe seu Progresso',
      descricao: 'Visualize estatísticas detalhadas, gráficos mensais '
          'e acompanhe a evolução de cada leitura em tempo real.',
      cor: Color(0xFF81C784),
    ),
    _SlideData(
      emoji: '🏆',
      titulo: 'Alcance suas Metas',
      descricao: 'Defina metas anuais de leitura e acompanhe '
          'seu progresso rumo aos seus objetivos literários.',
      cor: Color(0xFFFFB74D),
    ),
  ];

  // Passa para o próximo slide do carrossel ou finaliza o onboarding se for o último
  void _avancar() {
    if (_paginaAtual < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _concluirOnboarding();
    }
  }

  // Registra no cache que o onboarding já foi concluído para não exibir novamente no próximo login
  void _concluirOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    widget.onConcluido();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Constrói a interface com o PageView dos slides, bolinhas indicadoras e botão de avançar
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Botão pular
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _concluirOnboarding,
                child: const Text('Pular'),
              ),
            ),

            // Slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _paginaAtual = index);
                },
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return _SlideWidget(data: slide);
                },
              ),
            ),

            // Indicadores
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final isAtivo = index == _paginaAtual;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: isAtivo ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isAtivo
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),

            // Botão de ação
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _avancar,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    _paginaAtual == _slides.length - 1 ? 'Começar' : 'Próximo',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  final String emoji;
  final String titulo;
  final String descricao;
  final Color cor;

  const _SlideData({
    required this.emoji,
    required this.titulo,
    required this.descricao,
    required this.cor,
  });
}

// Widget interno responsável por apresentar as informações do slide com layouts centralizados
class _SlideWidget extends StatelessWidget {
  final _SlideData data;

  const _SlideWidget({required this.data});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Retorna a interface do slide, incluindo ilustração e legendas formatadas
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: data.cor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(data.emoji, style: const TextStyle(fontSize: 64)),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            data.titulo,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            data.descricao,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
