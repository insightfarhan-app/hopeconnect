import 'package:flutter/material.dart';
import 'package:hopeconnect/pages/homepage.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';

class DonorDetailPage extends StatelessWidget {
  final Map<String, dynamic> donor;
  const DonorDetailPage({super.key, required this.donor});

  void _callNow(String phone) async {
    final Uri uri = Uri(scheme: "tel", path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw "Could not launch dialer";
    }
  }

  Future<void> _deleteDonor(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: Lottie.asset(
            "assets/animations/loading.json",
            width: 120,
            height: 120,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );

    try {
      final requestDoc = await FirebaseFirestore.instance
          .collection("requests")
          .doc(donor["requestId"])
          .get();

      if (requestDoc.exists && requestDoc.data()?["userId"] == user.uid) {
        final querySnapshot = await FirebaseFirestore.instance
            .collection("requests")
            .doc(donor["requestId"])
            .collection("donors")
            .where("donorId", isEqualTo: donor["donorId"])
            .where("requestId", isEqualTo: donor["requestId"])
            .get();

        if (querySnapshot.docs.isNotEmpty) {
          final donorDocId = querySnapshot.docs.first.id;

          await FirebaseFirestore.instance
              .collection("requests")
              .doc(donor["requestId"])
              .collection("donors")
              .doc(donorDocId)
              .delete();

          if (context.mounted) {
            Navigator.of(context, rootNavigator: true).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Donor deleted successfully"),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false,
            );
          }
        } else {
          if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Donor not found"),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("You do not have permission to delete this donor"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error deleting donor: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirm Delete"),
        content: const Text("Are you sure you want to delete this donor?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteDonor(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = donor["status"] ?? "pending";

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Donor Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withOpacity(0.15),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: status == "approved"
                      ? Colors.green.withOpacity(0.2)
                      : status == "rejected"
                      ? Colors.red.withOpacity(0.2)
                      : Colors.orange.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: status == "approved"
                        ? Colors.green
                        : status == "rejected"
                        ? Colors.red
                        : Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              _buildInfoRow("👤 Name", donor["donorName"]),
              _buildInfoRow("🎂 Age", donor["donorAge"]),
              _buildInfoRow("🚻 Gender", donor["donorGender"]),
              _buildInfoRow("🩸 Blood Group", donor["donorBloodGroup"]),
              _buildInfoRow("📍 Location", donor["location"]),
              _buildInfoRow("📅 Available Date", donor["availableDate"]),
              _buildInfoRow("💬 Message", donor["message"] ?? "-"),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _callNow(donor["donorPhone"] ?? ""),
                      icon: const Icon(Icons.call, color: Colors.white),
                      label: const Text("Call Now"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showDeleteDialog(context),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text(
                        "Delete Donor",
                        style: TextStyle(color: Colors.red),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Expanded(
            child: Text(
              value ?? "-",
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
