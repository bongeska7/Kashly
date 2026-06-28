import 'package:flutter/material.dart';
import 'package:kashly/constants/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    // You can update these strings as needed
    const appName = "Kashly";
    const version = "1.0.0";
    const tagline = "Your Personal Finance Companion";
    const description =
        "Kashly helps you track your spending, plan your budget, and meet your savings goals—"
        "all in one beautiful, easy‐to‐use app. Whether you’re paying bills, shopping for groceries, "
        "or planning for the future, Kashly gives you insight and control over your money.";

    const features = [
      {
        "icon": Icons.account_balance_wallet_outlined,
        "title": "Account Overview",
        "subtitle": "See all your bank and wallet balances at a glance.",
      },
      {
        "icon": Icons.bar_chart,
        "title": "Spending Insights",
        "subtitle": "Get detailed graphs showing where your money goes.",
      },
      {
        "icon": Icons.savings_outlined,
        "title": "Savings Planner",
        "subtitle": "Set goals, track milestones, and hit your targets faster.",
      },
      {
        "icon": Icons.notifications_active_outlined,
        "title": "Alerts & Reminders",
        "subtitle": "Never miss a bill or overspend again.",
      },
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("About Kashly"),
        backgroundColor: kPrimaryColor,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ───────────── Hero Header ───────────────────────────
          Container(
            width: double.infinity,
            color: kPrimaryColor,
            padding: const EdgeInsets.only(top: 32, bottom: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Circular logo
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.white,
                  child: ClipOval(
                    child: Image.asset(
                      'lib/pics/kashly_logo.png',
                      fit: BoxFit.contain,
                      width: 100,
                      height: 100,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  appName,
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tagline,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ───────────── About Section ──────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "About This App",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      description,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Icon(Icons.info_outline, color: Colors.grey),
                        const SizedBox(width: 8),
                        const Text(
                          "Version",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          version,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ───────────── Features Section ───────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Text(
              "Key Features",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children:
                  features.map((feature) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 2,
                        child: ListTile(
                          leading: Container(
                            decoration: BoxDecoration(
                              color: kPrimaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.all(10),
                            child: Icon(
                              feature["icon"] as IconData,
                              color: kPrimaryColor,
                              size: 26,
                            ),
                          ),
                          title: Text(
                            feature["title"] as String,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            feature["subtitle"] as String,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),

          const SizedBox(height: 24),

          // ───────────── Developer Info ─────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Developer",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: kPrimaryColor,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Omar Aziz",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "omar.aziz98765@gmail.com",
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(Icons.link, color: kPrimaryColor),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            // TODO: Open your website or GitHub
                          },
                          child: const Text(
                            "www.kashlyapp.com",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.blue,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ───────────── Follow Us Section ──────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: const Text(
              "Follow Us",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SocialIconButton(
                  icon: Icons.facebook,
                  url: "https://www.facebook.com/kashlyapp",
                ),
                _SocialIconButton(
                  icon:  FontAwesomeIcons.twitter,
                  url: "https://www.twitter.com/kashlyapp",
                ),
                _SocialIconButton(
                  icon: FontAwesomeIcons.linkedin,
                  url: "https://www.linkedin.com/company/kashly",
                ),
                _SocialIconButton(
                  icon: FontAwesomeIcons.instagram,
                  url: "https://www.instagram.com/kashlyapp",
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // ───────────── Footer © Copyright ────────────────────
          Center(
            child: Text(
              "© ${DateTime.now().year} Kashly. All rights reserved.",
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  final IconData icon;
  final String url;

  const _SocialIconButton({required this.icon, required this.url});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        // TODO: Launch URL with url_launcher or similar
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: kPrimaryColor.withOpacity(0.1),
        ),
        padding: const EdgeInsets.all(12),
        child: Icon(icon, size: 24, color: kPrimaryColor),
      ),
    );
  }
}
