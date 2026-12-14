import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../auth/repositories/auth_repository.dart';
import '../../profile/repositories/profile_repository.dart';
import '../../profile/views/profile_setup_screen.dart';

import '../../transactions/models/financial_transaction.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../../transactions/views/add_transaction_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authStateProvider).asData?.value;

    if (session == null || !session.emailVerified) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final profile = ref.watch(
      userProfileProvider(session.uid),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('MiLempira'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              try {
                await ref
                    .read(authRepositoryProvider)
                    .signOut();
              } catch (_) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'No se pudo cerrar la sesión.',
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: profile.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),

        error: (error, stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                ),
                const SizedBox(height: 16),

                const Text(
                  'No se pudo cargar tu perfil.',
                ),

                const SizedBox(height: 16),

                FilledButton(
                  onPressed: () {
                    ref.invalidate(
                      userProfileProvider(session.uid),
                    );
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),

        data: (user) {
          if (user == null) {
            return const ProfileSetupScreen();
          }

          return _FinancialDashboard(
            key: ValueKey(session.uid),
            uid: session.uid,
            firstName: user.firstName,
          );
        },
      ),
    );
  }
}

class _FinancialDashboard extends ConsumerWidget {
  final String uid;
  final String firstName;

  const _FinancialDashboard({
    super.key,
    required this.uid,
    required this.firstName,
  });

  static final _money = NumberFormat.currency(
    locale: 'en_US',
    symbol: 'L ',
    decimalDigits: 2,
  );

  String _formatMoney(int amountMinor) {
    return _money.format(amountMinor / 100);
  }

  Future<void> _openTransaction(
    BuildContext context,
    String type,
  ) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddTransactionScreen(
          uid: uid,
          type: type,
        ),
      ),
    );

    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transacción guardada correctamente.'),
        ),
      );
    }
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    WidgetRef ref,
    FinancialTransaction transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar transacción'),
          content: Text(
            '¿Deseas eliminar "${transaction.description}"? '
            'Esta acción actualizará tu saldo y no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref
          .read(transactionRepositoryProvider)
          .deleteTransaction(
            uid: uid,
            transactionId: transaction.id,
          );
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudo eliminar la transacción.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(
      transactionsProvider(uid),
    );

    final theme = Theme.of(context);

    return transactions.when(
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),

      error: (error, stackTrace) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 60),

              const SizedBox(height: 16),

              const Text(
                'No se pudieron cargar las transacciones.',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              FilledButton(
                onPressed: () {
                  ref.invalidate(
                    transactionsProvider(uid),
                  );
                },
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),

      data: (items) {
        final incomeMinor = items
            .where((item) => item.isIncome)
            .fold<int>(
              0,
              (total, item) => total + item.amountMinor,
            );

        final expenseMinor = items
            .where((item) => !item.isIncome)
            .fold<int>(
              0,
              (total, item) => total + item.amountMinor,
            );

        final balanceMinor = incomeMinor - expenseMinor;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 700,
              ),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Tu espacio financiero',
                    style: theme.textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 4),

                  Text(
                    '¡Hola, $firstName!',
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF065F46),
                          Color(0xFF047857),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Saldo registrado',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 15,
                          ),
                        ),

                        const SizedBox(height: 12),

                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _formatMoney(balanceMinor),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        const Text(
                          'Total histórico',
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),

                        const SizedBox(height: 20),

                        const Divider(
                          color: Colors.white24,
                        ),

                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _BalanceItem(
                                title: 'Ingresos',
                                amount: _formatMoney(
                                  incomeMinor,
                                ),
                                icon: Icons.south_west,
                                color: const Color(
                                  0xFF6EE7B7,
                                ),
                              ),
                            ),

                            Expanded(
                              child: _BalanceItem(
                                title: 'Gastos',
                                amount: _formatMoney(
                                  expenseMinor,
                                ),
                                icon: Icons.north_east,
                                color: const Color(
                                  0xFFFCA5A5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          title: 'Agregar ingreso',
                          icon: Icons.south_west_rounded,
                          color: const Color(0xFF059669),
                          onTap: () {
                            _openTransaction(
                              context,
                              'income',
                            );
                          },
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _ActionButton(
                          title: 'Agregar gasto',
                          icon: Icons.north_east_rounded,
                          color: const Color(0xFFDC2626),
                          onTap: () {
                            _openTransaction(
                              context,
                              'expense',
                            );
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  Text(
                    'Transacciones recientes',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 40,
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 64,
                            color: theme.colorScheme
                                .onSurfaceVariant,
                          ),

                          const SizedBox(height: 16),

                          const Text(
                            'Todavía no tienes movimientos',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Registra tu primer ingreso o gasto.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                  ...items.map((transaction) {
                    final color = transaction.isIncome
                        ? const Color(0xFF059669)
                        : const Color(0xFFDC2626);

                    final sign =
                        transaction.isIncome ? '+' : '-';

                    final date = transaction.date == null
                        ? 'Sincronizando...'
                        : DateFormat('dd/MM/yyyy')
                            .format(transaction.date!);

                    return Card(
                      margin: const EdgeInsets.only(
                        bottom: 10,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              color.withAlpha(30),
                          child: Icon(
                            transaction.isIncome
                                ? Icons.south_west
                                : Icons.north_east,
                            color: color,
                          ),
                        ),

                        title: Text(
                          transaction.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),

                        subtitle: Text(
                          '${transaction.categoryName}\n$date',
                        ),

                        isThreeLine: true,

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$sign${_formatMoney(
                                transaction.amountMinor,
                              )}',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            IconButton(
                              tooltip: 'Eliminar transacción',
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 20,
                              ),
                              onPressed: () {
                                _deleteTransaction(
                                  context,
                                  ref,
                                  transaction,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BalanceItem extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const _BalanceItem({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 18),

            const SizedBox(width: 6),

            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withAlpha(25),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 8,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: color,
                size: 32,
              ),

              const SizedBox(height: 10),

              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}