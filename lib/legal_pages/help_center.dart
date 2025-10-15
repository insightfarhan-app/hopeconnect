import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterPage extends StatefulWidget {
  const HelpCenterPage({super.key});

  @override
  State<HelpCenterPage> createState() => _HelpCenterPageState();
}

class _HelpCenterPageState extends State<HelpCenterPage> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> faqs = [
    {
      "q": "How can I request for blood donation?",
      "a":
          "Go to the Requests section, tap on 'Create Request', fill in your details (blood group, location, urgency), and submit. Nearby donors will be notified instantly.",
    },
    {
      "q": "How do I donate funds safely?",
      "a":
          "Currently, we do not have online payment options. If you want to donate funds, please contact the requester directly and hand over your support in person.",
    },
    {
      "q": "Can I track my donation history?",
      "a": "No, but it will be in the next update.",
    },
    {
      "q": "What should I do if I forget my password?",
      "a":
          "On the login screen, tap 'Forgot Password'. Enter your registered email, and we’ll send you a reset link.",
    },
    {
      "q": "How can I contact support?",
      "a": "You can reach us directly via Email: farhanappdev@gmail.com.",
    },
    {
      "q": "How should I know if someone wants to help?",
      "a":
          "In your HomePage AppBar, there is a notification bell icon. Tap on it to see all donors who are willing to donate blood to you.",
    },
    {
      "q": "Is there a notification system, or should I notify manually?",
      "a":
          "Currently, there is no real-time notification system. We are working on it, and it may be available in the next update.",
    },
    {
      "q": "How can I remove my requests?",
      "a":
          "Go to the Profile page → My Requests. There, you can update or delete your requests anytime.",
    },
  ];

  /// 🔹 Function to launch email app
  Future<void> _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'farhanappdev@gmail.com',
      query: Uri.encodeFull(
        'subject=Support Needed&body=Hello, I need help with...',
      ),
    );

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open email app")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Help Center"),
        centerTitle: true,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.red.shade700, Colors.redAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        elevation: 5,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // 🔹 Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search FAQs...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            // 🔹 FAQs List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: faqs.length,
                itemBuilder: (context, index) {
                  final faq = faqs[index];
                  final query = _searchController.text.toLowerCase();

                  if (query.isNotEmpty &&
                      !faq["q"]!.toLowerCase().contains(query)) {
                    return const SizedBox.shrink();
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ExpansionTile(
                      leading: const Icon(
                        Icons.help_outline,
                        color: Colors.red,
                      ),
                      title: Text(
                        faq["q"]!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            faq["a"]!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // 🔹 Contact Support in same row (Sticky Footer)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Need more help?",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _launchEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.email),
                    label: const Text("Contact Support"),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
