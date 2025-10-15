import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lottie/lottie.dart';
import 'package:uuid/uuid.dart';

class RequestPage extends StatefulWidget {
  const RequestPage({super.key});

  @override
  State<RequestPage> createState() => _RequestPageState();
}

class _RequestPageState extends State<RequestPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _bloodFormKey = GlobalKey<FormState>();
  final _fundFormKey = GlobalKey<FormState>();

  final patientNameController = TextEditingController();
  final ageController = TextEditingController();
  final nameController = TextEditingController();
  final contactController = TextEditingController();
  final hospitalController = TextEditingController();
  final locationController = TextEditingController();
  final unitsController = TextEditingController();
  final amountController = TextEditingController();
  final reasonController = TextEditingController();
  final detailsController = TextEditingController();

  String? selectedBloodGroup;
  String? selectedGender;

  final bloodGroups = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"];
  final genders = ["Male", "Female", "Other"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    patientNameController.dispose();
    ageController.dispose();
    nameController.dispose();
    contactController.dispose();
    hospitalController.dispose();
    locationController.dispose();
    unitsController.dispose();
    amountController.dispose();
    reasonController.dispose();
    detailsController.dispose();
    super.dispose();
  }

  void _showLoadingDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      useRootNavigator: true,
      context: context,
      builder: (dialogContext) => Dialog(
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
  }

  void _hideLoadingDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<void> _submitBloodRequest() async {
    if (!_bloodFormKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final requestId = const Uuid().v4(); // unique ID

    final data = {
      "requestId": requestId,
      "userId": user.uid,
      "patientName": patientNameController.text.trim(),
      "age": ageController.text.trim(),
      "gender": selectedGender,
      "bloodGroup": selectedBloodGroup,
      "units": unitsController.text.trim(),
      "hospital": hospitalController.text.trim(),
      "location": locationController.text.trim(),
      "contact": contactController.text.trim(),
      "additionalDetails": detailsController.text.trim(),
      "timestamp": FieldValue.serverTimestamp(),
      "type": "blood_request",
    };

    _showLoadingDialog(context);
    try {
      await FirebaseFirestore.instance
          .collection("requests")
          .doc(requestId)
          .set(data);

      _hideLoadingDialog(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Blood request submitted successfully")),
      );
      _bloodFormKey.currentState!.reset();
      setState(() {
        selectedBloodGroup = null;
        selectedGender = null;
      });
    } catch (e) {
      _hideLoadingDialog(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _submitFinancialRequest() async {
    if (!_fundFormKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final requestId = const Uuid().v4();

    final data = {
      "requestId": requestId,
      "userId": user.uid,
      "fullName": nameController.text.trim(),
      "amount": amountController.text.trim(),
      "reason": reasonController.text.trim(),
      "contact": contactController.text.trim(),
      "timestamp": FieldValue.serverTimestamp(),
      "type": "financial_request",
    };

    _showLoadingDialog(context);
    try {
      await FirebaseFirestore.instance
          .collection("requests")
          .doc(requestId)
          .set(data);

      _hideLoadingDialog(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ Financial request submitted successfully"),
        ),
      );
      _fundFormKey.currentState!.reset();
    } catch (e) {
      _hideLoadingDialog(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _inputDecoration(label),
      validator: (val) {
        if (val == null || val.isEmpty) {
          return "Required";
        }
        return null;
      },
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 2,
        ),
      ),
    );
  }

  Widget _buildSubmitButton(VoidCallback onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.send),
        label: const Text("Submit Request", style: TextStyle(fontSize: 16)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Widget _formHeader(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildBloodRequestForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _bloodFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _formHeader("Patient Information"),
                const SizedBox(height: 16),
                _buildTextField(patientNameController, "Patient Name"),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child: _buildTextField(
                        ageController,
                        "Age",
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: _inputDecoration("Gender"),
                        items: genders
                            .map(
                              (g) => DropdownMenuItem(value: g, child: Text(g)),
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
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedBloodGroup,
                  decoration: _inputDecoration("Blood Group"),
                  items: bloodGroups
                      .map((bg) => DropdownMenuItem(value: bg, child: Text(bg)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedBloodGroup = val),
                  validator: (value) =>
                      value == null ? "Please select blood group" : null,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  unitsController,
                  "Units Required",
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildTextField(hospitalController, "Hospital Name"),
                const SizedBox(height: 16),
                _buildTextField(locationController, "Location (City / Area)"),
                const SizedBox(height: 16),
                _buildTextField(
                  contactController,
                  "Contact Number",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: detailsController,
                  maxLines: 3,
                  decoration: _inputDecoration("Additional Details (Optional)"),
                ),
                const SizedBox(height: 24),
                _buildSubmitButton(_submitBloodRequest),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialRequestForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _fundFormKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _formHeader("Financial Assistance"),
                const SizedBox(height: 16),
                _buildTextField(nameController, "Full Name"),
                const SizedBox(height: 16),
                _buildTextField(
                  amountController,
                  "Amount Needed (PKR)",
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  reasonController,
                  "Reason for Request",
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  contactController,
                  "Contact Number",
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 24),
                _buildSubmitButton(_submitFinancialRequest),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(205, 255, 0, 0),
        title: const Text(
          "Request Help",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black,
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.normal,
          ),
          tabs: const [
            Tab(icon: Icon(Icons.bloodtype), text: "Blood Request"),
            Tab(icon: Icon(Icons.volunteer_activism), text: "Financial Help"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildBloodRequestForm(), _buildFinancialRequestForm()],
      ),
    );
  }
}
