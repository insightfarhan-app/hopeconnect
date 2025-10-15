import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TermsAndConditionsPage extends StatefulWidget {
  const TermsAndConditionsPage({super.key});

  @override
  State<TermsAndConditionsPage> createState() => _TermsAndConditionsPageState();
}

class _TermsAndConditionsPageState extends State<TermsAndConditionsPage> {
  bool _isAccepted = false;

  @override
  void initState() {
    super.initState();
    _loadAcceptedStatus();
  }

  Future<void> _loadAcceptedStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final accepted = prefs.getBool('termsAccepted') ?? false;
    setState(() {
      _isAccepted = accepted;
    });
  }

  Future<void> _acceptTerms() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('termsAccepted', true);

    setState(() {
      _isAccepted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Terms & Conditions",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.redAccent,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context, _isAccepted),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionCard(
                    "Introduction",
                    "Welcome to HopeConnect. By using this app, you agree to our terms. "
                        "This app is designed to help connect blood donors with recipients in need. "
                        "Please read carefully before proceeding.",
                  ),
                  _sectionCard(
                    "User Accounts",
                    "• You must sign in using your Google account.\n"
                        "• We store only your Gmail, name, and essential data in Firestore.\n"
                        "• You are responsible for keeping your login information secure.",
                  ),
                  _sectionCard(
                    "Blood Donation & Requests",
                    "• Donors are volunteering to donate blood — HopeConnect is not responsible for "
                        "medical procedures or outcomes.\n"
                        "• Recipients must verify donor compatibility with a certified medical professional.\n"
                        "• All donation arrangements are made at your own risk and responsibility.",
                  ),
                  _sectionCard(
                    "Data Privacy",
                    "• We only collect necessary information such as Gmail and request history.\n"
                        "• Your data will never be sold to third parties.\n"
                        "• By using HopeConnect, you consent to us storing your data in Firestore for app functionality.",
                  ),
                  _sectionCard(
                    "Limitations of Liability",
                    "HopeConnect acts only as a platform to connect donors and recipients.\n"
                        "We are not responsible for:\n"
                        "• Medical conditions or complications arising from donation.\n"
                        "• Misuse of information shared between users.\n"
                        "• Any fraudulent activities by app users.",
                  ),
                  _sectionCard(
                    "Acceptance",
                    "By tapping 'Accept', you confirm that you have read, understood, "
                        "and agreed to these Terms & Conditions.",
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),

          // Sticky Accept Button at Bottom
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isAccepted
                        ? Colors.green
                        : Colors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isAccepted ? null : _acceptTerms,
                  child: Text(
                    _isAccepted ? "Accepted ✅" : "Accept",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Card widget for sections
  Widget _sectionCard(String title, String content) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 8),
            Text(content, style: const TextStyle(fontSize: 15, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
