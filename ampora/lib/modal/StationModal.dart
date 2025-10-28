import 'package:ampora/modal/BatteryModal.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';

class Station {
  final String name;
  final LatLng position;
  final String price;
  final int available;
  final String type;
  //final Color color;
  final MarkerId markerID;
  final String address;
  final List<String> chargerTypes;
  final List<String> connectors;
  final int rating;
  final int total;
  final List<Battery> batteries;
  final bool isSwapping; // supports battery swap
  final bool isSolar; // solar-powered
  final bool isCharging;
  final int? openingTime;
  final int? closingTime;
  final String? phoneNumber;
  final String? stationImage;
  final bool status;
  final String? adminEmail;

  //var charging; // supports charging (optional if needed)

  Station({
    required this.name,
    required this.position,
    required this.price,
    required this.available,
    required this.type,
    //required this.color,
    required this.markerID,
    required this.address,
    required this.chargerTypes,
    required this.connectors,
    required this.rating,
    required this.total,
    this.batteries = const [],
    this.isSwapping = false,
    this.isSolar = false,
    this.isCharging = false,
    this.openingTime,
    this.closingTime,
    this.phoneNumber,
    this.stationImage,
    this.status = false,
    this.adminEmail,
  });

  bool get isOpenNow {
    if (openingTime == null || closingTime == null) return true;
    final now = DateTime.now();
    final current = now.hour * 100 + now.minute;

    if (closingTime! > openingTime!) {
      return current >= openingTime! && current < closingTime!;
    } else {
      return current >= openingTime! || current < closingTime!;
    }
  }

  String formatTime(int time) {
    final hour = time ~/ 100;
    final minute = time % 100;
    final period = hour >= 12 ? 'PM' : 'AM';
    final formattedHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return "$formattedHour:${minute.toString().padLeft(2, '0')} $period";
  }

  factory Station.fromMap(Map<String, dynamic> map) {
    List<String> parseList(dynamic value) {
      if (value == null) return [];
      if (value is List) return List<String>.from(value);
      if (value is String)
        return value.split(',').map((e) => e.trim()).toList();
      return [];
    }

    return Station(
      name: map['name'] ?? 'Unknown Station',
      position: LatLng(
        (map['latitude'] ?? 0).toDouble(),
        (map['longitude'] ?? 0).toDouble(),
      ),
      price: map['price']?.toString() ?? 'N/A',
      available: (map['available'] ?? 0).toInt(),
      type: map['type'] ?? 'charge',
      markerID: MarkerId(map['markerID'] ?? 'unknown_marker'),
      address: map['address'] ?? '',
      chargerTypes: parseList(map['chargerTypes']),
      connectors: parseList(map['connectors']),
      rating: (map['rating'] ?? 0).toInt(),
      total: (map['total'] ?? 0).toInt(),
      batteries:
          map['batteries'] != null
              ? List<Battery>.from(
                (map['batteries'] as List).map((b) => Battery.fromMap(b)),
              )
              : [],
      isSwapping: map['isSwapping'] ?? false,
      isSolar: map['isSolar'] ?? false,
      isCharging: map['isCharging'] ?? false,
      openingTime:
          map['openingTime'] != null
              ? int.tryParse(map['openingTime'].toString())
              : null,
      closingTime:
          map['closingTime'] != null
              ? int.tryParse(map['closingTime'].toString())
              : null,
      phoneNumber: map['phoneNumber']?.toString(),
      stationImage: map['stationImage'],
      status: map['status'],
      adminEmail: map['adminEmail'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'latitude': position.latitude,
      'longitude': position.longitude,
      'price': price,
      'available': available,
      'type': type,
      'markerID': markerID.value,
      'address': address,
      'chargerTypes': chargerTypes,
      'connectors': connectors,
      'rating': rating,
      'total': total,
      'batteries': batteries.map((b) => b.toMap()).toList(),
      'isSwapping': isSwapping,
      'isSolar': isSolar,
      'isCharging': isCharging,
      'openingTime': openingTime?.toString(),
      'closingTime': closingTime?.toString(),
      'phoneNumber': phoneNumber,
      'stationImage': stationImage,
      'status': status,
      'adminEmail': adminEmail,
    };
  }
}

extension StationColor on Station {
  Color get color {
    switch (type.toLowerCase()) {
      case 'charge':
        return Colors.purpleAccent;
      case 'swap':
        return Colors.blueAccent;
      case 'solar':
        return Colors.greenAccent;
      default:
        return Colors.purpleAccent;
    }
  }
}
