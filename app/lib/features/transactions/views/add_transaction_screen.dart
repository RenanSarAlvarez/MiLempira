import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/financial_transaction.dart';
import '../repositories/transaction_repository.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final String uid;
  final String type;

  const AddTransactionScreen({
    super.key,
    required this.uid,
    required this.type,
  });

  @override
  ConsumerState<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  String? _categoryId;
  bool _loading = false;

  bool get _isIncome => widget.type == 'income';

  Map<String, String> get _categories => _isIncome
      ? FinancialTransaction.incomeCategories
      : FinancialTransaction.expenseCategories;

  int? _parseAmount(String value) {
    final normalized = value.trim().replaceAll(',', '.');

    if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$')
        .hasMatch(normalized)) {
      return null;
    }

    final parts = normalized.split('.');

    final whole = int.parse(parts[0]);

    final decimals = parts.length == 2
        ? int.parse(parts[1].padRight(2, '0'))
        : 0;

    final amountMinor = whole * 100 + decimals;

    if (amountMinor <= 0 || amountMinor > 100000000) {
      return null;
    }

    return amountMinor;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _saveTransaction() async {
    if (_loading || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _loading = true);

    try {
      await ref.read(transactionRepositoryProvider)
          .addTransaction(
        uid: widget.uid,
        type: widget.type,
        amountMinor: _parseAmount(
          _amountController.text,
        )!,
        description: _descriptionController.text,
        categoryId: _categoryId!,
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      debugPrint('Error guardando transacción: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo guardar la transacción.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _isIncome
        ? const Color(0xFF059669)
        : const Color(0xFFDC2626);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isIncome ? 'Nuevo ingreso' : 'Nuevo gasto',
        ),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 480,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      _isIncome
                          ? Icons.south_west_rounded
                          : Icons.north_east_rounded,
                      size: 70,
                      color: color,
                    ),

                    const SizedBox(height: 24),

                    Text(
                      _isIncome
                          ? 'Registra tu ingreso'
                          : 'Registra tu gasto',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),

                    const SizedBox(height: 32),

                    TextFormField(
                      controller: _amountController,
                      enabled: !_loading,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixText: 'L ',
                        hintText: '0.00',
                      ),
                      validator: (value) {
                        if (_parseAmount(value ?? '') == null) {
                          return 'Ingresa un monto válido.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _descriptionController,
                      enabled: !_loading,
                      maxLength: 120,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        prefixIcon: Icon(
                          Icons.description_outlined,
                        ),
                        hintText: 'Ejemplo: Supermercado',
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return 'Ingresa una descripción.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    DropdownButtonFormField<String>(
                      initialValue: _categoryId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(
                          Icons.category_outlined,
                        ),
                      ),
                      items: _categories.entries
                          .map((entry) {
                        return DropdownMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        );
                      }).toList(),

                      onChanged: _loading
                          ? null
                          : (value) {
                              setState(() {
                                _categoryId = value;
                              });
                            },

                      validator: (value) {
                        if (value == null) {
                          return 'Selecciona una categoría.';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: 32),

                    FilledButton(
                      onPressed:
                          _loading ? null : _saveTransaction,
                      child: _loading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child:
                                  CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              _isIncome
                                  ? 'Guardar ingreso'
                                  : 'Guardar gasto',
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}