class Battery {
  final String vehicleName; // e.g., "Li-ion", "LFP"
  final int available; // available batteries of this type
  final int total; // total batteries
  final double swapPrice; // price for swapping
  final int estimatedTime; // estimated swap duration in minutes

  Battery({
    required this.vehicleName,
    required this.available,
    required this.total,
    required this.swapPrice,
    required this.estimatedTime,
  });

  factory Battery.fromMap(Map<String, dynamic> map) {
    return Battery(
      vehicleName: map['vehicleName'],
      available: map['available'],
      total: map['total'],
      swapPrice: map['swapPrice'],
      estimatedTime: map['estimatedTime'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'vehicleName': vehicleName,
      'available': available,
      'total': total,
      'swapPrice': swapPrice,
      'estimatedTime': estimatedTime,
    };
  }
}
