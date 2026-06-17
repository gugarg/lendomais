import 'package:flutter/material.dart';
import '../models/meta_leitura.dart';
import '../repositories/meta_repository.dart';

/// Gerencia a meta anual de leitura do usuário (#8).
// Serviço responsável pelas regras de negócio e reatividade das metas de leitura
class MetaService extends ChangeNotifier {
  final MetaRepository _repository = MetaRepository();
  MetaLeitura? _metaAtual;
  int? _currentUserId;

  MetaLeitura? get metaAtual => _metaAtual;

  // Carrega a meta de leitura cadastrada para o ano corrente do usuário especificado
  Future<void> carregarMeta(int usuarioId) async {
    _currentUserId = usuarioId;
    final anoAtual = DateTime.now().year;
    _metaAtual = await _repository.getMetaByUsuarioAndAno(usuarioId, anoAtual);
    notifyListeners();
  }

  // Cria um novo registro de meta ou atualiza o valor se o usuário já tiver uma meta no ano atual
  Future<void> definirMeta(int quantidade) async {
    if (_currentUserId == null) return;
    final anoAtual = DateTime.now().year;

    final meta = MetaLeitura(
      id: _metaAtual?.id,
      usuarioId: _currentUserId!,
      ano: anoAtual,
      metaLivros: quantidade,
      criadoEm: _metaAtual?.criadoEm ?? DateTime.now(),
    );

    if (_metaAtual != null) {
      await _repository.update(meta);
    } else {
      await _repository.insert(meta);
    }

    _metaAtual = await _repository.getMetaByUsuarioAndAno(_currentUserId!, anoAtual);
    notifyListeners();
  }

  // Calcula a taxa de conclusão (0.0 a 1.0) da meta anual com base na quantidade de livros lidos
  double progressoMeta(int livrosConcluidos) {
    if (_metaAtual == null || _metaAtual!.metaLivros == 0) return 0.0;
    return (livrosConcluidos / _metaAtual!.metaLivros).clamp(0.0, 1.0);
  }
}
