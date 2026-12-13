import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aluno.dart';

class DatabaseService {
  static final DatabaseService _instancia = DatabaseService._interno();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  DatabaseService._interno();

  factory DatabaseService() => _instancia;

  CollectionReference> get _alunosRef =>
      _firestore.collection('alunos');

  Future<void> salvarAluno(Aluno aluno) async {
    final documento = _alunosRef.doc(aluno.id.toString());

    try {
      await _firestore.runTransaction((transacao) async {
        final existente = await transacao.get(documento);

        if (existente.exists) {
          throw StateError('Já existe um aluno com essa matrícula.');
        }

        transacao.set(documento, aluno.toMap());
      });
    } catch (e) {
      if (e is StateError) rethrow;
      throw Exception('Falha ao gravar no Firestore: $e');
    }
  }

  Future<List<Aluno>> listarAlunos() async {
    try {
      final consulta = await _alunosRef.get();

      return consulta.docs.map((doc) {
        return Aluno.fromMap(doc.data());
      }).toList();
    } catch (e) {
      throw Exception('Falha ao consultar o Firestore: $e');
    }
  }
}
