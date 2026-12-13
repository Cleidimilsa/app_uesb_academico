import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/aluno.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AppAcademico());
}

class AppAcademico extends StatelessWidget {
  const AppAcademico({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UESB Acadêmico',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const TelaPrincipal(),
    );
  }
}

class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  final _dbService = DatabaseService();

  final _nomeController = TextEditingController();
  final _idController = TextEditingController();
  final _nota1Controller = TextEditingController();
  final _nota2Controller = TextEditingController();

  List<Aluno> _listaAlunos = [];
  bool _carregando = false;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    _atualizarLista();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _idController.dispose();
    _nota1Controller.dispose();
    _nota2Controller.dispose();
    super.dispose();
  }

  Future<void> _atualizarLista() async {
    if (!mounted) return;
    setState(() => _carregando = true);

    try {
      final alunos = await _dbService.listarAlunos();
      if (!mounted) return;
      setState(() => _listaAlunos = alunos);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao obter dados: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  Future<void> _cadastrar() async {
    if (_salvando) return;

    final nome = _nomeController.text.trim();
    final id = int.tryParse(_idController.text.trim());

    final n1 = double.tryParse(
      _nota1Controller.text.trim().replaceAll(',', '.'),
    );
    final n2 = double.tryParse(
      _nota2Controller.text.trim().replaceAll(',', '.'),
    );

    final notasValidas = n1 != null &&
        n2 != null &&
        n1.isFinite &&
        n2.isFinite &&
        n1 >= 0 &&
        n1 <= 10 &&
        n2 >= 0 &&
        n2 <= 10;

    if (nome.isEmpty ||
        id == null ||
        id <= 0 ||
        !notasValidas ||
        n1 == null ||
        n2 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Informe nome, matrícula positiva e notas válidas entre 0 e 10.',
          ),
        ),
      );
      return;
    }

    setState(() => _salvando = true);

    try {
      final novoAluno = Aluno(
        nome: nome,
        id: id,
        anoLetivo: DateTime.now().year,
        nota1: n1,
        nota2: n2,
      );

      await _dbService.salvarAluno(novoAluno);
      if (!mounted) return;

      _nomeController.clear();
      _idController.clear();
      _nota1Controller.clear();
      _nota2Controller.clear();

      await _atualizarLista();
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aluno gravado com sucesso no Firebase!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível cadastrar: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _salvando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('UESB - Cadastro e Consulta de Alunos'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Formulário de Cadastro',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _idController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Matrícula / ID',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nomeController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Nome Completo',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nota1Controller,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Nota 1 (0 a 10)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _nota2Controller,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Nota 2 (0 a 10)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _salvando ? null : _cadastrar,
                      icon: const Icon(Icons.cloud_upload),
                      label: Text(
                        _salvando ? 'Salvando...' : 'Salvar no Firebase',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Alunos Registrados no Firestore',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _carregando ? null : _atualizarLista,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Atualizar tabela',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_carregando)
              const Center(child: CircularProgressIndicator())
            else if (_listaAlunos.isEmpty)
              const Center(
                child: Text('Nenhum aluno registrado no banco de dados.'),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Matrícula')),
                    DataColumn(label: Text('Nome')),
                    DataColumn(label: Text('Nota 1')),
                    DataColumn(label: Text('Nota 2')),
                    DataColumn(label: Text('Média Final')),
                  ],
                  rows: _listaAlunos.map((aluno) {
                    return DataRow(
                      cells: [
                        DataCell(Text(aluno.id.toString())),
                        DataCell(Text(aluno.nome)),
                        DataCell(Text(aluno.nota1.toStringAsFixed(1))),
                        DataCell(Text(aluno.nota2.toStringAsFixed(1))),
                        DataCell(
                          Text(
                            aluno.media.toStringAsFixed(1),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: aluno.media >= 7
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
