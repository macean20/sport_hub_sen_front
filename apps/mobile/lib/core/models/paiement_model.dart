class PaiementModel {
  final int id;
  final double montant;
  final String transactionId;
  final String? paymentUrl;
  final String statut;

  const PaiementModel({
    required this.id,
    required this.montant,
    required this.transactionId,
    this.paymentUrl,
    required this.statut,
  });

  factory PaiementModel.fromJson(Map<String, dynamic> json) {
    return PaiementModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      montant: _readDouble(json['montant']) ?? 0,
      transactionId: json['transactionId']?.toString() ?? '',
      paymentUrl: json['paymentUrl']?.toString(),
      statut: json['statut']?.toString() ?? '',
    );
  }
}

double? _readDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
