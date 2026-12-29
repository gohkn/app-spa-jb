import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/spa.dart';

class ExternalLinks {
  ExternalLinks._();

  static Future<void> openDirections(BuildContext context, Spa spa) async {
    final directUri = spa.googleMapsUri != null
        ? Uri.tryParse(spa.googleMapsUri!)
        : null;
    final mapsUri =
        (directUri != null &&
            directUri.scheme == 'https' &&
            directUri.host.isNotEmpty)
        ? directUri
        : Uri.https('www.google.com', '/maps/search/', {
            'api': '1',
            'query': '${spa.latitude},${spa.longitude}',
          });
    await _launchOrNotify(
      context,
      mapsUri,
      failureMessage: 'Could not open Maps on this device.',
    );
  }

  static Future<void> callSpa(BuildContext context, Spa spa) async {
    final cleanedPhone = spa.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanedPhone.isEmpty) {
      _showFailure(context, 'No valid phone number available.');
      return;
    }
    final telUri = Uri(scheme: 'tel', path: cleanedPhone);
    await _launchOrNotify(
      context,
      telUri,
      failureMessage: 'No phone dialer available for ${spa.phone}.',
    );
  }

  static Future<void> openWhatsApp(
    BuildContext context,
    Spa spa, {
    List<SpaServiceItem> selectedServices = const [],
  }) async {
    final cleanedWhatsapp = spa.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanedWhatsapp.isEmpty) {
      _showFailure(context, 'No valid WhatsApp number available.');
      return;
    }
    final serviceNote = selectedServices.isEmpty
        ? 'a spa session'
        : selectedServices.map((s) => s.name).join(', ');
    final message =
        'Hi ${spa.name}, I found you on JB SPALAH and would like to inquire about availability for $serviceNote.';
    final waUri = Uri.https('wa.me', '/$cleanedWhatsapp', {'text': message});
    await _launchOrNotify(
      context,
      waUri,
      failureMessage: 'Could not open WhatsApp link on this device.',
    );
  }

  static Future<void> openWebsite(BuildContext context, Spa spa) async {
    final url = Spa.sanitizeHttpsUrl(spa.websiteUrl);
    if (url == null) {
      _showFailure(context, 'No official website available.');
      return;
    }
    await openUrl(context, url);
  }

  static Future<void> inquireOrContact(
    BuildContext context,
    Spa spa, {
    List<SpaServiceItem> selectedServices = const [],
  }) async {
    if (spa.hasWhatsApp) {
      await openWhatsApp(context, spa, selectedServices: selectedServices);
      return;
    }
    if (spa.hasWebsite) {
      await openWebsite(context, spa);
      return;
    }
    if (spa.hasPhone) {
      await callSpa(context, spa);
      return;
    }
    await openDirections(context, spa);
  }

  static Future<void> openUrl(BuildContext context, String url) async {
    final parsed = Uri.tryParse(url);
    if (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty) {
      _showFailure(context, 'Blocked unsafe or invalid link.');
      return;
    }
    await _launchOrNotify(
      context,
      parsed,
      failureMessage: 'Unable to open link.',
    );
  }

  static Future<void> _launchOrNotify(
    BuildContext context,
    Uri uri, {
    required String failureMessage,
  }) async {
    if (uri.scheme != 'https' && uri.scheme != 'tel') {
      _showFailure(context, 'Unsupported link scheme.');
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showFailure(context, failureMessage);
      }
    } catch (_) {
      if (context.mounted) {
        _showFailure(context, failureMessage);
      }
    }
  }

  static void _showFailure(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
