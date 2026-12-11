// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../contacts/data/contacts_store.dart';
import '../../contacts/domain/contact.dart';
import '../../trip/application/trip_controller.dart';
import '../domain/escalation_message.dart';

enum _LocationStatus { loading, ready, unavailable }

/// The alert screen. It only prepares a message and opens the messages app.
class EscalationScreen extends StatefulWidget {
  const EscalationScreen({
    super.key,
    required this.controller,
    required this.contactsStore,
  });

  final TripController controller;
  final ContactsStore contactsStore;

  @override
  State<EscalationScreen> createState() => _EscalationScreenState();
}

class _EscalationScreenState extends State<EscalationScreen> {
  _LocationStatus _status = _LocationStatus.loading;
  double? _lat;
  double? _lng;
  String? _note;

  List<Contact> _contacts = const [];

  String get _message => EscalationMessage.build(lat: _lat, lng: _lng);

  @override
  void initState() {
    super.initState();
    _contacts = widget.contactsStore.loadAll();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _finishLocation();
        return;
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        ).timeout(const Duration(seconds: 8));
      } catch (_) {
        position = null;
      }

      position ??= await Geolocator.getLastKnownPosition();
      if (position == null) {
        _finishLocation();
        return;
      }

      if (!mounted) return;
      setState(() {
        _lat = position!.latitude;
        _lng = position.longitude;
        _status = _LocationStatus.ready;
      });
    } catch (_) {
      _finishLocation();
    }
  }

  void _finishLocation() {
    if (!mounted) return;
    setState(() => _status = _LocationStatus.unavailable);
  }

  String get _locationText {
    return switch (_status) {
      _LocationStatus.loading => 'جاري تحديد الموقع...',
      _LocationStatus.ready => 'الموقع جاهز',
      _LocationStatus.unavailable => 'الموقع مش متاح',
    };
  }

  Future<void> _openSms(Contact contact) async {
    final uri = SmsLink.build(contact.phone, _message);
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!mounted) return;
    setState(() {
      _note = opened ? 'الرسالة جاهزة في الرسائل' : 'تعذر فتح الرسائل';
    });
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _message));
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('تم نسخ الرسالة')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('محتاجين نطمّن عليكي')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            _locationText,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_message),
            ),
          ),
          const SizedBox(height: 24),
          if (_contacts.isEmpty)
            const Text('مفيش جهات اتصال محفوظة')
          else
            for (final contact in _contacts)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.tonal(
                  onPressed: () => _openSms(contact),
                  child: Text('افتحي رسالة لـ ${contact.name}'),
                ),
              ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _copy,
            child: const Text('نسخ الرسالة'),
          ),
          if (_note != null) ...[
            const SizedBox(height: 12),
            Text(
              _note!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          const SizedBox(height: 24),
          TextButton(
            onPressed: widget.controller.reset,
            child: const Text('إنهاء'),
          ),
        ],
      ),
    );
  }
}
