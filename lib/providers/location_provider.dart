import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class Address {
  final String id;
  final String label; // Home, Work, Other
  final String addressLine;
  final String area;
  final int deliveryTimeMinutes;
  final double? latitude;
  final double? longitude;

  Address({
    required this.id,
    required this.label,
    required this.addressLine,
    required this.area,
    required this.deliveryTimeMinutes,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'addressLine': addressLine,
        'area': area,
        'deliveryTimeMinutes': deliveryTimeMinutes,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        id: json['id'] as String,
        label: json['label'] as String,
        addressLine: json['addressLine'] as String,
        area: json['area'] as String,
        deliveryTimeMinutes: json['deliveryTimeMinutes'] as int,
        latitude: json['latitude'] as double?,
        longitude: json['longitude'] as double?,
      );
}

class LocationProvider with ChangeNotifier {
  List<Address> _addresses = [];
  int _selectedAddressIndex = 0;
  bool _isFetchingLocation = false;
  String? _locationError;

  LocationProvider() {
    _loadFromPrefs();
  }

  List<Address> get addresses => [..._addresses];
  Address? get selectedAddress => _addresses.isNotEmpty && _selectedAddressIndex < _addresses.length ? _addresses[_selectedAddressIndex] : null;
  bool get isFetchingLocation => _isFetchingLocation;
  String? get locationError => _locationError;

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load addresses
    final data = prefs.getString('saved_addresses');
    if (data != null) {
      final List<dynamic> decoded = json.decode(data);
      _addresses = decoded.map((e) => Address.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      // Default fallback if no addresses saved
      _addresses = [
        Address(
          id: '1',
          label: 'Home',
          addressLine: 'Flat No. 402, Sunshine Apartments',
          area: 'Sector 45, Gurgaon',
          deliveryTimeMinutes: 8,
        ),
      ];
    }
    
    // Load selected index
    _selectedAddressIndex = prefs.getInt('selected_address_index') ?? 0;
    if (_selectedAddressIndex >= _addresses.length) {
      _selectedAddressIndex = 0;
    }
    
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(_addresses.map((a) => a.toJson()).toList());
    await prefs.setString('saved_addresses', data);
    await prefs.setInt('selected_address_index', _selectedAddressIndex);
  }

  void selectAddress(int index) {
    if (index >= 0 && index < _addresses.length) {
      _selectedAddressIndex = index;
      _saveToPrefs();
      notifyListeners();
    }
  }

  Future<void> fetchCurrentLocation() async {
    _isFetchingLocation = true;
    _locationError = null;
    notifyListeners();

    try {
      bool serviceEnabled;
      LocationPermission permission;

      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationError = 'Location services are disabled.';
        throw Exception(_locationError);
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _locationError = 'Location permissions are denied';
          throw Exception(_locationError);
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        _locationError = 'Location permissions are permanently denied.';
        throw Exception(_locationError);
      } 

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      // Reverse geocode using OpenStreetMap Nominatim
      final url = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}');
      final response = await http.get(url, headers: {
        'User-Agent': 'ShopVerse/1.0',
      }).timeout(const Duration(seconds: 10));

      String addressLine = 'Location found';
      String area = 'Lat: ${position.latitude.toStringAsFixed(2)}, Lng: ${position.longitude.toStringAsFixed(2)}';

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data != null && data['address'] != null) {
          final addr = data['address'];
          area = addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['state_district'] ?? area;
          
          final road = addr['road'];
          final suburb = addr['suburb'];
          if (road != null && suburb != null) {
            addressLine = '$road, $suburb';
          } else if (road != null) {
            addressLine = road;
          } else if (suburb != null) {
            addressLine = suburb;
          } else {
            addressLine = data['display_name'] ?? addressLine;
          }
        }
      }

      final newAddress = Address(
        id: DateTime.now().toString(),
        label: 'Current Location',
        addressLine: addressLine,
        area: area,
        deliveryTimeMinutes: 10,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      _addresses.insert(0, newAddress); // add to top
      _selectedAddressIndex = 0;
      await _saveToPrefs();

    } catch (e) {
      debugPrint("Error fetching location: $e");
      _locationError ??= 'Failed to fetch location. Please check your connection.';
    } finally {
      _isFetchingLocation = false;
      notifyListeners();
    }
  }

  void addAddress(String label, String line, String area) {
    final newAddress = Address(
      id: DateTime.now().toString(),
      label: label,
      addressLine: line,
      area: area,
      deliveryTimeMinutes: (8 + (15 * (1 - 0.5))).toInt(), // Random mock time
    );
    _addresses.add(newAddress);
    _selectedAddressIndex = _addresses.length - 1;
    _saveToPrefs();
    notifyListeners();
  }

  void removeAddress(String id) {
    if (_addresses.length <= 1) return; // keep at least one
    _addresses.removeWhere((a) => a.id == id);
    if (_selectedAddressIndex >= _addresses.length) {
      _selectedAddressIndex = 0;
    }
    _saveToPrefs();
    notifyListeners();
  }
}
