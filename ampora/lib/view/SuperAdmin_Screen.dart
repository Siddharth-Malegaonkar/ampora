import 'package:ampora/modal/StationModal.dart';
import 'package:ampora/view/Login_Screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class SuperAdminStationScreen extends StatefulWidget {
  const SuperAdminStationScreen({super.key});

  @override
  State<SuperAdminStationScreen> createState() =>
      _SuperAdminStationScreenState();
}

class _SuperAdminStationScreenState extends State<SuperAdminStationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CollectionReference stationsRef = FirebaseFirestore.instance.collection(
    'StationDetails',
  );

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> approveStation(Station station) async {
    try {
      final snapshot =
          await stationsRef
              .where('adminEmail', isEqualTo: station.adminEmail)
              .get();

      for (var doc in snapshot.docs) {
        await doc.reference.update({'status': true});
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Station approved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error approving station: $e')));
    }
  }

  Future<void> rejectStation(Station station) async {
    try {
      final snapshot =
          await stationsRef
              .where('adminEmail', isEqualTo: station.adminEmail)
              .get();

      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('🚫 Station rejected and deleted.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error rejecting station: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0C0C0E),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF1A1A1F),
        title: Row(
          children: [
            // Back button
            InkWell(
              borderRadius: BorderRadius.circular(40),
              onTap: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) {
                      return LoginPage();
                    },
                  ),
                ); // Go back to previous screen
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C2C2E),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "Super Admin - Ampora",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.purpleAccent,
          tabs: const [Tab(text: "Pending"), Tab(text: "Approved")],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          stationStream(isPending: true),
          stationStream(isPending: false),
        ],
      ),
    );
  }

  Widget stationStream({required bool isPending}) {
    return StreamBuilder<QuerySnapshot>(
      stream: stationsRef.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.purpleAccent),
          );
        }

        final stations =
            snapshot.data!.docs
                .map(
                  (doc) => Station.fromMap(doc.data() as Map<String, dynamic>),
                )
                .where((s) => s.status != isPending)
                .toList();

        if (stations.isEmpty) {
          return Center(
            child: Text(
              isPending
                  ? "No pending stations 🎉"
                  : "No approved stations yet.",
              style: const TextStyle(color: Colors.white70),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: stations.length,
          itemBuilder: (context, index) {
            final s = stations[index];
            return AmporaStationCard(
              station: s,
              isPending: isPending,
              onApprove: () => approveStation(s),
              onReject: () => rejectStation(s),
            );
          },
        );
      },
    );
  }
}

class AmporaStationCard extends StatefulWidget {
  final Station station;
  final bool isPending;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const AmporaStationCard({
    super.key,
    required this.station,
    required this.isPending,
    required this.onApprove,
    required this.onReject,
  });

  @override
  State<AmporaStationCard> createState() => _AmporaStationCardState();
}

class _AmporaStationCardState extends State<AmporaStationCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.station;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1F),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  s.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  color: Colors.white70,
                ),
                onPressed: () => setState(() => expanded = !expanded),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(s.address, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),

          // MINI MAP
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 150,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: s.position,
                  zoom: 15,
                ),
                markers: {
                  Marker(
                    markerId: MarkerId(s.markerID.value),
                    position: s.position,
                  ),
                },
                zoomControlsEnabled: false,
                myLocationEnabled: false,
              ),
            ),
          ),
          const SizedBox(height: 10),

          // STATUS ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              statusBadge("Charging", s.isCharging),
              statusBadge("Swap", s.isSwapping),
              statusBadge("Solar", s.isSolar),
              ratingStars(s.rating),
            ],
          ),

          // EXPANDED DETAILS
          if (expanded) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children:
                  s.chargerTypes
                      .map(
                        (type) => Chip(
                          label: Text(
                            type,
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: const Color(0xFF9B5DE5),
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children:
                  s.connectors
                      .map(
                        (conn) => Chip(
                          label: Text(
                            conn,
                            style: const TextStyle(color: Colors.white),
                          ),
                          backgroundColor: Colors.purpleAccent,
                        ),
                      )
                      .toList(),
            ),
            const SizedBox(height: 8),
            if (s.isSwapping && s.batteries.isNotEmpty)
              ...s.batteries.map(
                (b) => Card(
                  color: const Color(0xFF2C2C2E),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Vehicle: ${b.vehicleName}",
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          "Available: ${b.available}/${b.total}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          "Swap Price: ₹${b.swapPrice}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          "Time: ${b.estimatedTime} min",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],

          // ACTION BUTTONS
          if (widget.isPending)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: widget.onApprove,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      label: const Text("Approve"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: widget.onReject,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      label: const Text("Reject"),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget statusBadge(String label, bool active) {
    return Row(
      children: [
        Icon(
          active ? Icons.check_circle : Icons.cancel,
          color: active ? Colors.greenAccent : Colors.redAccent,
          size: 18,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget ratingStars(int rating) {
    return Row(
      children: List.generate(
        5,
        (i) => Icon(
          i < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 16,
        ),
      ),
    );
  }
}
