class Assinatura {
  final String id;
  final String nome;
  final double valor;
  final String ciclo;
  final DateTime proximaCobranca;
  final bool isTesteGratuito;
  final int diasAntesNotificacao;
  final int quantidadeNotificacoes;
  final List<bool>? notificacoesAtivas;

  Assinatura({
    String? id,
    required this.nome,
    required this.valor,
    required this.ciclo,
    required this.proximaCobranca,
    required this.isTesteGratuito,
    this.diasAntesNotificacao = 7,
    this.quantidadeNotificacoes = 2,
    this.notificacoesAtivas,
  }) : id = id ?? DateTime.now().millisecondsSinceEpoch.toString();
}



