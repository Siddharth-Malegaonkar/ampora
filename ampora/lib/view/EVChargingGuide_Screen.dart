import 'package:flutter/material.dart';

Color parseColor(dynamic color) {
  if (color is Color) return color;
  if (color is int) return Color(color);
  if (color is String) {
    String hex = color.replaceAll("#", "");
    if (hex.length == 6) hex = "FF$hex";
    return Color(int.parse(hex, radix: 16));
  }
  return Colors.white;
}

class EVChargingGuideScreen extends StatefulWidget {
  const EVChargingGuideScreen({super.key});

  @override
  State<EVChargingGuideScreen> createState() => _EVChargingGuideScreenState();
}

class _EVChargingGuideScreenState extends State<EVChargingGuideScreen>
    with SingleTickerProviderStateMixin {
  bool showConnectors = true;
  int expandedIndex = -1;

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0C0C0E);
    const cardColor = Color(0xFF1A1A1F);

    // Data: connectors and chargers
    final connectors = [
      {
        "name": "Type 2 (AC)",
        "sub": "AC Connector",
        "icon": Icons.power,
        "color": Colors.blueAccent,
        "power": "22 kW",
        "time": "4–6 hrs",
        "info":
            "Common in Europe & India. Used for AC charging with Type 2 socket.",
        "vehicles": ["Tata Nexon EV", "MG ZS EV", "BYD Atto 3"],
        "pros": ["Widely used", "Reliable", "Standardized"],
        "cons": ["Slower than DC", "Needs onboard charger"],
      },
      {
        "name": "Bharat AC001",
        "sub": "AC Connector",
        "icon": Icons.power,
        "color": Colors.lightBlue,
        "power": "3.3 kW",
        "time": "6–8 hrs",
        "info":
            "Government AC charger standard for public use in India (3.3kW output).",
        "vehicles": ["Tata Tigor EV", "Mahindra eVerito"],
        "pros": ["Cost-effective", "Government supported"],
        "cons": ["Low power", "Slow charging"],
      },
      {
        "name": "Bharat DC001",
        "sub": "DC Connector",
        "icon": Icons.electric_bolt,
        "color": Colors.amber,
        "power": "15–20 kW",
        "time": "60–90 mins",
        "info":
            "DC fast charger standard by Indian government, suitable for compact EVs.",
        "vehicles": ["Tata Tigor EV", "Mahindra e2o Plus"],
        "pros": ["Faster than AC", "Nationwide availability"],
        "cons": ["Not for high-end EVs", "Limited power"],
      },
      {
        "name": "CHAdeMO",
        "sub": "DC Connector",
        "icon": Icons.electric_car,
        "color": Colors.purpleAccent,
        "power": "50 kW",
        "time": "30–60 mins",
        "info":
            "Japanese DC fast-charging standard used by Nissan & Mitsubishi EVs.",
        "vehicles": ["Nissan Leaf", "Mitsubishi Outlander PHEV"],
        "pros": ["Fast", "Reliable"],
        "cons": ["Not common in India", "Bulky connector"],
      },
      {
        "name": "CCS Type 2",
        "sub": "DC Connector",
        "icon": Icons.flash_on,
        "color": Colors.orangeAccent,
        "power": "50–350 kW",
        "time": "20–40 mins",
        "info":
            "Combo Charging System (CCS) supports ultra-fast DC charging globally.",
        "vehicles": ["Hyundai Kona", "Tata Punch EV", "Audi e-Tron"],
        "pros": ["Very fast", "Global standard"],
        "cons": ["Expensive setup", "Heavy cable"],
      },
    ];

    final chargers = [
      {
        "name": "AC Slow Charger",
        "icon": Icons.ev_station,
        "color": Colors.blueAccent,
        "time": "6–8 hrs",
        "cost": "₹5–8/unit",
        "info": "Ideal for home or overnight charging sessions.",
        "vehicles": ["Daily/overnight charging"],
        "pros": ["Safe", "Low cost", "Simple install"],
        "cons": ["Slow", "Limited for long trips"],
      },
      {
        "name": "AC Fast Charger",
        "icon": Icons.ev_station,
        "color": Colors.tealAccent,
        "time": "3–4 hrs",
        "cost": "₹8–10/unit",
        "info": "Medium-speed AC charger for quicker charging at offices or homes.",
        "vehicles": ["Faster home/office charging"],
        "pros": ["Faster than slow AC", "Affordable setup"],
        "cons": ["Still slower than DC", "Needs 3-phase power"],
      },
      {
        "name": "DC Fast Charger",
        "icon": Icons.flash_on,
        "color": Colors.redAccent,
        "time": "20–40 mins",
        "cost": "₹15–20/unit",
        "info": "High-power DC chargers for highways or public stations.",
        "vehicles": ["Long-distance top-ups"],
        "pros": ["Very fast", "Convenient"],
        "cons": ["High cost", "May heat battery"],
      },
    ];

    final data = showConnectors ? connectors : chargers;

    // moving highlight width: slightly wider than half pill
    final double pillHighlightWidth = (MediaQuery.of(context).size.width / 2) - 12;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  // optional back-like spacing (you can add a back icon if you want)
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Text(
                      "EV Charging Guide",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  // Close button -> pop
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1F),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Select a category to explore options",
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
              ),
              const SizedBox(height: 18),

              // Capsule Toggle (light grey with moving highlight)
              Container(
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.grey[850], // light grey track (darkish)
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.white10),
                ),
                child: Stack(
                  children: [
                    // moving highlight
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      alignment: showConnectors
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        width: pillHighlightWidth,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[700], // slightly lighter highlight
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                    ),

                    // options row
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () {
                              setState(() {
                                showConnectors = true;
                                expandedIndex = -1;
                              });
                            },
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.usb,
                                    color:
                                        showConnectors ? Colors.white : Colors.white54,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Connectors",
                                    style: TextStyle(
                                      color: showConnectors ? Colors.white : Colors.white54,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () {
                              setState(() {
                                showConnectors = false;
                                expandedIndex = -1;
                              });
                            },
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.ev_station,
                                    color:
                                        !showConnectors ? Colors.white : Colors.white54,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Charger Types",
                                    style: TextStyle(
                                      color: !showConnectors ? Colors.white : Colors.white54,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Cards -> list
              Expanded(
                child: ListView.builder(
                  // +1 so last item is the Pro Tips box
                  itemCount: data.length + 1,
                  itemBuilder: (context, index) {
                    // If last index -> Pro Tips box (scrollable with the list)
                    if (index == data.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 16.0, bottom: 30.0),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.purple.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // info icon in purple
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.purple.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.info_outline,
                                    color: Colors.purpleAccent, size: 20),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: const [
                                    Text(
                                      "Pro Tips",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      "Use AC slow charging for daily needs to maximize battery longevity. Reserve DC fast charging for long trips and urgent situations only.",
                                      style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          height: 1.4),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    // Otherwise: normal card for data[index]
                    final item = data[index];
                    final expanded = expandedIndex == index;
                    final Color color = parseColor(item["color"]);

                    final IconData leftIcon = showConnectors
                        ? (item["icon"] as IconData? ?? Icons.power)
                        : (item["icon"] as IconData? ?? Icons.ev_station);

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeInOut,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: expanded ? color.withOpacity(0.8) : Colors.white10,
                          width: expanded ? 1.3 : 0.6,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header Row (icon + name) and chevron
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: color.withOpacity(0.14),
                                    child: Icon(leftIcon, color: color, size: 22),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item["name"] as String,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (item["sub"] != null)
                                        Text(
                                          item["sub"] as String,
                                          style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 12,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),

                              // chevron button
                              IconButton(
                                icon: Icon(
                                  expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                  color: Colors.white70,
                                ),
                                onPressed: () {
                                  setState(() {
                                    expandedIndex = expanded ? -1 : index;
                                  });
                                },
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // ALWAYS VISIBLE: two equal boxes (Power & Charging Time / Cost)
                          Row(
                            children: [
                              Expanded(
                                child: _infoTile(
                                  title: item.containsKey("power") ? "Power" : "Info",
                                  value: item.containsKey("power")
                                      ? (item["power"] as String)
                                      : (item["time"] ?? item["cost"]) as String,
                                  color: color,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _infoTile(
                                  title: showConnectors ? "Charging Time" : "Avg Time/Cost",
                                  value: (item["time"] ?? item["cost"]) as String,
                                  color: color,
                                ),
                              ),
                            ],
                          ),

                          // Expanded area
                          if (expanded) ...[
                            const SizedBox(height: 12),
                            Text(
                              item["info"] as String,
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 12),

                            // “Best For” section
                           // Vehicle section
                            if (showConnectors) ...[
                              // Connectors → show Compatible Vehicles with icons and chips
                              Row(
                                children: const [
                                  Icon(Icons.directions_car, color: Colors.white, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    "Compatible Vehicles",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // vehicle names as small pill boxes
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: (item["vehicles"] as List).map<Widget>((v) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.08),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: Colors.white24, width: 0.8),
                                    ),
                                    child: Text(
                                      v,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ] else ...[
                              // Charger Types → keep original “Best For” style
                              Row(
                                children: const [
                                  Icon(Icons.star, color: Colors.white, size: 18),
                                  SizedBox(width: 8),
                                  Text(
                                    "Best For",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                (item["vehicles"] as List).join(", "),
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            const Divider(color: Colors.white10),
                            const SizedBox(height: 8),

                            // Pros / Cons section with icons
                            //  Pros section
                            Row(
                              children: const [
                                Icon(Icons.check_circle, color: Colors.white, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  "Pros",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              (item["pros"] as List).join(", "),
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 12),
                            const Divider(color: Colors.white12, height: 20),
                            const SizedBox(height: 12),

                            //  Cons section (title + icon on top-left)
                            Row(
                              children: const [
                                Icon(Icons.cancel, color: Colors.white, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  "Cons",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              (item["cons"] as List).join(", "),
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // small reusable tile used for the 2 boxes under header
  Widget _infoTile({
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.28), width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14)),
        ],
      ),
    );
  }
}
