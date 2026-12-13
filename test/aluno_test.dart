import 'package:flutter_test/flutter_test.dart';
import 'package:app_uesb_academico/models/aluno.dart';

void main() {
  group('Testes da classe Aluno', () {
    test('Calcula corretamente a média aritmética', () {
      final aluno = Aluno(
        nome: 'Lucas',
        id: 1,
        anoLetivo: DateTime.now().year,
        nota1: 8.0,
        nota2: 6.0,
      );

      expect(aluno.media, 7.0);
    });

    test('Rejeita matrícula menor ou igual a zero', () {
      expect(
        () => Aluno(
          nome: 'Ana',
          id: -1,
          anoLetivo: DateTime.now().year,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Rejeita ano letivo fora do intervalo definido', () {
      expect(
        () => Aluno(
          nome: 'Ana',
          id: 2,
          anoLetivo: 2010,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Serializa e reconstrói os dados do aluno', () {
      final original = Aluno(
        nome: 'Carla',
        id: 15,
        anoLetivo: DateTime.now().year,
        nota1: 9.0,
        nota2: 10.0,
      );

      final mapa = original.toMap();
      final reconstruido = Aluno.fromMap(mapa);

      expect(reconstruido.nome, 'Carla');
      expect(reconstruido.id, 15);
      expect(reconstruido.ano, DateTime.now().year);
      expect(reconstruido.media, 9.5);
    });
  });
}
