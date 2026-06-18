import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart' show getApplicationDocumentsDirectory;
import '../models/leitura.dart';
import '../services/auth_service.dart';
import '../services/leitura_service.dart';

// Tela contendo o formulário de cadastro e edição de registros de leitura do usuário
class FormLeituraScreen extends StatefulWidget {
  final Leitura? leitura;

  const FormLeituraScreen({Key? key, this.leitura}) : super(key: key);

  @override
  State<FormLeituraScreen> createState() => _FormLeituraScreenState();
}

class _FormLeituraScreenState extends State<FormLeituraScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloController;
  late TextEditingController _autorController;
  late TextEditingController _generoController;
  late TextEditingController _paginasTotaisController;
  late TextEditingController _paginasLidasController;
  late TextEditingController _observacoesController;
  
  String _statusSelecionado = 'Lendo';
  final List<String> _statusOptions = ['Lendo', 'Concluído'];

  // Controla o gênero atualmente selecionado no menu suspenso
  String? _generoSelecionado;

  // Indica se o campo de texto para gênero personalizado deve ser exibido
  bool _mostrarOutroGenero = false;

  // Lista com as opções padrões de gêneros literários disponíveis
  final List<String> _generosOptions = [
    'Romance',
    'Ficção Científica',
    'Fantasia',
    'Terror',
    'Suspense',
    'Mistério',
    'Drama',
    'Aventura',
    'Biografia',
    'História',
    'Poesia',
    'Infantojuvenil',
    'Não Ficção',
    'Outro'
  ];

  String? _capaPath; // Caminho da capa selecionada (#12)

  @override
  void initState() {
    super.initState();
    final l = widget.leitura;
    _tituloController = TextEditingController(text: l?.tituloLivro ?? '');
    _autorController = TextEditingController(text: l?.autor ?? '');
    _generoController = TextEditingController(text: l?.genero ?? '');
    _paginasTotaisController = TextEditingController(text: l?.paginasTotais.toString() ?? '');
    _paginasLidasController = TextEditingController(text: l?.paginasLidas.toString() ?? '0');
    _observacoesController = TextEditingController(text: l?.observacoes ?? '');
    _capaPath = l?.capaPath;
    if (l != null) {
      _statusSelecionado = l.statusLeitura;
      if (l.genero.isNotEmpty) {
        if (_generosOptions.contains(l.genero)) {
          _generoSelecionado = l.genero;
          _mostrarOutroGenero = l.genero == 'Outro';
        } else {
          _generoSelecionado = 'Outro';
          _mostrarOutroGenero = true;
        }
      }
    }
  }

  // Abre a galeria de imagens para o usuário selecionar uma foto como capa do livro
  Future<void> _selecionarCapa() async {
    try {
      final picker = ImagePicker();
      final XFile? imagem = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 900,
        imageQuality: 85,
      );
      if (imagem != null) {
        // Copiar para diretório do app para persistir
        final appDir = await getApplicationDocumentsDirectory();
        final capasDir = Directory(p.join(appDir.path, 'capas'));
        if (!await capasDir.exists()) {
          await capasDir.create(recursive: true);
        }
        final nomeArquivo = '${DateTime.now().millisecondsSinceEpoch}_${p.basename(imagem.path)}';
        final destino = p.join(capasDir.path, nomeArquivo);
        await File(imagem.path).copy(destino);
        
        setState(() => _capaPath = destino);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao selecionar imagem: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Remove o vínculo da capa atualmente selecionada no formulário
  void _removerCapa() {
    setState(() => _capaPath = null);
  }

  // Valida os dados inseridos e salva a inserção ou edição do registro de leitura
  void _salvar() async {
    if (_formKey.currentState!.validate()) {
      final auth = Provider.of<AuthService>(context, listen: false);
      final leituraService = Provider.of<LeituraService>(context, listen: false);
      
      final paginasTotais = int.parse(_paginasTotaisController.text);
      int paginasLidas = int.parse(_paginasLidasController.text);
      if (paginasLidas > paginasTotais) paginasLidas = paginasTotais;

      if (_statusSelecionado == 'Concluído') {
        paginasLidas = paginasTotais;
      } else if (paginasLidas == paginasTotais && paginasTotais > 0) {
        _statusSelecionado = 'Concluído';
      }

      final novaLeitura = Leitura(
        id: widget.leitura?.id,
        usuarioId: auth.usuarioAtual!.id!,
        tituloLivro: _tituloController.text,
        autor: _autorController.text,
        genero: _generoController.text,
        paginasTotais: paginasTotais,
        paginasLidas: paginasLidas,
        statusLeitura: _statusSelecionado,
        dataInicio: widget.leitura?.dataInicio ?? DateTime.now(),
        dataConclusao: _statusSelecionado == 'Concluído' ? DateTime.now() : null,
        observacoes: _observacoesController.text,
        capaPath: _capaPath,
      );

      try {
        if (widget.leitura == null) {
          await leituraService.adicionarLeitura(novaLeitura);
        } else {
          await leituraService.atualizarLeitura(novaLeitura);
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Erro ao salvar o livro. Verifique os dados e tente novamente.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Renderiza a interface do formulário contendo os campos de texto, inputs de capa e botão para salvar
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.leitura == null ? 'Nova Leitura' : 'Editar Leitura'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _salvar,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Seletor de capa (#12)
              Center(
                child: GestureDetector(
                  onTap: _selecionarCapa,
                  child: Container(
                    width: 120,
                    height: 160,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _capaPath != null && File(_capaPath!).existsSync()
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(File(_capaPath!), fit: BoxFit.cover),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: _removerCapa,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 36,
                                color: theme.colorScheme.outline,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Adicionar\nCapa',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(labelText: 'Título do Livro *'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _autorController,
                decoration: const InputDecoration(labelText: 'Autor *'),
                validator: (v) => v!.isEmpty ? 'Campo obrigatório' : null,
              ),
              const SizedBox(height: 16),
              // Menu suspenso para seleção do gênero literário do livro
              DropdownButtonFormField<String>(
                value: _generoSelecionado,
                decoration: const InputDecoration(labelText: 'Gênero *'),
                hint: const Text('Selecione o gênero'),
                validator: (v) => v == null || v.isEmpty ? 'Campo obrigatório' : null,
                items: _generosOptions.map((String genero) {
                  return DropdownMenuItem(
                    value: genero,
                    child: Text(genero),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _generoSelecionado = newValue;
                    _mostrarOutroGenero = newValue == 'Outro';
                    if (newValue != 'Outro') {
                      _generoController.text = newValue ?? '';
                    } else {
                      if (widget.leitura != null && !_generosOptions.contains(widget.leitura!.genero)) {
                        _generoController.text = widget.leitura!.genero;
                      } else {
                        _generoController.text = '';
                      }
                    }
                  });
                },
              ),
              // Campo de texto para gênero personalizado caso "Outro" seja selecionado
              if (_mostrarOutroGenero) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _generoController,
                  decoration: const InputDecoration(
                    labelText: 'Gênero Personalizado *',
                    hintText: 'Digite o gênero do livro',
                  ),
                  validator: (v) {
                    if (_mostrarOutroGenero && (v == null || v.trim().isEmpty)) {
                      return 'Por favor, insira o gênero personalizado';
                    }
                    return null;
                  },
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _paginasTotaisController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Páginas Totais *'),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Obrigatório';
                        if (int.tryParse(v) == null || int.parse(v) <= 0) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _paginasLidasController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Páginas Lidas'),
                      validator: (v) {
                        if (v != null && v.isNotEmpty && int.tryParse(v) == null) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _statusSelecionado,
                decoration: const InputDecoration(labelText: 'Status da Leitura *'),
                items: _statusOptions.map((String status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    setState(() {
                      _statusSelecionado = newValue;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _observacoesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Observações / Resumo',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _salvar,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Salvar Leitura', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _autorController.dispose();
    _generoController.dispose();
    _paginasTotaisController.dispose();
    _paginasLidasController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }
}
