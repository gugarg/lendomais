import 'package:flutter/material.dart';
import '../models/leitura.dart';
import '../repositories/leitura_repository.dart';

/// Define as opções de ordenação para exibição das leituras.
enum OrdemLeitura {
  recentes,
  alfabeticaAZ,
  alfabeticaZA,
  progresso,
  genero,
}

// Serviço responsável pela regra de negócios e controle de estado reativo das leituras.
class LeituraService extends ChangeNotifier {
  final LeituraRepository _repository = LeituraRepository();
  List<Leitura> _leituras = [];
  int? _currentUserId;

  List<Leitura> get leituras => _leituras;

  // ─── Gerenciamento de Usuário ──────────────────────────────────────

  // Atualiza o ID do usuário corrente e atualiza a lista de livros pertencentes a ele.
  void updateUsuario(int? usuarioId) {
    if (_currentUserId != usuarioId) {
      _currentUserId = usuarioId;
      if (_currentUserId != null) {
        carregarLeituras();
      } else {
        _leituras = [];
        notifyListeners();
      }
    }
  }

  // ─── CRUD ─────────────────────────────────────────────────────────

  // Carrega as leituras cadastradas do usuário logado a partir do banco de dados local.
  Future<void> carregarLeituras() async {
    if (_currentUserId == null) return;
    _leituras = await _repository.getLeiturasByUsuario(_currentUserId!);
    notifyListeners();
  }

  // Registra um novo livro na lista de leituras do usuário.
  Future<void> adicionarLeitura(Leitura leitura) async {
    try {
      await _repository.insert(leitura);
      await carregarLeituras();
    } catch (e) {
      throw Exception('Falha ao adicionar leitura: $e');
    }
  }

  // Atualiza as informações completas de um registro de leitura já existente.
  Future<void> atualizarLeitura(Leitura leitura) async {
    try {
      await _repository.update(leitura);
      await carregarLeituras();
    } catch (e) {
      throw Exception('Falha ao atualizar leitura: $e');
    }
  }

  // Exclui uma leitura do banco de dados local através do seu ID.
  Future<void> removerLeitura(int id) async {
    await _repository.delete(id);
    await carregarLeituras();
  }

  // Atualiza o progresso de leitura (páginas lidas) e marca o livro como concluído se atingir o total de páginas.
  Future<void> atualizarProgresso(int id, int paginasLidas) async {
    final leitura = _leituras.firstWhere((l) => l.id == id);
    final novasPaginas = paginasLidas.clamp(0, leitura.paginasTotais);
    final concluiu = novasPaginas >= leitura.paginasTotais;

    final atualizada = leitura.copyWith(
      paginasLidas: novasPaginas,
      statusLeitura: concluiu ? 'Concluído' : leitura.statusLeitura,
      dataConclusao: concluiu ? DateTime.now() : leitura.dataConclusao,
    );

    await _repository.update(atualizada);
    await carregarLeituras();
  }

  // ─── Filtros ──────────────────────────────────────────────────────

  // Retorna uma lista filtrada pelo status da leitura.
  List<Leitura> filtrarPorStatus(String status) {
    if (status == 'Todos') return _leituras;
    return _leituras.where((l) => l.statusLeitura == status).toList();
  }

  // Realiza a filtragem dos livros com base no título pesquisado pelo usuário.
  List<Leitura> buscarPorTitulo(String query) {
    if (query.isEmpty) return _leituras;
    return _leituras.where((l) => l.tituloLivro.toLowerCase().contains(query.toLowerCase())).toList();
  }

  // Ordena a lista de leituras de acordo com a opção selecionada pelo usuário.
  List<Leitura> ordenar(List<Leitura> lista, OrdemLeitura ordem) {
    final copia = List<Leitura>.from(lista);
    switch (ordem) {
      case OrdemLeitura.recentes:
        copia.sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
        break;
      case OrdemLeitura.alfabeticaAZ:
        copia.sort((a, b) => a.tituloLivro.toLowerCase().compareTo(b.tituloLivro.toLowerCase()));
        break;
      case OrdemLeitura.alfabeticaZA:
        copia.sort((a, b) => b.tituloLivro.toLowerCase().compareTo(a.tituloLivro.toLowerCase()));
        break;
      case OrdemLeitura.progresso:
        copia.sort((a, b) => b.percentualConcluido.compareTo(a.percentualConcluido));
        break;
      case OrdemLeitura.genero:
        copia.sort((a, b) => a.genero.toLowerCase().compareTo(b.genero.toLowerCase()));
        break;
    }
    return copia;
  }

  // ─── Estatísticas (#13) ───────────────────────────────────────────

  // Retorna a quantidade total de livros que já foram marcados como concluídos.
  int get totalLivrosConcluidos {
    return _leituras.where((l) => l.statusLeitura == 'Concluído').length;
  }

  // Calcula e retorna a soma de todas as páginas lidas de todos os livros.
  int get totalPaginasLidas {
    return _leituras.fold(0, (sum, item) => sum + item.paginasLidas);
  }

  // Retorna o número de livros que estão sendo lidos atualmente.
  int get totalLivrosLendo {
    return _leituras.where((l) => l.statusLeitura == 'Lendo').length;
  }

  // Retorna a lista contendo as leituras em andamento.
  List<Leitura> get livrosLendo {
    return _leituras.where((l) => l.statusLeitura == 'Lendo').toList();
  }

  // Agrupa e conta a quantidade de livros concluídos por mês em determinado ano para os gráficos.
  Map<int, int> concluidosPorMes(int ano) {
    final map = <int, int>{};
    for (int m = 1; m <= 12; m++) {
      map[m] = 0;
    }
    for (final l in _leituras) {
      if (l.statusLeitura == 'Concluído' && l.dataConclusao != null) {
        if (l.dataConclusao!.year == ano) {
          map[l.dataConclusao!.month] = (map[l.dataConclusao!.month] ?? 0) + 1;
        }
      }
    }
    return map;
  }

  // Identifica o gênero literário mais frequente na estante do usuário.
  String get generoMaisLido {
    if (_leituras.isEmpty) return '-';
    final contagem = <String, int>{};
    for (final l in _leituras) {
      if (l.genero.isNotEmpty) {
        contagem[l.genero] = (contagem[l.genero] ?? 0) + 1;
      }
    }
    if (contagem.isEmpty) return '-';
    return contagem.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
  }

  // Calcula a média de dias necessários para a conclusão das leituras.
  double get mediaDiasConclusao {
    final concluidos = _leituras.where(
      (l) => l.statusLeitura == 'Concluído' && l.dataInicio != null && l.dataConclusao != null,
    ).toList();
    if (concluidos.isEmpty) return 0;
    final totalDias = concluidos.fold<int>(
      0,
      (sum, l) => sum + l.dataConclusao!.difference(l.dataInicio!).inDays,
    );
    return totalDias / concluidos.length;
  }

  // Retorna uma lista com todos os gêneros cadastrados pelo usuário sem repetições.
  List<String> get generosDistintos {
    return _leituras
        .map((l) => l.genero)
        .where((g) => g.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }
}
