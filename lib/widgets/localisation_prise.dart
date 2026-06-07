import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Widget qui obtient la position GPS et affiche une mini-carte Google Maps.
class LocalisationPrise extends StatefulWidget {
  final void Function(double lat, double lng, String adresse)
      onLocalisationSelectionnee;

  const LocalisationPrise({super.key, required this.onLocalisationSelectionnee});

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  double? _latitude;
  double? _longitude;
  String? _adresse;
  bool _chargement = false;

  /// Vérifie les permissions, obtient le GPS et convertit en adresse.
  Future<void> _obtenirLocalisation() async {
    setState(() => _chargement = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission de localisation refusée.')),
          );
        }
        setState(() => _chargement = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String adresseObtenue = 'Adresse inconnue';
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        adresseObtenue = '${p.locality}, ${p.country}';
      }

      setState(() {
        _latitude = position.latitude;
        _longitude = position.longitude;
        _adresse = adresseObtenue;
        _chargement = false;
      });

      widget.onLocalisationSelectionnee(
        position.latitude,
        position.longitude,
        adresseObtenue,
      );
    } catch (e) {
      setState(() => _chargement = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur de localisation : $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_latitude != null && _longitude != null) {
      return Column(
        children: [
          SizedBox(
            height: 170,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(_latitude!, _longitude!),
                zoom: 14,
              ),
              markers: {
                Marker(
                  markerId: const MarkerId('position'),
                  position: LatLng(_latitude!, _longitude!),
                ),
              },
              zoomControlsEnabled: false,
              scrollGesturesEnabled: false,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _adresse ?? '',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      );
    }

    return TextButton.icon(
      onPressed: _obtenirLocalisation,
      icon: const Icon(Icons.location_on),
      label: const Text('Obtenir ma localisation'),
    );
  }
}
