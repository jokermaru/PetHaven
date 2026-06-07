import 'package:flutter/material.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as maps;

import '../../core/constants/api_constants.dart';
import 'onboarding_provider.dart';
import 'onboarding_scaffold.dart';

class AddressScreen extends ConsumerStatefulWidget {
  const AddressScreen({super.key});

  @override
  ConsumerState<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends ConsumerState<AddressScreen> {
  final _addressCtrl = TextEditingController();
  late final FlutterGooglePlacesSdk? _places;
  List<AutocompletePrediction> _predictions = [];
  bool _isLocating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _places = ApiConstants.googleMapsApiKey.isEmpty
        ? null
        : FlutterGooglePlacesSdk(ApiConstants.googleMapsApiKey);
    final address = ref.read(onboardingControllerProvider).address;
    if (address != null) _addressCtrl.text = address;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchPlaces(String query) async {
    if (_places == null || query.trim().length < 3) {
      setState(() => _predictions = []);
      return;
    }

    try {
      final response = await _places.findAutocompletePredictions(query);
      if (!mounted) return;
      setState(() => _predictions = response.predictions);
    } catch (_) {
      if (!mounted) return;
      setState(() => _predictions = []);
    }
  }

  Future<void> _useCurrentLocation() async {
    setState(() {
      _isLocating = true;
      _errorMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services are disabled.');
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Location permission is required.');
      }

      final position = await Geolocator.getCurrentPosition();
      final address =
          'Current location (${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)})';
      _addressCtrl.text = address;
      ref
          .read(onboardingControllerProvider.notifier)
          .setAddress(
            address,
            position: maps.LatLng(position.latitude, position.longitude),
          );
    } catch (error) {
      setState(() => _errorMessage = error.toString());
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final controller = ref.read(onboardingControllerProvider.notifier);

    return OnboardingScaffold(
      step: 2,
      totalSteps: 5,
      title: 'Where are you located?',
      primaryLabel: 'Continue',
      isPrimaryEnabled: state.address != null && state.address!.isNotEmpty,
      onPrimaryPressed: () => context.pushNamed('onboarding.pet'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _addressCtrl,
            decoration: const InputDecoration(
              labelText: 'Search address',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              controller.setAddress(value);
              _searchPlaces(value);
            },
          ),
          if (_predictions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: _predictions.take(4).map((prediction) {
                  return ListTile(
                    title: Text(prediction.primaryText),
                    subtitle: Text(prediction.secondaryText),
                    onTap: () {
                      _addressCtrl.text = prediction.fullText;
                      controller.setAddress(prediction.fullText);
                      setState(() => _predictions = []);
                    },
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: _isLocating ? null : _useCurrentLocation,
            icon: _isLocating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: const Text('Use My Current Location'),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (state.address != null && state.address!.isNotEmpty) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text('Selected address: ${state.address}'),
              ),
            ),
          ],
          if (state.position != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 180,
                child: maps.GoogleMap(
                  initialCameraPosition: maps.CameraPosition(
                    target: state.position!,
                    zoom: 14,
                  ),
                  markers: {
                    maps.Marker(
                      markerId: const maps.MarkerId('selected-location'),
                      position: state.position!,
                    ),
                  },
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
