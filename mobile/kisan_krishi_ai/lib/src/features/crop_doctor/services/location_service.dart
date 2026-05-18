import 'package:geolocator/geolocator.dart';

class ShopLocation {
  final String name;
  final double distanceKm;
  
  ShopLocation(this.name, this.distanceKm);
}

class LocationService {
  Future<bool> _handlePermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<List<ShopLocation>> getNearbyFertilizerShops() async {
    final hasPermission = await _handlePermission();
    
    if (hasPermission) {
      try {
        // In a real app, use the coordinates to call a Places API.
        // Position position = await Geolocator.getCurrentPosition();
        await Future.delayed(const Duration(seconds: 1)); // Simulate network request
        
        return [
          ShopLocation("Kisan Agro Center", 2.4),
          ShopLocation("Sri Murugan Fertilizers", 5.1),
          ShopLocation("Tamil Nadu Agri Hub", 8.7),
        ];
      } catch (e) {
        print("Error getting location: $e");
      }
    }
    
    // Fallback/Mock
    return [
      ShopLocation("Kisan Agro Center", 2.4),
    ];
  }
}
