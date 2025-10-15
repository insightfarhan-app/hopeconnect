import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DonationFormPage extends StatefulWidget {
  final String requestId;
  const DonationFormPage({super.key, required this.requestId});

  @override
  State<DonationFormPage> createState() => _DonationFormPageState();
}

class _DonationFormPageState extends State<DonationFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _messageController = TextEditingController();
  final _locationController = TextEditingController();

  String? selectedBloodGroup;
  String? selectedGender;

  final bloodGroups = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"];
  final genders = ["Male", "Female", "Other"];

  bool _isSubmitting = false;

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final requestDoc = await FirebaseFirestore.instance
          .collection("requests")
          .doc(widget.requestId)
          .get();

      if (!requestDoc.exists) {
        throw Exception("Request not found");
      }

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not authenticated");
      }

      final requestOwnerId = requestDoc.data()?['userId'];

      final donorData = {
        "donorId": user.uid,
        "donorName": _nameController.text.trim(),
        "donorAge": _ageController.text.trim(),
        "donorGender": selectedGender,
        "donorPhone": _phoneController.text.trim(),
        "donorBloodGroup": selectedBloodGroup,
        "availableDate": _dateController.text.trim(),
        "location": _locationController.text.trim(),
        "message": _messageController.text.trim(),
        "timestamp": FieldValue.serverTimestamp(),
        "requestId": widget.requestId,
        "requestOwnerId": requestOwnerId,
        "status": "pending",
      };

      await FirebaseFirestore.instance
          .collection("requests")
          .doc(widget.requestId)
          .collection("donors")
          .add(donorData);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Donation info sent successfully. Please wait for the requester to contact you!",
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Donate Blood",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(0.95),
                      Colors.white.withOpacity(0.85),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromARGB(205, 255, 0, 0),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildTextField(_nameController, Icons.person, "Full Name"),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            _ageController,
                            Icons.hourglass_full,
                            "Age",
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: selectedGender,
                            decoration: _inputDecoration(
                              "Gender",
                              Icons.person,
                            ),
                            items: genders
                                .map(
                                  (g) => DropdownMenuItem(
                                    value: g,
                                    child: Text(g),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => selectedGender = val),
                            validator: (value) =>
                                value == null ? "Please select gender" : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    _buildTextField(
                      _phoneController,
                      Icons.phone,
                      "Phone Number",
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 18),
                    DropdownButtonFormField<String>(
                      value: selectedBloodGroup,
                      decoration: _inputDecoration(
                        "Blood Group",
                        Icons.bloodtype,
                      ),
                      items: bloodGroups
                          .map(
                            (bg) =>
                                DropdownMenuItem(value: bg, child: Text(bg)),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setState(() => selectedBloodGroup = val),
                      validator: (value) =>
                          value == null ? "Please select blood group" : null,
                    ),
                    const SizedBox(height: 18),
                    _buildTextField(
                      _dateController,
                      Icons.calendar_today,
                      "Available Date",
                    ),
                    const SizedBox(height: 18),
                    _buildTextField(
                      _locationController,
                      Icons.location_on,
                      "Location",
                    ),
                    const SizedBox(height: 18),
                    _buildTextField(
                      _messageController,
                      Icons.message,
                      "Message (Optional)",
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color.fromARGB(205, 255, 0, 0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        )
                      : const Text(
                          "Send Donation Info",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    IconData icon,
    String label, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: (val) =>
          (val == null || val.isEmpty) && label != "Message (Optional)"
          ? "Required"
          : null,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.redAccent),
        labelText: label,
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.redAccent),
      labelText: label,
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
