import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Assist Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blueGrey,
        scaffoldBackgroundColor: const Color(0xFFECEFF1),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF263238),
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      home: const AdminDashboard(),
    );
  }
}

// ==========================================
// 1. ADMIN DASHBOARD
// ==========================================
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SUPER ADMIN"),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.tealAccent,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(icon: Icon(Icons.verified_user), text: "Approvals"),
            Tab(icon: Icon(Icons.volunteer_activism), text: "Waivers"),
            Tab(icon: Icon(Icons.list_alt), text: "Live Trips"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          PartnerApprovalScreen(),
          WaiverRequestsScreen(),
          AllTripsScreen(),
        ],
      ),
    );
  }
}

// ==========================================
// TAB 1: PARTNER VERIFICATION (Enhanced)
// ==========================================
class PartnerApprovalScreen extends StatelessWidget {
  const PartnerApprovalScreen({super.key});

  void _verifyPartner(String uid, BuildContext context) {
    FirebaseFirestore.instance.collection('partners').doc(uid).update({
      'is_verified': true,
      'status': 'approved',
    });
    // Close the dialog if open, or just show snackbar
    if (Navigator.canPop(context)) Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Partner Approved & Verified!")),
    );
  }

  void _rejectPartner(String uid, BuildContext context) {
    FirebaseFirestore.instance.collection('partners').doc(uid).update({
      'status': 'rejected',
    });
    if (Navigator.canPop(context)) Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Partner Rejected.")));
  }

  void _showPartnerDetails(
    BuildContext context,
    String uid,
    Map<String, dynamic> data,
  ) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. ID Proof Header
              Stack(
                alignment: Alignment.bottomLeft,
                children: [
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      image: data['documentUrl'] != null
                          ? DecorationImage(
                              image: NetworkImage(data['documentUrl']),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: data['documentUrl'] == null
                        ? const Center(
                            child: Icon(
                              Icons.image_not_supported,
                              size: 50,
                              color: Colors.grey,
                            ),
                          )
                        : null,
                  ),
                  Container(
                    width: double.infinity,
                    color: Colors.black54,
                    padding: const EdgeInsets.all(8),
                    child: const Text(
                      "ID / Address Proof",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 2. Personal Info
                    Text(
                      data['name'] ?? "Unknown",
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.phone, size: 18, color: Colors.green),
                        const SizedBox(width: 5),
                        Text(
                          data['phone'] ?? "No Phone",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(Icons.email, size: 18, color: Colors.grey),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            data['email'] ?? "-",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 30),

                    // 3. Stats & Info
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _infoBadge(Icons.wc, data['gender'] ?? "N/A"),
                        _infoBadge(Icons.calendar_today, "New Applicant"),
                      ],
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      "Selected Services:",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Wrap(
                      spacing: 5,
                      children: (data['services'] as List<dynamic>? ?? [])
                          .map(
                            (s) => Chip(
                              label: Text(s),
                              backgroundColor: Colors.blue.shade50,
                            ),
                          )
                          .toList(),
                    ),

                    const Divider(height: 30),

                    // 4. Action Buttons (Reject / Verify)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _rejectPartner(uid, context),
                            icon: const Icon(Icons.close),
                            label: const Text("REJECT"),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _verifyPartner(uid, context),
                            icon: const Icon(Icons.check),
                            label: const Text("VERIFY"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoBadge(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.black54),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      // Filter: Show partners where verified is FALSE
      stream: FirebaseFirestore.instance
          .collection('partners')
          .where('is_verified', isEqualTo: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.verified_user,
                  size: 60,
                  color: Colors.green.shade200,
                ),
                const SizedBox(height: 10),
                const Text("All caught up! No pending approvals."),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: docs.length,
          itemBuilder: (ctx, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            final uid = docs[i].id;

            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Avatar Letter
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.blueGrey.shade100,
                      child: Text(
                        (data['name'] ?? "U")[0].toUpperCase(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),

                    // Basic Info on Card
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data['name'] ?? "Unknown",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_android,
                                size: 14,
                                color: Colors.grey,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                data['phone'] ?? "No Phone",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Gender: ${data['gender'] ?? 'N/A'}",
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // "View Details" Arrow
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: Colors.blue,
                      ),
                      onPressed: () => _showPartnerDetails(context, uid, data),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// 3. WAIVER REQUESTS
// ==========================================
class WaiverRequestsScreen extends StatelessWidget {
  const WaiverRequestsScreen({super.key});

  void _approveWaiver(
    String reqId,
    String partnerId,
    BuildContext context,
  ) async {
    WriteBatch batch = FirebaseFirestore.instance.batch();

    // 1. Mark Request as Approved
    batch.update(
      FirebaseFirestore.instance.collection('admin_requests').doc(reqId),
      {'status': 'approved'},
    );

    // 2. Reactivate Partner Subscription
    batch.update(
      FirebaseFirestore.instance.collection('partners').doc(partnerId),
      {'subscription_status': 'active'},
    );

    await batch.commit();
    if (context.mounted)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Waiver Approved. Partner is Active.")),
      );
  }

  void _rejectWaiver(String reqId, BuildContext context) {
    FirebaseFirestore.instance.collection('admin_requests').doc(reqId).update({
      'status': 'rejected',
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Request Rejected.")));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('admin_requests')
          .where('status', isEqualTo: 'pending')
          .where('type', isEqualTo: 'subscription_waiver')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        var docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              "No waiver requests.",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return ListView.builder(
          itemCount: docs.length,
          padding: const EdgeInsets.only(top: 10),
          itemBuilder: (ctx, i) {
            var data = docs[i].data() as Map<String, dynamic>;
            Timestamp? ts = data['timestamp'];
            String dateStr = ts != null
                ? DateFormat('dd MMM').format(ts.toDate())
                : "Now";

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.volunteer_activism,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Fee Waiver Request",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        Text(
                          dateStr,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    Text(
                      "Partner: ${data['partnerName'] ?? 'Unknown'}",
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      "Reason: \"${data['reason'] ?? 'Cant pay'}\"",
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => _rejectWaiver(docs[i].id, context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text("REJECT"),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () => _approveWaiver(
                            docs[i].id,
                            data['partnerId'],
                            context,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text("APPROVE (FREE MONTH)"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ==========================================
// 4. GOD MODE (View All Trips)
// ==========================================
class AllTripsScreen extends StatelessWidget {
  const AllTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .orderBy('timestamp', descending: true)
          .limit(50)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        var docs = snapshot.data!.docs;

        return ListView.builder(
          itemCount: docs.length,
          padding: const EdgeInsets.only(top: 10),
          itemBuilder: (ctx, i) {
            var data = docs[i].data() as Map<String, dynamic>;
            String status = data['status'] ?? 'pending';
            Color color;
            switch (status) {
              case 'completed':
                color = Colors.green;
                break;
              case 'cancelled':
                color = Colors.red;
                break;
              case 'in_progress':
                color = Colors.blue;
                break;
              default:
                color = Colors.orange;
            }

            return Card(
              child: ListTile(
                leading: Icon(Icons.circle, size: 14, color: color),
                title: Text("${data['service']} (${status.toUpperCase()})"),
                subtitle: Text(
                  "Guest: ${data['guest_name']} | Partner: ${data['partnerName'] ?? 'Waiting'}",
                ),
                trailing: Text(
                  "₹${data['cost']}",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
