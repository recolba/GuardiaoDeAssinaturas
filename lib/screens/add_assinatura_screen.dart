import 'package:flutter/material.dart';
import '../models/assinatura_model.dart';
import 'package:intl/intl.dart';
import '../services/notification_service.dart';

class AddAssinaturaScreen extends StatefulWidget {
  const AddAssinaturaScreen({super.key});

  @override
  State<AddAssinaturaScreen> createState() => _AddAssinaturaScreenState();
}

class _AddAssinaturaScreenState extends State<AddAssinaturaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _valorController = TextEditingController();
  final _diasAntesController = TextEditingController(text: '7');
  final _quantidadeNotificacoesController = TextEditingController(text: '2');
  DateTime? _proximaCobranca;
  String _cicloSelecionado = 'Mensal';
  bool _isTesteGratuito = false;
  List<DateTime> _datasPreview = [];
  List<bool> _datasAtivas = [];

  @override
  void dispose() {
    _nomeController.dispose();
    _valorController.dispose();
    _diasAntesController.dispose();
    _quantidadeNotificacoesController.dispose();
    _diasAntesController.removeListener(_atualizarPreview);
    _quantidadeNotificacoesController.removeListener(_atualizarPreview);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _diasAntesController.addListener(_atualizarPreview);
    _quantidadeNotificacoesController.addListener(_atualizarPreview);
  }

  Future<void> _selecionarData() async {
    final DateTime? dataSelecionada = await showDatePicker(
      context: context,
      initialDate: _proximaCobranca ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      locale: const Locale('pt', 'BR'),
    );

    if (dataSelecionada != null) {
      setState(() {
        _proximaCobranca = dataSelecionada;
      });
      _atualizarPreview();
    }
  }

  void _atualizarPreview() {
    try {
      final diasAntes = int.tryParse(_diasAntesController.text) ?? 7;
      final quantidade = int.tryParse(_quantidadeNotificacoesController.text) ?? 2;

      if (_proximaCobranca == null) {
        setState(() {
          _datasPreview = [];
          _datasAtivas = [];
        });
        return;
      }

      final assinaturaPreview = Assinatura(
        nome: _nomeController.text.trim().isEmpty ? 'Preview' : _nomeController.text.trim(),
        valor: double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0.0,
        ciclo: _cicloSelecionado,
        proximaCobranca: _proximaCobranca!,
        isTesteGratuito: _isTesteGratuito,
        diasAntesNotificacao: diasAntes,
        quantidadeNotificacoes: quantidade,
      );

      final datas = NotificationService().calcularDatasNotificacao(assinaturaPreview);

      setState(() {
        _datasPreview = datas;
        // preserve previous enabled state if counts match, otherwise default to true
        if (_datasAtivas.length == datas.length) {
          // keep
        } else {
          _datasAtivas = List<bool>.filled(datas.length, true);
        }
      });
    } catch (e) {
      // ignore preview errors
      debugPrint('Erro ao gerar preview de notificações: $e');
    }
  }

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      if (_proximaCobranca == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor, selecione a data da próxima cobrança.'),
          ),
        );
        return;
      }

      final valor = double.tryParse(
        _valorController.text.replaceAll(',', '.'),
      );

      if (valor == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor, digite um valor válido.'),
          ),
        );
        return;
      }

      final diasAntes = int.tryParse(_diasAntesController.text);
      if (diasAntes == null || diasAntes < 1 || diasAntes > 30) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor, digite um número válido de dias (1 a 30).'),
          ),
        );
        return;
      }

      final quantidadeNotificacoes = int.tryParse(_quantidadeNotificacoesController.text);
      if (quantidadeNotificacoes == null || quantidadeNotificacoes < 1 || quantidadeNotificacoes > 5) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Por favor, digite um número válido de notificações (1 a 5).'),
          ),
        );
        return;
      }

      // Antes de salvar, mostrar modal de pré-visualização das notificações
      showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          final theme = Theme.of(context);
          return DraggableScrollableSheet(
            initialChildSize: 0.6,
            maxChildSize: 0.9,
            minChildSize: 0.3,
            expand: false,
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF121212),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha((0.06 * 255).round()),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.notifications_active_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Confirme as notificações', style: theme.textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 4),
                              Text(
                                '${_datasAtivas.where((e) => e).length} de ${_datasPreview.length} notificações ativas',
                                style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF9CA3AF)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _datasPreview.isEmpty
                          ? Center(child: Text('Nenhuma notificação a ser agendada', style: theme.textTheme.bodyMedium?.copyWith(color: const Color(0xFF9CA3AF))))
                          : ListView.builder(
                              controller: scrollController,
                              itemCount: _datasPreview.length,
                              itemBuilder: (context, i) {
                                final dt = _datasPreview[i];
                                final formatted = DateFormat('dd/MM/yyyy – HH:mm').format(dt);
                                final subtitle = i == _datasPreview.length - 1 ? 'Último lembrete antes da cobrança' : 'Lembrete ${i + 1}';
                                final value = _datasAtivas.length > i ? _datasAtivas[i] : true;
                                final isNext = i == 0; // first entry is the next upcoming in preview
                                return Container(
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isNext ? Colors.white.withAlpha((0.03 * 255).round()) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 16,
                                      backgroundColor: isNext ? theme.colorScheme.primary : Colors.white.withAlpha((0.06 * 255).round()),
                                      child: Icon(
                                        Icons.notifications_rounded,
                                        size: 16,
                                        color: isNext ? Colors.white : theme.colorScheme.primary,
                                      ),
                                    ),
                                    title: Text(formatted, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white)),
                                    subtitle: Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF9CA3AF))),
                                    trailing: Switch(
                                      value: value,
                                      activeThumbColor: theme.colorScheme.primary,
                                      onChanged: (v) {
                                        setState(() {
                                          if (_datasAtivas.length != _datasPreview.length) {
                                            _datasAtivas = List<bool>.filled(_datasPreview.length, true);
                                          }
                                          _datasAtivas[i] = v;
                                        });
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: BorderSide(color: Colors.white.withAlpha((0.06 * 255).round())),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Voltar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              final assinatura = Assinatura(
                                nome: _nomeController.text.trim(),
                                valor: valor,
                                ciclo: _cicloSelecionado,
                                proximaCobranca: _proximaCobranca!,
                                isTesteGratuito: _isTesteGratuito,
                                diasAntesNotificacao: diasAntes,
                                quantidadeNotificacoes: quantidadeNotificacoes,
                                notificacoesAtivas: _datasAtivas.isNotEmpty ? _datasAtivas : null,
                              );
                              Navigator.of(context).pop(true);
                              Navigator.of(context).pop(assinatura);
                            },
                            child: const Text('Confirmar e Salvar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/logo.png',
              height: 28,
              errorBuilder: (c, e, s) => const SizedBox.shrink(),
            ),
            const SizedBox(width: 10),
            Text(
              'Adicionar Assinatura',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        elevation: 0,
        centerTitle: false,
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        scrolledUnderElevation: 1,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withAlpha((0.2 * 255).round()),
                    colorScheme.secondary.withAlpha((0.15 * 255).round()),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withAlpha((0.3 * 255).round()),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.add_circle_rounded,
                      color: colorScheme.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Nova Assinatura',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Preencha os dados abaixo',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Informações Básicas',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nomeController,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Nome da Assinatura',
                hintText: 'Ex: Netflix, Spotify, etc.',
                prefixIcon: Icon(
                  Icons.label_rounded,
                  color: colorScheme.primary,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, digite o nome da assinatura';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _valorController,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Valor',
                hintText: '0,00',
                prefixIcon: Icon(
                  Icons.attach_money_rounded,
                  color: colorScheme.primary,
                ),
                prefixText: 'R\$ ',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor, digite o valor';
                }
                if (double.tryParse(value.replaceAll(',', '.')) == null) {
                  return 'Por favor, digite um valor válido';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Configurações',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _cicloSelecionado,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                labelText: 'Ciclo de Cobrança',
                prefixIcon: Icon(
                  Icons.repeat_rounded,
                  color: colorScheme.primary,
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Mensal',
                  child: Text('Mensal'),
                ),
                DropdownMenuItem(
                  value: 'Anual',
                  child: Text('Anual'),
                ),
                DropdownMenuItem(
                  value: 'Semanal',
                  child: Text('Semanal'),
                ),
                DropdownMenuItem(
                  value: 'Trimestral',
                  child: Text('Trimestral'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _cicloSelecionado = value!;
                });
              },
            ),
            const SizedBox(height: 20),
            InkWell(
              onTap: _selecionarData,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Próxima Cobrança',
                  prefixIcon: Icon(
                    Icons.calendar_today_rounded,
                    color: colorScheme.primary,
                  ),
                  suffixIcon: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                ),
                child: Text(
                  _proximaCobranca == null
                      ? 'Selecione a data'
                      : '${_proximaCobranca!.day}/${_proximaCobranca!.month}/${_proximaCobranca!.year}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _proximaCobranca == null
                        ? const Color(0xFF6B7280)
                        : Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFF2D2D2D),
                  width: 1,
                ),
              ),
              child: CheckboxListTile(
                title: Text(
                  'Período de teste gratuito',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                subtitle: Text(
                  'Marque se esta assinatura tem período de teste',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
                value: _isTesteGratuito,
                fillColor: WidgetStateProperty.all(colorScheme.primary),
                onChanged: (value) {
                  setState(() {
                    _isTesteGratuito = value ?? false;
                  });
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    colorScheme.primary.withAlpha((0.15 * 255).round()),
                    colorScheme.secondary.withAlpha((0.1 * 255).round()),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colorScheme.primary.withAlpha((0.2 * 255).round()),
                  width: 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Notificações',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Configure quando e quantas vezes ser notificado',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF9CA3AF),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _diasAntesController,
                          style: theme.textTheme.bodyLarge,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Dias Antes',
                            hintText: '7',
                            prefixIcon: Icon(
                              Icons.schedule_rounded,
                              color: colorScheme.primary,
                            ),
                            suffixText: 'dias',
                            helperText: 'Começar a notificar X dias antes',
                            helperMaxLines: 2,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Obrigatório';
                            }
                            final dias = int.tryParse(value);
                            if (dias == null || dias < 1 || dias > 30) {
                              return 'Entre 1 e 30';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_datasPreview.isNotEmpty) ...[
                        Text(
                          'Pré-visualização de notificações',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _datasPreview.length,
                          itemBuilder: (context, i) {
                            final dt = _datasPreview[i];
                            final formatted = DateFormat('dd/MM/yyyy – HH:mm').format(dt);
                            return SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                formatted,
                                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white),
                              ),
                              subtitle: Text(
                                i == _datasPreview.length - 1 ? 'Último lembrete antes da cobrança' : 'Lembrete ${i + 1}',
                                style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF9CA3AF)),
                              ),
                              value: _datasAtivas.length > i ? _datasAtivas[i] : true,
                              onChanged: (v) {
                                setState(() {
                                  if (_datasAtivas.length != _datasPreview.length) {
                                    _datasAtivas = List<bool>.filled(_datasPreview.length, true);
                                  }
                                  _datasAtivas[i] = v;
                                });
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _quantidadeNotificacoesController,
                          style: theme.textTheme.bodyLarge,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Quantidade',
                            hintText: '2',
                            prefixIcon: Icon(
                              Icons.notifications_rounded,
                              color: colorScheme.primary,
                            ),
                            suffixText: 'vezes',
                            helperText: 'Número de notificações',
                            helperMaxLines: 2,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Obrigatório';
                            }
                            final quantidade = int.tryParse(value);
                            if (quantidade == null || quantidade < 1 || quantidade > 5) {
                              return 'Entre 1 e 5';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [
                    colorScheme.primary,
                    colorScheme.secondary,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.primary.withAlpha((0.4 * 255).round()),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: _salvar,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 18.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle_rounded, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Salvar Assinatura',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}



