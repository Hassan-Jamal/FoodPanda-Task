// lib/delivery_rider/rider_profile.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class RiderProfile extends StatefulWidget {
  const RiderProfile({Key? key}) : super(key: key);

  @override
  State<RiderProfile> createState() => _RiderProfileState();
}

class _RiderProfileState extends State<RiderProfile> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _vehicle = TextEditingController();
  final _cnic = TextEditingController();
  final _license = TextEditingController();
  final _emergency = TextEditingController();

  bool _loading = false;
  String? _email;
  int completedOrders = 0;
  double rating = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _email = user.email;
    final doc = await FirebaseFirestore.instance.collection('riders').doc(user.uid).get();
    if (!mounted) return;
    if (doc.exists) {
      final data = doc.data()!;
      _name.text = data['name'] ?? '';
      _contact.text = data['contact'] ?? '';
      _vehicle.text = data['vehicle'] ?? '';
      _cnic.text = data['cnic'] ?? '';
      _license.text = data['license'] ?? '';
      _emergency.text = data['emergency'] ?? '';
      completedOrders = data['completedOrders'] ?? 0;
      rating = (data['rating'] ?? 0).toDouble();
      setState(() {});
    }
  }

  Future<void> _saveProfile({bool includeLocation = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      Map<String, dynamic> payload = {
        'name': _name.text.trim(),
        'contact': _contact.text.trim(),
        'vehicle': _vehicle.text.trim(),
        'cnic': _cnic.text.trim(),
        'license': _license.text.trim(),
        'emergency': _emergency.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (includeLocation) {
        LocationPermission p = await Geolocator.checkPermission();
        if (p == LocationPermission.denied) {
          p = await Geolocator.requestPermission();
        }
        if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
          throw Exception('Location permission required');
        }
        final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.best);
        payload['location'] = {'lat': pos.latitude, 'lng': pos.longitude};
      }

      await FirebaseFirestore.instance.collection('riders').doc(user.uid).set(payload, SetOptions(merge: true));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _vehicle.dispose();
    _cnic.dispose();
    _license.dispose();
    _emergency.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFFD81B60);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rider Profile'),
        backgroundColor: Colors.white,
        foregroundColor: primary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Motivational quote
          Card(
            color: primary.withOpacity(0.1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                '"Great service brings great rewards – keep riding with passion!"',
                style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.black87),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Avatar & stats
          Column(
            children: [
              CircleAvatar(radius: 44, backgroundColor: primary.withOpacity(0.12), child: Icon(Icons.person, size: 50, color: primary)),
              const SizedBox(height: 8),
              Text(_email ?? '', style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatBox("Completed Orders", completedOrders.toString()),
                  _buildStatBox("Rating", rating.toStringAsFixed(1)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Profile form
          Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(_name, "Full Name"),
                _buildTextField(_contact, "Contact Number", type: TextInputType.phone),
                _buildTextField(_vehicle, "Vehicle (e.g., Bike - ABC123)"),
                _buildTextField(_cnic, "CNIC / ID Number"),
                _buildTextField(_license, "License Number"),
                _buildTextField(_emergency, "Emergency Contact"),
                const SizedBox(height: 20),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _loading ? null : () => _saveProfile(includeLocation: false),
                        icon: const Icon(Icons.save),
                        label: const Text('Save'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _loading ? null : () => _saveProfile(includeLocation: true),
                      icon: const Icon(Icons.my_location),
                      label: const Text('Save & Update Location'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.9)),
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        validator: (v) => v == null || v.trim().isEmpty ? 'Enter $label' : null,
      ),
    );
  }

  Widget _buildStatBox(String title, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(title, style: const TextStyle(color: Colors.black54)),
      ],
    );
  }
}
