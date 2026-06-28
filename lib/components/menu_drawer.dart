import 'package:flutter/material.dart';
import 'package:kashly/pages/login.dart';
import 'package:kashly/components/about_page.dart';
import 'package:kashly/components/settings_page.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // Calculate 75% of screen width for the entire drawer
    final double drawerWidth = MediaQuery.of(context).size.width * 0.75;

    return SizedBox(
      width: drawerWidth,
      // Wrap Drawer itself in a SizedBox of fixed width
      child: Drawer(
        child: Column(
          children: [
            // ─────────── Header (now constrained to drawerWidth) ───────────
            Container(
              width: drawerWidth, // 75% of screen
              color: const Color.fromARGB(255, 222, 187, 158),
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white,
                    radius: 45,
                    child: SizedBox(
                      height: 90,
                      child: Image.asset(
                        'lib/pics/kashly_logo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Welcome!",
                    style: TextStyle(
                      color: Colors.brown,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // ─────────── Buttons (all inside the same 75% width) ───────────
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  children: [
                    _buildDrawerButton(
                      context: context,
                      icon: Icons.info_outline,
                      label: 'About',
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AboutPage()),
                        );
                      },
                    ),

                    _buildDrawerButton(
                      context: context,
                      icon: Icons.settings,
                      label: 'Settings',
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsPage(),
                          ),
                        );
                      },
                    ),

                    // Push Logout down to bottom
                    const Spacer(),

                    _buildDrawerButton(
                      context: context,
                      icon: Icons.logout,
                      label: 'Logout',
                      onTap: () {
                        Navigator.of(context).pop(); // close drawer
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        splashColor: Colors.brown[100],
        child: Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 130, 79, 46),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 4,
                offset: const Offset(1, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 16),
              Text(
                label,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
