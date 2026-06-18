import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/leitura_service.dart';
import 'login_screen.dart';
import 'estatisticas_screen.dart';

// Tela do perfil do leitor contendo configurações cadastrais, edição de avatar e resumo estatístico
class PerfilScreen extends StatelessWidget {
  const PerfilScreen({Key? key}) : super(key: key);

  // Emojis disponíveis para avatar (#15)
  static const _avatarEmojis = [
    '📚', '📖', '🦉', '🎓', '🧠', '✨', '🌟', '🔥',
    '🎯', '💡', '🌙', '☕', '🍃', '🎨', '🏆', '📝',
    '🦋', '🌈', '🐱', '🐶', '🦊', '🐼', '🦄', '🐲',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final leituraService = Provider.of<LeituraService>(context);
    final usuario = auth.usuarioAtual;
    final theme = Theme.of(context);

    if (usuario == null) return const SizedBox();

    // Renderiza o corpo do perfil contendo os campos informativos do usuário, dados estatísticos rápidos e botão de logout
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Perfil'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24.0),
        children: [
          // Avatar com emoji personalizável (#15)
          Center(
            child: GestureDetector(
              onTap: () => _selecionarAvatar(context, auth),
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      usuario.avatarEmoji,
                      style: const TextStyle(fontSize: 44),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.edit,
                        size: 14,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Toque para mudar o avatar',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Info do usuário
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Nome'),
            subtitle: Text(usuario.nome),
            trailing: IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: () => _editarNome(context, auth),
              tooltip: 'Editar nome',
            ),
          ),
          ListTile(
            leading: const Icon(Icons.email),
            title: const Text('E-mail'),
            subtitle: Text(usuario.email),
          ),
          const Divider(height: 32),

          // Estatísticas rápidas (#13)
          Text(
            'Minhas Estatísticas',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniStatCard(
                  valor: '${leituraService.leituras.length}',
                  label: 'Livros',
                  icone: Icons.library_books,
                  cor: Colors.blue,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  valor: '${leituraService.totalLivrosConcluidos}',
                  label: 'Concluídos',
                  icone: Icons.check_circle,
                  cor: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStatCard(
                  valor: '${leituraService.totalPaginasLidas}',
                  label: 'Páginas',
                  icone: Icons.description,
                  cor: Colors.amber.shade700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.category),
              title: const Text('Gênero favorito'),
              trailing: Chip(label: Text(leituraService.generoMaisLido)),
            ),
          ),
          const SizedBox(height: 8),

          // Link para estatísticas detalhadas
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EstatisticasScreen()),
              );
            },
            icon: const Icon(Icons.bar_chart),
            label: const Text('Ver estatísticas completas'),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          // Logout
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade50,
              foregroundColor: Colors.red,
            ),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sair da Conta'),
          ),
        ],
      ),
    );
  }

  // Apresenta uma modal contendo uma grade de emojis permitindo ao usuário mudar seu ícone de perfil
  void _selecionarAvatar(BuildContext context, AuthService auth) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Escolha seu avatar',
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: _avatarEmojis.length,
              itemBuilder: (ctx, index) {
                final emoji = _avatarEmojis[index];
                final isSelected = auth.usuarioAtual?.avatarEmoji == emoji;
                return GestureDetector(
                  onTap: () {
                    auth.atualizarAvatar(emoji);
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(ctx).colorScheme.primaryContainer
                          : null,
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: Theme.of(ctx).colorScheme.primary, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(emoji, style: const TextStyle(fontSize: 26)),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Apresenta um dialog para alterar o nome de usuário
  void _editarNome(BuildContext context, AuthService auth) {
    final nomeController = TextEditingController(text: auth.usuarioAtual?.nome);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar Nome'),
        content: TextField(
          controller: nomeController,
          decoration: const InputDecoration(
            labelText: 'Novo nome',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              if (nomeController.text.trim().isNotEmpty) {
                auth.atualizarNome(nomeController.text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

// Widget interno de apoio visual para representar cards compactos de contadores de estatísticas
class _MiniStatCard extends StatelessWidget {
  final String valor;
  final String label;
  final IconData icone;
  final Color cor;

  const _MiniStatCard({
    required this.valor,
    required this.label,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Renderiza o mini painel com o ícone, o valor de somatório e a legenda condizente
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cor.withOpacity(isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(height: 6),
          Text(
            valor,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: cor,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
