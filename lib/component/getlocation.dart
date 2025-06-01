import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

class LocationButton extends StatefulWidget {
  final Function(Position?)? onLocationObtained;
  final String initialButtonText;
  final String obtainedButtonText;
  final Color initialColor;
  final Color obtainedColor;
  final bool enabled;
  final bool isButtonDisabled; // New parameter

  const LocationButton({
    Key? key,
    this.onLocationObtained,
    this.initialButtonText = "Get Current Location",
    this.obtainedButtonText = "Location Obtained",
    this.initialColor = const Color(0xFF5C8D69),
    this.obtainedColor = Colors.lightGreen,
    this.enabled = true,
    this.isButtonDisabled = false, // Default to false
  }) : super(key: key);

  @override
  _LocationButtonState createState() => _LocationButtonState();
}

class _LocationButtonState extends State<LocationButton> {
  bool _isGettingLocation = false;
  bool _locationObtained = false;
  Position? _currentPosition;

  Future<void> _getCurrentLocation() async {
    if (!widget.enabled) return;

    setState(() {
      _isGettingLocation = true;
    });

    try {
      // Check and request location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showLocationPermissionDialog();
          setState(() => _isGettingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationPermissionDialog();
        setState(() => _isGettingLocation = false);
        return;
      }

      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showEnableLocationServiceDialog();
        setState(() => _isGettingLocation = false);
        return;
      }

      // Get current position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _locationObtained = true;
        _isGettingLocation = false;
      });

      widget.onLocationObtained?.call(position);
    } catch (e) {
      print('Error getting location: $e');
      setState(() => _isGettingLocation = false);
      widget.onLocationObtained?.call(null);
    }
  }

  void _showLocationPermissionDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Center(
            child: Column(
              children: [
                Icon(
                  Icons.location_on,
                  color: Colors.red,
                  size: 40.0,
                ),
                const SizedBox(height: 8.0), // Added some spacing
                const Text('Location Permission Required'),
              ],
            ),
          ),
          content: const Text(
              'Please enable location permissions to continue. This app needs access to your location.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
              },
              child: const Text('Enable'),
            ),
          ],
        );
      },
    );
  }

  void _showEnableLocationServiceDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Location Service Disabled'),
          content: const Text('Please enable location services to continue.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Geolocator.openLocationSettings();
              },
              child: const Text('Enable'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Updated isDisabled to include isButtonDisabled
    final bool isDisabled = widget.isButtonDisabled || !widget.enabled || _isGettingLocation;
    final bool showObtainedState = _locationObtained && widget.enabled;

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: isDisabled ? null : _getCurrentLocation,
        style: ElevatedButton.styleFrom(
          backgroundColor: isDisabled
              ? Colors.grey.shade400
              : showObtainedState
              ? widget.obtainedColor
              : widget.initialColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _buildButtonContent(),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (_isGettingLocation) {
      return const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
          SizedBox(width: 12),
          Text(
            'Getting Location...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }

    return Text(
      !widget.enabled
          ? "Location Disabled"
          : _locationObtained
          ? widget.obtainedButtonText
          : widget.initialButtonText,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}