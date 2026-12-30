import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/exchange_rate.dart';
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

  static Uri buildCalendarUrl(
    Spa spa, {
    List<SpaServiceItem> selectedServices = const [],
    int pax = 1,
    String? preferredTiming,
  }) {
    final serviceNote = selectedServices.isEmpty
        ? 'Spa Session'
        : selectedServices.map((s) => s.name).join(', ');
    final timingNote = preferredTiming != null && preferredTiming != 'Flexible'
        ? ' • Preferred: $preferredTiming'
        : '';
    return Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': '${spa.name} ($pax pax)',
      'details':
          'Booked via JB SPALAH: $serviceNote$timingNote\nPhone: ${spa.phone}',
      'location': spa.address,
    });
  }

  static Future<void> openCalendarReminder(
    BuildContext context,
    Spa spa, {
    List<SpaServiceItem> selectedServices = const [],
    int pax = 1,
    String? preferredTiming,
  }) async {
    final uri = buildCalendarUrl(
      spa,
      selectedServices: selectedServices,
      pax: pax,
      preferredTiming: preferredTiming,
    );
    await _launchOrNotify(
      context,
      uri,
      failureMessage: 'Could not open calendar link on this device.',
    );
  }

  static String buildInquiryMessage(
    Spa spa, {
    List<SpaServiceItem> selectedServices = const [],
    int pax = 1,
    String? preferredTiming,
    int? estimatedTotalRm,
    ExchangeRateSnapshot? exchangeRate,
    String? therapistPreference,
    String? roomPreference,
  }) {
    final clampedPax = pax.clamp(1, 4);
    final guestLabel = clampedPax == 1 ? '1 guest' : '$clampedPax guests';
    final timingNote =
        preferredTiming != null &&
            preferredTiming.trim().isNotEmpty &&
            preferredTiming != 'Flexible'
        ? ' (${preferredTiming.trim()})'
        : '';
    final serviceNote = selectedServices.isEmpty
        ? 'a spa session'
        : selectedServices.map((s) => s.name).join(', ');
    final computedTotalRm =
        estimatedTotalRm ??
        selectedServices.fold<int>(0, (sum, s) => sum + s.priceRm) * clampedPax;

    final prefParts = <String>[];
    if (therapistPreference != null &&
        therapistPreference.trim().isNotEmpty &&
        therapistPreference != 'Any') {
      prefParts.add('${therapistPreference.trim()} therapist');
    }
    if (roomPreference != null &&
        roomPreference.trim().isNotEmpty &&
        roomPreference != 'Standard') {
      prefParts.add('${roomPreference.trim()} room');
    }
    final prefSuffix = prefParts.isEmpty
        ? ''
        : ' Preferences: ${prefParts.join(', ')}.';

    final estimateSuffix = computedTotalRm > 0
        ? exchangeRate != null
              ? ' Est. RM $computedTotalRm (≈ S\$ ${exchangeRate.formatSgdFromMyr(computedTotalRm)}).'
              : ' Est. RM $computedTotalRm.'
        : '';

    return 'Hi ${spa.name}, I found you on JB SPALAH and would like to check availability for $guestLabel$timingNote for: $serviceNote.$prefSuffix$estimateSuffix';
  }

  static Future<void> openWhatsApp(
    BuildContext context,
    Spa spa, {
    List<SpaServiceItem> selectedServices = const [],
    int pax = 1,
    String? preferredTiming,
    int? estimatedTotalRm,
    ExchangeRateSnapshot? exchangeRate,
    String? therapistPreference,
    String? roomPreference,
  }) async {
    final cleanedWhatsapp = spa.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanedWhatsapp.isEmpty) {
      _showFailure(context, 'No valid WhatsApp number available.');
      return;
    }
    final message = buildInquiryMessage(
      spa,
      selectedServices: selectedServices,
      pax: pax,
      preferredTiming: preferredTiming,
      estimatedTotalRm: estimatedTotalRm,
      exchangeRate: exchangeRate,
      therapistPreference: therapistPreference,
      roomPreference: roomPreference,
    );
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
    int pax = 1,
    String? preferredTiming,
    int? estimatedTotalRm,
    ExchangeRateSnapshot? exchangeRate,
    String? therapistPreference,
    String? roomPreference,
  }) async {
    if (spa.hasWhatsApp) {
      await openWhatsApp(
        context,
        spa,
        selectedServices: selectedServices,
        pax: pax,
        preferredTiming: preferredTiming,
        estimatedTotalRm: estimatedTotalRm,
        exchangeRate: exchangeRate,
        therapistPreference: therapistPreference,
        roomPreference: roomPreference,
      );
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
