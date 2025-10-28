import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseFirestore;
import 'package:firebase_auth/firebase_auth.dart';

class Vehicle {
  String make;
  String model;
  String year;
  String vehicletype;

  int batteryCapacity;
  int originalRange;
  int currentRange;
  int batteryAge;
  int chargingCycles;
  int batterySwaps;
  String chargingType;
  String registrationNumber;
  double batteryEfficiency;

  Vehicle({
    required this.make,
    required this.model,
    required this.year,
    required this.vehicletype,
    required this.batteryCapacity,
    required this.originalRange,
    required this.currentRange,
    required this.batteryAge,
    required this.chargingCycles,
    required this.batterySwaps,
    required this.chargingType,
    required this.registrationNumber,
    required this.batteryEfficiency,
  });
}
