import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class Launchers {
  Launchers._();

  static Future<void> call(BuildContext context, String number) async {
    final ok = await _try(Uri(scheme: 'tel', path: number));
    if (!ok && context.mounted) _snack(context, number);
  }

  static Future<void> whatsapp(BuildContext context, String number) async {
    final ok = await _try(Uri.parse('https://wa.me/${number.replaceAll('+', '')}'));
    if (!ok && context.mounted) _snack(context, number);
  }

  static Future<void> directions(BuildContext context, double lat, double lng) async {
    final ok = await _try(Uri.parse('https://www.openstreetmap.org/directions?to=$lat,$lng'));
    if (!ok && context.mounted) _snack(context, '$lat, $lng');
  }

  static Future<void> copy(BuildContext context, String text, {String? message}) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message ?? text)));
    }
  }

  static Future<bool> _try(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static void _snack(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}
