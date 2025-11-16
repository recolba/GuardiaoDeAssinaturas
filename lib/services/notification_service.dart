import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:intl/intl.dart';
import '../models/assinatura_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Inicializar timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));

    // Configuração Android
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Configuração iOS
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Solicitar permissões
    await _requestPermissions();

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    // Android 13+ requer permissão explícita
    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _notifications.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Ação quando a notificação é tocada
    // Pode navegar para a tela de detalhes da assinatura
  }

  Future<void> agendarNotificacoesAssinatura(Assinatura assinatura) async {
    if (!_initialized) {
      await initialize();
    }

    // Cancelar notificações anteriores desta assinatura (se houver)
    await cancelarNotificacoesAssinatura(assinatura.id);

    try {
      final dataCobranca = assinatura.proximaCobranca;
      final agora = DateTime.now();
      final dataCobrancaInicio = DateTime(dataCobranca.year, dataCobranca.month, dataCobranca.day);

      final datasNotificacoes = calcularDatasNotificacao(assinatura, agoraOverride: agora);

      // Agendar as notificações de lembrete
      for (int i = 0; i < datasNotificacoes.length; i++) {
        final dataNotificacao = datasNotificacoes[i];
        
        // Gerar ID único baseado no hash do ID da assinatura + índice
        final notificationId = _gerarIdNotificacao(assinatura.id, i);
        
        final diasRestantes = dataCobrancaInicio.difference(dataNotificacao).inDays;
        String mensagem = '';
        if (diasRestantes <= 0) {
          mensagem = 'Hoje!';
        } else if (diasRestantes == 1) {
          mensagem = 'Amanhã';
        } else {
          mensagem = 'Em $diasRestantes dias';
        }
        
        try {
          await _agendarNotificacao(
            id: notificationId,
            titulo: '⏰ Lembrete: ${assinatura.nome}',
            corpo: 'Cobrança $mensagem (${DateFormat('dd/MM/yyyy').format(dataCobranca)}). Valor: R\$ ${assinatura.valor.toStringAsFixed(2).replaceAll('.', ',')}',
            dataAgendada: dataNotificacao,
            payload: assinatura.id,
          );
        } catch (e) {
          debugPrint('Erro ao agendar notificação individual: $e');
          // Continua com a próxima notificação
        }
      }

      // Notificação no dia da cobrança (sempre agendar, mesmo se os lembretes passaram)
      final dataCobrancaNotificacao = DateTime(
        dataCobranca.year,
        dataCobranca.month,
        dataCobranca.day,
        9, // 9h da manhã
      );
      
      if (dataCobrancaNotificacao.isAfter(agora)) {
        final notificationId = _gerarIdNotificacao(assinatura.id, 1000);
        try {
          await _agendarNotificacao(
            id: notificationId,
            titulo: '💰 Cobrança Hoje: ${assinatura.nome}',
            corpo: 'A cobrança de R\$ ${assinatura.valor.toStringAsFixed(2).replaceAll('.', ',')} será realizada hoje!',
            dataAgendada: dataCobrancaNotificacao,
            payload: assinatura.id,
          );
        } catch (e) {
          debugPrint('Erro ao agendar notificação de cobrança: $e');
        }
      }
    } catch (e) {
      debugPrint('Erro geral ao agendar notificações: $e');
      // Não lança exceção, apenas registra em log
      // Isto previne que o crash de notificações encerre o app
    }
  }

  /// Calcula as datas em que as notificações de lembrete devem ser disparadas
  ///
  /// Este método é isolado para permitir testes unitários sem necessidade de
  /// invocar APIs nativas. Se `agoraOverride` for passado, ele será usado como
  /// referência temporal para cálculos (útil em testes determinísticos).
  List<DateTime> calcularDatasNotificacao(Assinatura assinatura, {DateTime? agoraOverride}) {
    final dataCobranca = assinatura.proximaCobranca;
    final diasAntes = assinatura.diasAntesNotificacao;
    final quantidade = assinatura.quantidadeNotificacoes;

    // Calcular a data da primeira notificação (X dias antes da cobrança)
    final primeiraNotificacao = DateTime(
      dataCobranca.year,
      dataCobranca.month,
      dataCobranca.day,
      9, // 9h da manhã
    ).subtract(Duration(days: diasAntes));

    final agora = agoraOverride ?? DateTime.now();
    final dataCobrancaInicio = DateTime(dataCobranca.year, dataCobranca.month, dataCobranca.day);

    // Adicionar margem de segurança: se a primeira notificação passou, agendar para hoje/amanhã
    DateTime dataNotificacaoEfetiva = primeiraNotificacao;
    if (dataNotificacaoEfetiva.isBefore(agora)) {
      // Agendar para hoje (ou amanhã se já passou as 9h)
      dataNotificacaoEfetiva = DateTime(agora.year, agora.month, agora.day, 10);
      if (dataNotificacaoEfetiva.isBefore(agora)) {
        dataNotificacaoEfetiva = DateTime(agora.year, agora.month, agora.day + 1, 9);
      }
    }

    List<DateTime> datasNotificacoes = [];

    if (quantidade == 1) {
      if (dataNotificacaoEfetiva.isBefore(dataCobrancaInicio)) {
        datasNotificacoes.add(dataNotificacaoEfetiva);
      }
    } else {
      final dataFinal = dataCobrancaInicio.subtract(const Duration(days: 1)); // Um dia antes da cobrança
      final diasTotais = dataFinal.difference(dataNotificacaoEfetiva).inDays;

      if (diasTotais > 0) {
        for (int i = 0; i < quantidade; i++) {
          final diasOffset = quantidade > 1
              ? (diasTotais * i / (quantidade - 1)).round()
              : 0;
          final dataNotificacao = dataNotificacaoEfetiva.add(Duration(days: diasOffset));

          if (dataNotificacao.isBefore(dataCobrancaInicio)) {
            if (!datasNotificacoes.any((d) => d.year == dataNotificacao.year && d.month == dataNotificacao.month && d.day == dataNotificacao.day)) {
              datasNotificacoes.add(dataNotificacao);
            }
          }
        }
      } else {
        if (dataNotificacaoEfetiva.isBefore(dataCobrancaInicio)) {
          datasNotificacoes.add(dataNotificacaoEfetiva);
        }
      }
    }

    return datasNotificacoes;
  }

  Future<void> _agendarNotificacao({
    required int id,
    required String titulo,
    required String corpo,
    required DateTime dataAgendada,
    String? payload,
  }) async {
    // Configuração Android
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'assinaturas_channel',
      'Assinaturas',
      channelDescription: 'Notificações sobre assinaturas e cobranças',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    // Configuração iOS
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Converter para TimeZone
    final scheduledDate = tz.TZDateTime.from(dataAgendada, tz.local);

    await _notifications.zonedSchedule(
      id,
      titulo,
      corpo,
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
    );
  }

  int _gerarIdNotificacao(String assinaturaId, int indice) {
    // Gera um ID único baseado no hash do ID da assinatura + índice
    final hash = assinaturaId.hashCode;
    return (hash.abs() % 1000000) + indice;
  }

  Future<void> cancelarNotificacoesAssinatura(String assinaturaId) async {
    if (!_initialized) return;

    // Cancelar todas as notificações relacionadas
    // Cancelar notificações de lembrete (0 a 9)
    for (int i = 0; i < 10; i++) {
      final id = _gerarIdNotificacao(assinaturaId, i);
      await _notifications.cancel(id);
    }
    // Cancelar notificação do dia
    final idDia = _gerarIdNotificacao(assinaturaId, 1000);
    await _notifications.cancel(idDia);
  }

  Future<void> cancelarTodasNotificacoes() async {
    if (!_initialized) return;
    await _notifications.cancelAll();
  }

  Future<List<PendingNotificationRequest>> getNotificacoesAgendadas() async {
    if (!_initialized) return [];
    return await _notifications.pendingNotificationRequests();
  }
}

