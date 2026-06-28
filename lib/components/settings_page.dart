// lib/pages/settings_page.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:kashly/constants/colors.dart';
import 'package:kashly/main.dart';
import 'package:kashly/firestore_service.dart';

/// Top‐level enum for theme selection
enum AppTheme { light, dark, system }

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  AppTheme _selectedTheme = AppTheme.system;

  /// Show a dialog that lets the user pick Light/Dark/System. When "Apply" is tapped,
  /// it calls into KashlyApp.of(context) to change the theme, and also saves it to Firestore.
  void _showThemeDialog(BuildContext context) {
    showDialog<AppTheme>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Select Theme"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: AppTheme.values.map((theme) {
                  String label;
                  switch (theme) {
                    case AppTheme.light:
                      label = "Light";
                      break;
                    case AppTheme.dark:
                      label = "Dark";
                      break;
                    default:
                      label = "System Default";
                  }
                  return RadioListTile<AppTheme>(
                    title: Text(label),
                    value: theme,
                    groupValue: _selectedTheme,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _selectedTheme = value;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(dialogContext).pop(_selectedTheme),
                  child: const Text("Apply"),
                ),
              ],
            );
          },
        );
      },
    ).then((chosenTheme) async {
      if (chosenTheme != null) {
        // 1) Update the app’s theme mode immediately
        switch (chosenTheme) {
          case AppTheme.light:
            KashlyApp.of(context)!.setThemeMode(ThemeMode.light);
            break;
          case AppTheme.dark:
            KashlyApp.of(context)!.setThemeMode(ThemeMode.dark);
            break;
          case AppTheme.system:
            KashlyApp.of(context)!.setThemeMode(ThemeMode.system);
            break;
        }

        // 2) Persist the theme choice in Firestore under /users/{uid}/settings/theme
        try {
          await FirestoreService().setUserTheme(chosenTheme);
        } catch (e) {
          // If saving fails, we still want the theme in memory—but show an error:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Failed to save theme: $e")),
          );
        }

        // 3) Show a confirmation SnackBar
        String chosenLabel;
        switch (chosenTheme) {
          case AppTheme.light:
            chosenLabel = "Light";
            break;
          case AppTheme.dark:
            chosenLabel = "Dark";
            break;
          default:
            chosenLabel = "System Default";
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Theme set to $chosenLabel")),
        );
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Load the currently saved theme (if any) from Firestore, so the dialog starts with the right selection:
    FirestoreService().getUserTheme().then((maybeTheme) {
      if (maybeTheme != null) {
        setState(() {
          _selectedTheme = maybeTheme;
        });
      }
    }).catchError((_) {
      // If there's an error, just leave it at "system"
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
        backgroundColor: kPrimaryColor,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 20),

          // ───────────── Profile Settings ───────────────────
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("Profile"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileSettingsPage()),
              );
            },
          ),
          const Divider(),

          // ───────────── Change Password ─────────────────────
          ListTile(
            leading: const Icon(Icons.lock),
            title: const Text("Change Password"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ChangePasswordPage()),
              );
            },
          ),
          const Divider(),

          // ───────────── Notification Settings ──────────────
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text("Notifications"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const NotificationSettingsPage(),
                ),
              );
            },
          ),
          const Divider(),

          // ───────────── Theme Selection ────────────────────
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text("Theme"),
            subtitle: const Text("Light / Dark / System"),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showThemeDialog(context),
          ),
          const Divider(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

/// ────────────────────────────────────────────────────────────────────────────
/// 2. PROFILE SETTINGS PAGE
/// ────────────────────────────────────────────────────────────────────────────

class ProfileSettingsPage extends StatefulWidget {
  const ProfileSettingsPage({super.key});

  @override
  State<ProfileSettingsPage> createState() => _ProfileSettingsPageState();
}

class _ProfileSettingsPageState extends State<ProfileSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  /// Load the current user’s displayName (from Firestore) and email (from FirebaseAuth).
  Future<void> _loadUserProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser!;
      // 1) Load Firestore doc under `/users/{uid}`
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        _nameController.text = data['displayName'] as String? ?? '';
        _emailController.text = data['email'] as String? ?? user.email!;
      } else {
        // If the user doc doesn’t exist yet, fallback to FirebaseAuth info:
        _nameController.text = user.displayName ?? '';
        _emailController.text = user.email!;
      }
    } catch (e) {
      // If any error, still fill with Auth info:
      final user = FirebaseAuth.instance.currentUser!;
      _nameController.text = user.displayName ?? '';
      _emailController.text = user.email!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load profile: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final newName = _nameController.text.trim();
      final newEmail = _emailController.text.trim();

      // 1) If email changed, update it in FirebaseAuth
      if (newEmail != user.email) {
        await user.updateEmail(newEmail);
      }

      // 2) Update displayName in FirebaseAuth
      if (newName != user.displayName) {
        await user.updateDisplayName(newName);
      }

      // 3) Write both fields into Firestore under /users/{uid}
      await FirestoreService().updateUserProfile(
        displayName: newName,
        email: newEmail,
      );

      // 4) Show success and pop
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully!")),
      );
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      String message = 'Failed to update profile. Please try again.';
      if (e.code == 'requires-recent-login') {
        message = 'Please log in again to change your email.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile Settings"),
        backgroundColor: kPrimaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Name field
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Full Name",
                        prefixIcon: Icon(Icons.person),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Name cannot be empty";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Email field
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: "Email Address",
                        prefixIcon: Icon(Icons.email),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Email cannot be empty";
                        }
                        final emailRegex = RegExp(r"^[^@]+@[^@]+\.[^@]+");
                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Enter a valid email";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Save button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Save Changes",
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// ────────────────────────────────────────────────────────────────────────────
/// 3. CHANGE PASSWORD PAGE
/// ────────────────────────────────────────────────────────────────────────────

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// 1) Reauthenticate user with current password
  /// 2) If successful, update to new password
  Future<void> _saveNewPassword() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final user = FirebaseAuth.instance.currentUser!;
    final email = user.email!; // We’ll reauthenticate with email + current password
    final currentPwd = _currentController.text;
    final newPwd = _newController.text;

    setState(() {
      _isLoading = true;
    });

    try {
      // Reauthenticate
      final cred = EmailAuthProvider.credential(email: email, password: currentPwd);
      await user.reauthenticateWithCredential(cred);

      // Update password
      await user.updatePassword(newPwd);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Password changed successfully!")),
      );
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      String message = 'Failed to change password. Please try again.';
      if (e.code == 'wrong-password') {
        message = 'Current password is incorrect.';
      } else if (e.code == 'weak-password') {
        message = 'New password is too weak.';
      } else if (e.code == 'requires-recent-login') {
        message = 'Please re-login and try again.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Change Password"),
        backgroundColor: kPrimaryColor,
      ),
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              top: 16,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight -
                    MediaQuery.of(context).viewInsets.bottom -
                    32,
              ),
              child: IntrinsicHeight(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ─── Current Password Field ───────────────────────
                      TextFormField(
                        controller: _currentController,
                        obscureText: _obscureCurrent,
                        decoration: InputDecoration(
                          labelText: "Current Password",
                          prefixIcon: const Icon(Icons.lock),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureCurrent ? Icons.visibility : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureCurrent = !_obscureCurrent;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Enter your current password";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // ─── New Password Field ───────────────────────────
                      TextFormField(
                        controller: _newController,
                        obscureText: _obscureNew,
                        decoration: InputDecoration(
                          labelText: "New Password",
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                _obscureNew = !_obscureNew;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Enter a new password";
                          }
                          if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // ─── Confirm New Password Field ───────────────────
                      TextFormField(
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        decoration: InputDecoration(
                          labelText: "Confirm New Password",
                          prefixIcon: const Icon(Icons.lock_outline),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(_obscureConfirm ? Icons.visibility : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                _obscureConfirm = !_obscureConfirm;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Confirm your new password";
                          }
                          if (value != _newController.text) {
                            return "Passwords do not match";
                          }
                          return null;
                        },
                      ),

                      // Expanded spacer to push the button to the bottom:
                      const Spacer(),

                      // ─── Save New Password Button ──────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveNewPassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  "Save New Password",
                                  style: TextStyle(fontSize: 16),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// ────────────────────────────────────────────────────────────────────────────
/// 4. NOTIFICATION SETTINGS PAGE
/// ────────────────────────────────────────────────────────────────────────────

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  bool _spendingAlerts = true;
  bool _billReminders = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPrefs();
  }

  /// Load notification preferences from Firestore under /users/{uid}/settings/notifications
  Future<void> _loadNotificationPrefs() async {
    try {
      final prefs = await FirestoreService().getUserNotificationSettings();
      if (prefs != null) {
        _spendingAlerts = prefs['spendingAlerts'] as bool? ?? true;
        _billReminders = prefs['billReminders'] as bool? ?? true;
      }
    } catch (e) {
      // If there's an error, just keep the defaults (true/true), but show a SnackBar.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to load notification settings: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleSpendingAlerts(bool? value) async {
    if (value == null) return;
    setState(() {
      _spendingAlerts = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? "Spending alerts enabled" : "Spending alerts disabled"),
      ),
    );
    // Persist preference to Firestore
    try {
      await FirestoreService().setNotificationSetting(
        field: 'spendingAlerts',
        value: value,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save: $e")),
      );
    }
  }

  Future<void> _toggleBillReminders(bool? value) async {
    if (value == null) return;
    setState(() {
      _billReminders = value;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? "Bill reminders enabled" : "Bill reminders disabled"),
      ),
    );
    // Persist preference to Firestore
    try {
      await FirestoreService().setNotificationSetting(
        field: 'billReminders',
        value: value,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to save: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notification Settings"),
        backgroundColor: kPrimaryColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  title: const Text("Spending Alerts"),
                  subtitle: const Text("Receive notifications when you exceed budgets"),
                  value: _spendingAlerts,
                  activeColor: kPrimaryColor,
                  onChanged: _toggleSpendingAlerts,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text("Bill Reminders"),
                  subtitle: const Text("Get reminded before bill due dates"),
                  value: _billReminders,
                  activeColor: kPrimaryColor,
                  onChanged: _toggleBillReminders,
                ),
                const Divider(),
                const SizedBox(height: 20),
              ],
            ),
    );
  }
}
