import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:book_n_go/core/constants/agency_info.dart';

abstract final class ExternalLinks {
  static Future<void> open(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        _showFailure(context);
      }
    } catch (_) {
      if (context.mounted) _showFailure(context);
    }
  }

  static Future<void> whatsApp(
    BuildContext context, {
    required String phone,
    String? message,
  }) {
    final text = message == null ? '' : '?text=${Uri.encodeComponent(message)}';
    return open(context, Uri.parse('https://wa.me/$phone$text'));
  }

  static Future<void> advisor(
    BuildContext context, {
    String? message,
  }) {
    return whatsApp(
      context,
      phone: AgencyInfo.advisorWhatsApp,
      message: message ??
          'Hola, quiero hablar con un asesor de Book N Go.',
    );
  }

  static Future<void> agencyWhatsApp(BuildContext context) {
    return whatsApp(
      context,
      phone: AgencyInfo.agencyWhatsApp,
      message: 'Hola, escribo desde la app de Book N Go.',
    );
  }

  static Future<void> email(BuildContext context) {
    return open(context, Uri.parse('mailto:${AgencyInfo.email}'));
  }

  static Future<void> expertPhone(BuildContext context) {
    return open(context, Uri.parse('tel:+${AgencyInfo.expertPhone}'));
  }

  static Future<void> instagram(BuildContext context) {
    return open(context, Uri.parse(AgencyInfo.instagramUrl));
  }

  static Future<void> facebook(BuildContext context) {
    return open(context, Uri.parse(AgencyInfo.facebookUrl));
  }

  static Future<void> map(BuildContext context) {
    final url = Platform.isIOS ? AgencyInfo.appleMapsUrl : AgencyInfo.googleMapsUrl;
    return open(context, Uri.parse(url));
  }

  static void _showFailure(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No se pudo abrir el enlace')),
    );
  }
}
