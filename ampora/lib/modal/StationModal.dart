import 'package:ampora/modal/BatteryModal.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';

class Station {
  final String name;
  final LatLng position;
  final String price;
  final int available;
  final String type;
  final Color color;
  final MarkerId markerId;
  final String address;
  final List<String> chargerTypes;
  final List<String> connectors;
  final int rating;
  final int total;
  final List<Battery> batteries;
  final bool isSwapping; // supports battery swap
  final bool isSolar; // solar-powered
  final bool isCharging;

  var charging; // supports charging (optional if needed)

  Station({
    required this.name,
    required this.position,
    required this.price,
    required this.available,
    required this.type,
    required this.color,
    required this.markerId,
    required this.address,
    required this.chargerTypes,
    required this.connectors,
    required this.rating,
    required this.total,
    this.batteries = const [],
    this.isSwapping = false,
    this.isSolar = false,
    this.isCharging = false,
  });

  factory Station.fromMap(Map<String, dynamic> map) {
    return Station(
      name: map['name'],
      position: map['position'],
      price: map['price'],
      available: map['available'],
      type: map['type'],
      color: map['color'],
      markerId: map['markerId'],
      address: map["address"],
      chargerTypes: map["chargertypes"],
      connectors: map["connectors"],
      rating: map["rating"],
      total: map["total"],
      batteries:
          map['batteries'] != null
              ? List<Battery>.from(
                map['batteries'].map((b) => Battery.fromMap(b)),
              )
              : [],
      isSwapping: map['isSwapping'] ?? false,
      isSolar: map['isSolar'] ?? false,
      isCharging: map['isCharging'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'position': position,
      'price': price,
      'available': available,
      'type': type,
      'color': color,
      'markerId': markerId,
      'address': address,
      'chargerTypes': chargerTypes,
      'connectors': connectors,
      'rating': rating,
      'total': total,
      'batteries': batteries.map((b) => b.toMap()).toList(),
      'swapping': isSwapping,
      'solar': isSolar,
      'charging': isCharging,
    };
  }
}
