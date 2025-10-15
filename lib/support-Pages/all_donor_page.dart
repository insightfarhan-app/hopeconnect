import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hopeconnect/support-Pages/Donor/donor_detail.page.dart';

class AllDonorsPage extends StatefulWidget {
  const AllDonorsPage({super.key});

  @override
  State<AllDonorsPage> createState() => _AllDonorsPageState();
}

class _AllDonorsPageState extends State<AllDonorsPage> {
  List<QueryDocumentSnapshot> allDonors = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAllDonors();
  }

  Future<void> _fetchAllDonors() async {
    setState(() => isLoading = true);

    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) return;

      final requestsSnapshot = await FirebaseFirestore.instance
          .collection('requests')
          .where('userId', isEqualTo: currentUser.uid)
          .get();

      List<QueryDocumentSnapshot> donors = [];

      for (var reqDoc in requestsSnapshot.docs) {
        final donorsSnapshot = await reqDoc.reference
            .collection('donors')
            .orderBy('timestamp', descending: true)
            .get();

        donors.addAll(donorsSnapshot.docs);
      }

      setState(() {
        allDonors = donors;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print("Error fetching donors: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "All Donation Offers",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : allDonors.isEmpty
          ? const Center(
              child: Text(
                "No donation offers yet.",
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: allDonors.length,
              itemBuilder: (context, index) {
                final donorDoc = allDonors[index];
                final donor = donorDoc.data()! as Map<String, dynamic>;

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DonorDetailPage(donor: donor),
                      ),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.redAccent.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: Colors.redAccent.withOpacity(0.2),
                          child: const Icon(
                            Icons.person,
                            size: 32,
                            color: Colors.redAccent,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                donor["donorName"] ?? "Unknown Donor",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Blood Group: ${donor["donorBloodGroup"] ?? "-"}",
                                style: const TextStyle(
                                  color: Colors.black54,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Status: ${donor["status"] ?? "pending"}",
                                style: TextStyle(
                                  color: donor["status"] == "approved"
                                      ? Colors.green
                                      : Colors.orange,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 18,
                          color: Colors.black45,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
