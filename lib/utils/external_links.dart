import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/spa.dart';

class ExternalLinks {
  ExternalLinks._();

  static Future<void> openDirections(BuildContext context, Spa spa) async {
    final encodedQuery = Uri.encodeComponent('${spa.name}, ${spa.address}');
    final mapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${spa.latitude},${spa.longitude}&query_place_id=$encodedQuery',
    );
    await _launchOrNotify(
      context,
      mapsUri,
      failureMessage: 'Could not open Maps on this device.',
    );
  }

  static Future<void> callSpa(BuildContext context, Spa spa) async {
    final cleanedPhone = spa.phone.replaceAll(RegExp(r'[^0-9+]'), '');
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
    final serviceNote = selectedServices.isEmpty
        ? 'a spa session'
        : selectedServices.map((s) => s.name).join(', ');
    final message =
        'Hi ${spa.name}, I found you on JB Spa Guide and would like to inquire about availability for $serviceNote.';
    final waUri = Uri.parse(
      'https://wa.me/${spa.whatsapp}?text=${Uri.encodeComponent(message)}',
    );
    await _launchOrNotify(
      context,
      waUri,
      failureMessage: 'Could not open WhatsApp link on this device.',
    );
  }

  static Future<void> openUrl(BuildContext context, String url) async {
    await _launchOrNotify(
      context,
      Uri.parse(url),
      failureMessage: 'Unable to open link.',
    );
  }

  static Future<void> _launchOrNotify(
    BuildContext context,
    Uri uri, {
    required String failureMessage,
  }) async {
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureMessage)));
      }
    }
  }
}
