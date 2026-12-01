import 'package:flutter/material.dart';

import '../../../../../core/models/paiement_model.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../widgets/gestionnaire_widgets.dart';

class GestionnairePaiementsTab extends StatelessWidget {
  final List<PaiementModel> paiements;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  const GestionnairePaiementsTab({
    super.key,
    required this.paiements,
    required this.isLoading,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final total = paiements.fold<double>(
      0,
      (sum, paiement) => sum + paiement.montant,
    );

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
        children: [
          SectionTitle(
            title: 'Paiements',
            actionLabel: 'Actualiser',
            icon: Icons.refresh,
            onAction: onRefresh,
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Revenus confirmes',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${paiements.length} paiement(s)',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _moneyLabel(total),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (isLoading && paiements.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (paiements.isEmpty)
            const EmptyState(
              icon: Icons.payments_outlined,
              title: 'Aucun paiement',
              message: 'Les paiements valides par le back apparaitront ici.',
            )
          else
            ...paiements.map(_buildPaiementCard),
        ],
      ),
    );
  }

  Widget _buildPaiementCard(PaiementModel paiement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  paiement.transactionId.isEmpty
                      ? 'Paiement #${paiement.id}'
                      : paiement.transactionId,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _statusLabel(paiement.statut),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            _moneyLabel(paiement.montant),
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _moneyLabel(double? value) {
    final amount = value ?? 0;
    return '${amount.round()} FCFA';
  }

  String _statusLabel(String value) {
    final normalized = value.toUpperCase();
    if (normalized == 'SUCCES') return 'Succes';
    if (normalized == 'VALIDE' || normalized == 'VALIDEE') return 'Valide';
    if (normalized == 'EN_ATTENTE') return 'En attente';
    if (normalized == 'ECHEC' || normalized == 'REFUSE') return 'Refuse';
    return value.isEmpty ? 'Statut non renseigne' : value;
  }
}
