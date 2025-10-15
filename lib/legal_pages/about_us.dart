import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsPage extends StatelessWidget {
  const AboutUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("About Us"),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // 🔹 App Logo + Name
              Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.red.shade100,
                    child: const Icon(
                      LucideIcons.heartHandshake,
                      size: 50,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "HopeConnect",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Connecting lives through blood and hope",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 🔹 Mission
              _infoCard(
                theme,
                icon: LucideIcons.target,
                title: "Our Mission",
                content:
                    "Our mission is to create a reliable platform that connects blood donors with those in urgent need. We aim to build a community of hope, saving lives one donation at a time.",
              ),

              // 🔹 Vision
              _infoCard(
                theme,
                icon: LucideIcons.eye,
                title: "Our Vision",
                content:
                    "To become the most trusted and accessible blood donation network, empowering individuals worldwide to make life-saving contributions effortlessly.",
              ),

              // 🔹 Why Choose Us
              _infoCard(
                theme,
                icon: LucideIcons.star,
                title: "Why Choose HopeConnect?",
                content:
                    "- Fast and secure donor matching\n"
                    "- Easy request creation\n"
                    "- Supportive community\n"
                    "- Dedicated to saving lives",
              ),

              const SizedBox(height: 24),

              // 🔹 Meet the Developer
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ListTile(
                        leading: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.red.shade100,
                          backgroundImage: const AssetImage(
                            "assets/images/profile.png",
                          ),
                        ),
                        title: Text(
                          "Farhan Ijaz Khan",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text("Flutter Developer"),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Passionate about building meaningful apps that create impact and solve real-world problems.",
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _socialButton(
                            icon: LucideIcons.mail,
                            color: Colors.red,
                            onTap: () => launchUrl(
                              Uri.parse("mailto:farhanappdev@gmail.com"),
                            ),
                          ),
                          const SizedBox(width: 16),
                          _socialButton(
                            icon: LucideIcons.linkedin,
                            color: Colors.blue.shade700,
                            onTap: () => launchUrl(
                              Uri.parse(
                                "https://pk.linkedin.com/in/farhan-khan-51baa1293",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  "© 2025 HopeConnect. All rights reserved.",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade600,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔹 Reusable Info Card
  Widget _infoCard(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: Colors.red.shade50,
              child: Icon(icon, color: Colors.red.shade700, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade800,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Social Button
  Widget _socialButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: CircleAvatar(
        radius: 24,
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color, size: 28),
      ),
    );
  }
}
