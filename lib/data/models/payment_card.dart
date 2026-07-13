class PaymentCard {
  const PaymentCard({
    required this.id,
    required this.holderName,
    required this.lastFour,
    required this.validThru,
    required this.cvv,
    required this.isPhysical,
    required this.balance,
    this.isFrozen = false,
    this.revealDetails = false,
    this.changePin = true,
    this.qrPayment = true,
    this.onlineShopping = false,
    this.tapPay = true,
  });

  final String id;
  final String holderName;
  final String lastFour;
  final String validThru;
  final String cvv;
  final bool isPhysical;
  final double balance;
  final bool isFrozen;
  final bool revealDetails;
  final bool changePin;
  final bool qrPayment;
  final bool onlineShopping;
  final bool tapPay;

  String get maskedNumber => revealDetails
      ? '4532  9100  7741  $lastFour'
      : '••••  ••••  ••••  $lastFour';

  String get displayCvv => revealDetails ? cvv : '•••';

  PaymentCard copyWith({
    String? id,
    String? holderName,
    String? lastFour,
    String? validThru,
    String? cvv,
    bool? isPhysical,
    double? balance,
    bool? isFrozen,
    bool? revealDetails,
    bool? changePin,
    bool? qrPayment,
    bool? onlineShopping,
    bool? tapPay,
  }) {
    return PaymentCard(
      id: id ?? this.id,
      holderName: holderName ?? this.holderName,
      lastFour: lastFour ?? this.lastFour,
      validThru: validThru ?? this.validThru,
      cvv: cvv ?? this.cvv,
      isPhysical: isPhysical ?? this.isPhysical,
      balance: balance ?? this.balance,
      isFrozen: isFrozen ?? this.isFrozen,
      revealDetails: revealDetails ?? this.revealDetails,
      changePin: changePin ?? this.changePin,
      qrPayment: qrPayment ?? this.qrPayment,
      onlineShopping: onlineShopping ?? this.onlineShopping,
      tapPay: tapPay ?? this.tapPay,
    );
  }
}
