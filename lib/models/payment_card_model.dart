class PaymentCard {
  final int? id;
  final String cardNumber;
  final String expiryDate;
  final String cvv;
  final String cardHolder;

  PaymentCard({
    this.id,
    required this.cardNumber,
    required this.expiryDate,
    required this.cvv,
    required this.cardHolder,
  });

  // Convertir a Map para guardar en SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cardNumber': cardNumber,
      'expiryDate': expiryDate,
      'cvv': cvv,
      'cardHolder': cardHolder,
    };
  }

  // Crear objeto desde la base de datos
  factory PaymentCard.fromMap(Map<String, dynamic> map) {
    return PaymentCard(
      id: map['id'],
      cardNumber: map['cardNumber'],
      expiryDate: map['expiryDate'],
      cvv: map['cvv'],
      cardHolder: map['cardHolder'],
    );
  }
}