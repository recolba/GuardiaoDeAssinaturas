import 'package:flutter_test/flutter_test.dart';
import 'package:guardiao_de_assinaturas/services/notification_service.dart';
import 'package:guardiao_de_assinaturas/models/assinatura_model.dart';

void main() {
  group('NotificationService.calcularDatasNotificacao', () {
    test('quantidade == 1 -> retorna a primeira notificação (futuro)', () {
      final service = NotificationService();

      final proxima = DateTime(2025, 12, 10);
      final assinatura = Assinatura(
        nome: 'Teste',
        valor: 10.0,
        ciclo: 'mensal',
        proximaCobranca: proxima,
        isTesteGratuito: false,
        diasAntesNotificacao: 5,
        quantidadeNotificacoes: 1,
      );

      final agora = DateTime(2025, 11, 1);
      final datas = service.calcularDatasNotificacao(assinatura, agoraOverride: agora);

      expect(datas.length, 1);
      expect(datas.first, DateTime(2025, 12, 5, 9));
    });

    test('quantidade > 1 -> distribui uniformemente entre início e final', () {
      final service = NotificationService();

      final proxima = DateTime(2025, 12, 10);
      final assinatura = Assinatura(
        nome: 'Plano X',
        valor: 20.0,
        ciclo: 'mensal',
        proximaCobranca: proxima,
        isTesteGratuito: false,
        diasAntesNotificacao: 10,
        quantidadeNotificacoes: 3,
      );

      final agora = DateTime(2025, 11, 1);
      final datas = service.calcularDatasNotificacao(assinatura, agoraOverride: agora);

      expect(datas.length, 3);
      expect(datas[0], DateTime(2025, 11, 30, 9));
      expect(datas[1], DateTime(2025, 12, 4, 9));
      expect(datas[2], DateTime(2025, 12, 8, 9));
    });
  });
}
