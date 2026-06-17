# Lendo+ 📚

Um aplicativo moderno e fluido construído em Flutter para ajudar você a gerenciar, organizar e cultivar seus hábitos de leitura. Permite cadastrar seus livros com capas personalizadas, definir metas de leitura anuais, acompanhar seu progresso diário e visualizar estatísticas e gráficos ricos sobre sua rotina literária.

## 🚀 Funcionalidades

- **Apresentação Inicial (Onboarding):** Tela de apresentação contendo slides modernos e interativos para orientar o usuário em seu primeiro acesso.
- **Autenticação:** Sistema completo de login, cadastro de contas offline e auto-login.
- **Personalização de Perfil:** Escolha de avatares expressivos usando uma lista customizada de emojis.
- **Metas Anuais de Leitura:** Defina um objetivo anual de livros para ler, acompanhe o percentual concluído e celebre ao alcançar a meta (com ganho de troféu visual).
- **Dashboard de Estatísticas:** Veja dados sobre total de livros lidos, leituras ativas, média de dias de conclusão, gêneros favoritos e nuvem de gêneros explorados.
- **Gráficos Mensais:** Acompanhe o número de livros finalizados mês a mês com um belo gráfico de barras interativo.
- **CRUD e Detalhes de Livros:** Adicione e edite livros, registre datas de início/conclusão, observações/resumos e acompanhe o percentual exato de páginas lidas.
- **Capa Personalizada:** Adicione fotos da sua galeria física de dispositivos para representar a capa dos seus livros salvos.
- **Visualização Flexível (Grade & Lista):** Alterne o modo de exibição da biblioteca entre formato de lista detalhada ou grade compacta.
- **Ordenação Avançada:** Organize seus livros com facilidade de acordo com critérios como: Mais recentes, Ordem Alfabética (A-Z e Z-A), Progresso de Leitura e Gênero Literário.
- **Armazenamento Offline:** Todos os dados persistidos localmente e com total segurança utilizando **SQLite**.

## 💻 Como Rodar o Aplicativo

Como o projeto está inicializado no seu ambiente, siga os passos abaixo para executá-lo:

### Pré-requisitos
Certifique-se de que você possui o [Flutter SDK](https://docs.flutter.dev/get-started/install/windows) configurado no seu computador.

### Passo a Passo

1. **Abra o terminal** na pasta raiz deste projeto.
2. **Baixe as dependências** executando o comando:
   ```bash
   flutter pub get
   ```
3. **Execute o aplicativo:**
   ```bash
   flutter run
   ```
4. **⚠️ IMPORTANTE: Escolha o dispositivo correto!**
   - Você deve **escolher a opção `Windows`** ou rodar em um **Emulador Android**.
   - **Não escolha o Chrome (Web)!** Como o aplicativo utiliza banco de dados SQLite local, ele é nativo para Windows/Android/iOS e não possui suporte a navegadores web comuns sem suporte FFI.

## 🛠️ Tecnologias e Bibliotecas Utilizadas

- [Flutter](https://flutter.dev/) (SDK versão >=3.0.0)
- [sqflite](https://pub.dev/packages/sqflite) e [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) para o banco de dados local.
- [provider](https://pub.dev/packages/provider) para o gerenciamento de estado reativo.
- [fl_chart](https://pub.dev/packages/fl_chart) para exibição do gráfico de barras mensal.
- [image_picker](https://pub.dev/packages/image_picker) para seleção de imagens locais do dispositivo.
- [shared_preferences](https://pub.dev/packages/shared_preferences) para persistência simples da sessão do usuário e status do onboarding.
- [path_provider](https://pub.dev/packages/path_provider) para gerenciar o armazenamento de arquivos locais.
- [flutter_launcher_icons](https://pub.dev/packages/flutter_launcher_icons) para geração automática dos ícones nativos.

## 🔍 Resolução de Problemas Comuns (Troubleshooting)

### 1. Linhas vermelhas no editor / Erro de bibliotecas ausentes
Se após uma limpeza de cache (`flutter clean`) ou ao abrir o projeto pela primeira vez surgirem erros de importação/bibliotecas faltando:
1. Abra o terminal na raiz do projeto e execute:
   ```bash
   flutter pub get
   ```
2. Se estiver utilizando o VS Code e os erros persistirem na tela:
   - Abra a Paleta de Comandos (`Ctrl + Shift + P` no Windows ou `Cmd + Shift + P` no Mac).
   - Digite e selecione: `Dart: Restart Analysis Server`.


