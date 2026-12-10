import 'dart:convert';

import 'package:atidi_patient/utils/base_controller.dart';
import 'package:atidi_patient/utils/country_code.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class LocationController extends BaseController {
  // Location variables
  double userLatitude = 0.0;
  double userLongitude = 0.0;
  String? userISOCountryCode;
  String? userFullAddress;
  String? userCityLocation;
  String? userStateLocation;
  String? userCountryLocation;
  String? userPostalCodeLocation;
  String? userAreaLocation;
  String? userStreetLocation;

  RxBool locationLoading = false.obs;
  RxBool isLocationAllowed = false.obs;
  RxBool hasCheckedPermission = false.obs;

  Position? userCurrentPosition;
  RxList<Map<String, String>> locationSuggestions = <Map<String, String>>[].obs;

  RxString initialCountryCode = "US".obs;

  Future<bool> checkLocationPermissions() async {
    hasCheckedPermission.value = true;
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      isLocationAllowed.value = false;
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    // If permission is already granted (whileInUse or always), return true
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      isLocationAllowed.value = true;
      return true;
    }

    // If denied, request permission
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        isLocationAllowed.value = true;
        return true;
      }
      if (permission == LocationPermission.denied) {
        isLocationAllowed.value = false;
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      isLocationAllowed.value = false;
      return false;
    }

    // Default to true if we have any valid permission
    isLocationAllowed.value = true;
    return true;
  }

  Future<void> fetchCurrentLocation() async {
    try {
      bool hasPermission = await checkLocationPermissions();

      if (!hasPermission) {
        print(" Location permission denied");
        isLocationAllowed.value = false;
        return;
      }
      isLocationAllowed.value = true;
      locationLoading.value = true;
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      userCurrentPosition = position;
      userLatitude = position.latitude;
      userLongitude = position.longitude;

      await getAddressFromCoordinates(userLatitude, userLongitude);

      update();
    } catch (e) {
      print(' Error fetching location: $e');
      isLocationAllowed.value = false;
    } finally {
      locationLoading.value = false;
    }
  }

  // Get address from coordinates
  Future<void> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;

        userISOCountryCode = place.isoCountryCode;
        userFullAddress = [
          place.street,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.country,
        ].where((value) => value != null && value.isNotEmpty).join(', ');

        userStreetLocation = place.street;
        userAreaLocation = place.subLocality;
        userCityLocation = place.locality;
        userStateLocation = place.administrativeArea;
        userCountryLocation = place.country;
        userPostalCodeLocation = place.postalCode;

        setPhoneCountryCodeFromLocation();
      }

      update();
    } catch (e) {
      print('Error getting address: $e');
    }
  }

  Future<List<Map<String, String>>> fetchSuggestionsUsingInput(
    String input,
  ) async {
    List<Map<String, String>> suggestions = [];

    if (splashCtrl.googleApiKey.isEmpty) {
      print('Google API key is not set');
      return suggestions;
    }

    String url =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json?input=$input&key=${splashCtrl.googleApiKey}';

    try {
      var response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        suggestions = (data['predictions'] as List)
            .map(
              (prediction) => {
                'description': prediction['description'] as String,
                'place_id': prediction['place_id'] as String,
              },
            )
            .toList();

        locationSuggestions.value = suggestions;
      }

      update();
      return suggestions;
    } catch (e) {
      print('Error fetching suggestions: $e');
      return suggestions;
    }
  }

  void setPhoneCountryCodeFromLocation() {
    if (userISOCountryCode != null && userISOCountryCode!.isNotEmpty) {
      String isoCode = userISOCountryCode!.toUpperCase();

      String? dialCode = getPhoneDialCodeFromISOCode(isoCode);

      if (dialCode != null) {
        signupCtrl.phoneNumberCountryCode.value = "+$dialCode";
        loginCtrl.phoneNumberCountryCode.value = isoCode;
        initialCountryCode.value = isoCode;
        signupCtrl.phoneFieldKey.value = UniqueKey();

        update();
      } else {
        print('Phone dial code not found for ISO country code: $isoCode');
      }
    }
  }

  @override
  void onClose() {
    isLocationAllowed.close();
    locationLoading.close();
    hasCheckedPermission.close();
    locationSuggestions.close();
    userCurrentPosition = null;
    userFullAddress = null;
    userCityLocation = null;
    userStateLocation = null;
    userCountryLocation = null;
    userPostalCodeLocation = null;
    userAreaLocation = null;
    userStreetLocation = null;
    userISOCountryCode = null;
    userLatitude = 0.0;
    userLongitude = 0.0;
    super.onClose();
  }
}
