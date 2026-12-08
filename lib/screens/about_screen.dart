import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants.dart';

/// About screen: photo, personal details, bio and app info.
/// All the text comes from constants.dart.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Could not open the link.')));
      }
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Could not open the link.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          // ---------- Photo ----------
          Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.primary, width: 3),
              ),
              child: CircleAvatar(
                radius: 70,
                backgroundColor: scheme.primaryContainer,
                child: ClipOval(
                  child: Image.asset(
                    profileAsset,
                    width: 140,
                    height: 140,
                    fit: BoxFit.cover,
                    // If the photo file is missing, show an icon instead.
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.person,
                      size: 70,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            studentName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Student ID: $studentId',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),

          // ---------- Personal details ----------
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.school_outlined),
                  title: Text(universityName),
                  subtitle: Text('University'),
                ),
                const ListTile(
                  leading: Icon(Icons.menu_book_outlined),
                  title: Text(studentMajor),
                  subtitle: Text('Major'),
                ),
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: const Text(studentEmail),
                  subtitle: const Text('Email (tap to write)'),
                  onTap: () => _open(context, 'mailto:$studentEmail'),
                ),
                ListTile(
                  leading: const Icon(Icons.code),
                  title: const Text(githubUrl),
                  subtitle: const Text('GitHub (tap to open)'),
                  onTap: () => _open(context, githubUrl),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ---------- Bio ----------
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('About me', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(studentBio),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ---------- About the app ----------
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.restaurant_menu),
                  title: Text(appName),
                  subtitle: Text(appTagline),
                ),
                const ListTile(
                  leading: Icon(Icons.assignment_outlined),
                  title: Text('Mobile App Design - Final Project'),
                  subtitle: Text('Semester 2026-2'),
                ),
                const ListTile(
                  leading: Icon(Icons.cloud_outlined),
                  title: Text('Recipe data'),
                  subtitle: Text('TheMealDB (themealdb.com)'),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Open-source licenses'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: appName,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}