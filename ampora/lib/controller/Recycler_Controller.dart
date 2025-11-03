import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer';

/// Helper class to add sample recycler data to Firestore
/// Call this once to populate your database with sample data
class SampleDataHelper {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addSampleRecyclers() async {
    try {
      log("🔄 Adding sample recyclers to Firestore...");

      List<Map<String, dynamic>> sampleRecyclers = [
        {
          'companyName': 'GreenTech Battery Recyclers',
          'email': 'contact@greentech.com',
          'phone': '+919876543210',
          'address': 'Plot No. 45, Industrial Area, Viman Nagar',
          'city': 'Pune',
          'state': 'Maharashtra',
          'pincode': '411014',
          'isVerified': true,
          'isActive': true,
          'rating': 4.8,
          'reviewCount': 156,
          'services': [
            'Lithium-ion Battery Recycling',
            'Lead-acid Battery Recycling',
            'Battery Collection Service',
          ],
          'description':
              'Leading EV battery recycler with ISO certification. We handle all types of EV batteries with eco-friendly processes.',
          'establishedYear': 2018,
          'certifications': ['ISO 14001', 'R2', 'WEEEE'],
          'capacityPerMonth': '50 tons',
          'operatingHours': 'Mon-Sat: 9:00 AM - 6:00 PM',
          'logoUrl': null,
          'websiteUrl': 'https://greentech-recyclers.com',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'companyName': 'EcoCycle Solutions',
          'email': 'info@ecocycle.in',
          'phone': '+919876543211',
          'address': '12th Floor, Tech Tower, Hinjewadi Phase 2',
          'city': 'Pune',
          'state': 'Maharashtra',
          'pincode': '411057',
          'isVerified': true,
          'isActive': true,
          'rating': 4.6,
          'reviewCount': 98,
          'services': [
            'EV Battery Recycling',
            'Battery Disposal',
            'Material Recovery',
          ],
          'description':
              'Specialized in sustainable battery recycling with advanced technology. Free doorstep pickup available.',
          'establishedYear': 2020,
          'certifications': ['ISO 9001', 'ISO 14001'],
          'capacityPerMonth': '30 tons',
          'operatingHours': 'Mon-Fri: 9:00 AM - 5:00 PM',
          'logoUrl': null,
          'websiteUrl': 'https://ecocycle.in',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'companyName': 'Battery Recycle India Pvt Ltd',
          'email': 'support@batteryrecycle.in',
          'phone': '+919876543212',
          'address': 'Survey No. 78, Chakan Industrial Area',
          'city': 'Pune',
          'state': 'Maharashtra',
          'pincode': '410501',
          'isVerified': true,
          'isActive': true,
          'rating': 4.9,
          'reviewCount': 203,
          'services': [
            'Lithium-ion Recycling',
            'Battery Testing',
            'Material Extraction',
            'Battery Refurbishment',
          ],
          'description':
              'Government approved recycler with state-of-the-art facility. Best prices for old EV batteries.',
          'establishedYear': 2015,
          'certifications': ['ISO 14001', 'NABL', 'CPCB Authorized'],
          'capacityPerMonth': '100 tons',
          'operatingHours': 'Mon-Sat: 8:00 AM - 7:00 PM',
          'logoUrl': null,
          'websiteUrl': 'https://batteryrecycle.in',
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'companyName': 'ReNewBattery Co.',
          'email': 'hello@renewbattery.com',
          'phone': '+919876543213',
          'address': 'Gat No. 234, Bhosari MIDC',
          'city': 'Pune',
          'state': 'Maharashtra',
          'pincode': '411026',
          'isVerified': false,
          'isActive': true,
          'rating': 4.2,
          'reviewCount': 45,
          'services': [
            'Battery Collection',
            'Battery Disposal',
            'Recycling Consultation',
          ],
          'description':
              'Fast and reliable battery recycling services. We offer competitive rates for bulk quantities.',
          'establishedYear': 2021,
          'certifications': ['ISO 9001'],
          'capacityPerMonth': '20 tons',
          'operatingHours': 'Mon-Fri: 10:00 AM - 6:00 PM',
          'logoUrl': null,
          'websiteUrl': null,
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'companyName': 'Sustainable Energy Recyclers',
          'email': 'contact@sustenergy.in',
          'phone': '+919876543214',
          'address': 'Unit 5, Talawade Industrial Estate',
          'city': 'Pune',
          'state': 'Maharashtra',
          'pincode': '411062',
          'isVerified': true,
          'isActive': true,
          'rating': 4.7,
          'reviewCount': 134,
          'services': [
            'EV Battery Recycling',
            'Solar Battery Recycling',
            'Battery Health Assessment',
          ],
          'description':
              'Complete battery lifecycle management. From collection to recycling with full transparency.',
          'establishedYear': 2017,
          'certifications': ['ISO 14001', 'OHSAS 18001'],
          'capacityPerMonth': '40 tons',
          'operatingHours': 'Mon-Sat: 9:00 AM - 6:00 PM',
          'logoUrl': null,
          'websiteUrl': 'https://sustenergy.in',
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      // Add each recycler to Firestore
      for (var recycler in sampleRecyclers) {
        await _firestore.collection('recyclers').add(recycler);
        log("✅ Added: ${recycler['companyName']}");
      }

      log("🎉 Successfully added ${sampleRecyclers.length} sample recyclers!");
    } catch (e) {
      log("❌ Error adding sample recyclers: $e");
    }
  }
}
