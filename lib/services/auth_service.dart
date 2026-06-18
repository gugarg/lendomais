import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario.dart';
import '../repositories/usuario_repository.dart';

// Gerencia o estado de autenticação do usuário e persistência de sessão
class AuthService extends ChangeNotifier {
  final UsuarioRepository _repository = UsuarioRepository();
  Usuario? _usuarioAtual;

  Usuario? get usuarioAtual => _usuarioAtual;
  bool get isAuth => _usuarioAtual != null;

  AuthService() {
    _loadSession();
  }

  // Carrega as informações do usuário autenticado a partir do SharedPreferences na inicialização
  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final int? id = prefs.getInt('usuario_id');
    if (id != null) {
      _usuarioAtual = await _repository.getUsuarioById(id);
      notifyListeners();
    }
  }

  // Valida as credenciais informadas pelo usuário para realizar o login
  Future<bool> login(String loginStr, String senha) async {
    final usuario = await _repository.getUsuarioByLoginAndSenha(loginStr, senha);
    if (usuario != null) {
      _usuarioAtual = usuario;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('usuario_id', usuario.id!);
      notifyListeners();
      return true;
    }
    return false;
  }

  // Registra um novo usuário no banco e efetua login automático
  Future<bool> registrar(String nome, String email, String senha) async {
    try {
      final novoUsuario = Usuario(
        nome: nome,
        email: email,
        senha: senha,
        dataCadastro: DateTime.now(),
      );
      final id = await _repository.insert(novoUsuario);
      
      // Auto-login após cadastro
      _usuarioAtual = await _repository.getUsuarioById(id);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('usuario_id', id);
      
      notifyListeners();
      return true;
    } catch (e) {
      return false; // Possivelmente email duplicado (UNIQUE constraint)
    }
  }

  // Atualiza o emoji que representa o avatar do usuário logado
  Future<void> atualizarAvatar(String emoji) async {
    if (_usuarioAtual == null) return;
    _usuarioAtual = _usuarioAtual!.copyWith(avatarEmoji: emoji);
    await _repository.updateUsuario(_usuarioAtual!);
    notifyListeners();
  }

  // Atualiza o nome do usuário logado
  Future<void> atualizarNome(String novoNome) async {
    if (_usuarioAtual == null || novoNome.trim().isEmpty) return;
    _usuarioAtual = _usuarioAtual!.copyWith(nome: novoNome.trim());
    await _repository.updateUsuario(_usuarioAtual!);
    notifyListeners();
  }

  // Limpa os dados da sessão atual e realiza o logout do usuário
  Future<void> logout() async {
    _usuarioAtual = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('usuario_id');
    notifyListeners();
  }
}
