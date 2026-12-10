import 'package:atidi_patient/models/home_model/near_by_clinics_response.dart';
import 'package:atidi_patient/utils/assets.dart';
import 'package:atidi_patient/utils/index.dart';
import 'package:atidi_patient/utils/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import 'hospital_details_screen.dart';

class HospitalsListScreen extends StatefulWidget {
  const HospitalsListScreen({super.key});

  @override
  State<HospitalsListScreen> createState() => _HospitalsListScreenState();
}

class _HospitalsListScreenState extends State<HospitalsListScreen> {
  final TextEditingController _hospitalSearchController =
      TextEditingController();
  final TextEditingController _stateSearchController = TextEditingController();
  final TextEditingController _citySearchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Rx<String> _hospitalSearchQuery = ''.obs;
  final Rx<String> _stateSearchQuery = ''.obs;
  final Rx<String> _citySearchQuery = ''.obs;
  final Rx<String?> _selectedState = Rx<String?>(null);
  final Rx<String?> _selectedCity = Rx<String?>(null);
  bool _isLoadingMore = false;

  void _onHospitalSearchChanged() {
    _hospitalSearchQuery.value = _hospitalSearchController.text.trim();
  }

  void _onStateSearchChanged() {
    _stateSearchQuery.value = _stateSearchController.text.trim();
  }

  void _onCitySearchChanged() {
    _citySearchQuery.value = _citySearchController.text.trim();
  }

  @override
  void initState() {
    super.initState();
    _hospitalSearchController.addListener(_onHospitalSearchChanged);
    _stateSearchController.addListener(_onStateSearchChanged);
    _citySearchController.addListener(_onCitySearchChanged);
    _scrollController.addListener(_onScroll);
    _checkLocationPermission();
    _loadClinicsIfNeeded();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 200) {
      if (!_isLoadingMore &&
          !homeCtrl.isLoadingMoreClinics.value &&
          homeCtrl.hasMoreClinics.value &&
          !homeCtrl.isLoadingClinics.value) {
        _isLoadingMore = true;
        homeCtrl
            .loadMoreClinics(
              search: _hospitalSearchQuery.value,
              state: _selectedState.value,
              city: _selectedCity.value,
            )
            .then((_) {
              _isLoadingMore = false;
            })
            .catchError((_) {
              _isLoadingMore = false;
            });
      }
    }
  }

  @override
  void dispose() {
    _hospitalSearchController.removeListener(_onHospitalSearchChanged);
    _stateSearchController.removeListener(_onStateSearchChanged);
    _citySearchController.removeListener(_onCitySearchChanged);
    _scrollController.removeListener(_onScroll);
    _hospitalSearchController.dispose();
    _stateSearchController.dispose();
    _citySearchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadClinicsIfNeeded() {
    final clinics = homeCtrl.clinicsResponse.value;
    if (clinics == null || clinics.isEmpty) {
      homeCtrl.isLoadingClinics.value = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        homeCtrl.getClinicsbyLocation();
      });
    }
  }

  Future<void> _onRefresh() async {
    _hospitalSearchController.clear();
    _selectedState.value = null;
    _selectedCity.value = null;
    await homeCtrl.getClinicsbyLocation();
  }

  Future<void> _checkLocationPermission() async {
    if (!mounted) return;

    locationCtrl.hasCheckedPermission.value = true;

    LocationPermission permission = await Geolocator.checkPermission();
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (serviceEnabled &&
        (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always)) {
      locationCtrl.isLocationAllowed.value = true;

      if (locationCtrl.userLatitude == 0.0 &&
          locationCtrl.userLongitude == 0.0) {
        await locationCtrl.fetchCurrentLocation();
        await homeCtrl.getClinicsbyLocation();
      }
    } else {
      locationCtrl.isLocationAllowed.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 60, 16, 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: TextField(
                      controller: _hospitalSearchController,
                      decoration: InputDecoration(
                        hintText: 'Search Hospitals',
                        isDense: true,
                        hintStyle: AppTextStyles.roboto.copyWith(
                          fontSize: 13,
                          color: Colors.grey.shade400,
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.grey.shade400,
                          size: 20,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 14,
                        ),
                      ),
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Obx(
                  () => GestureDetector(
                    onTap: () => _showFilterOptions(context),
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color:
                              _selectedState.value != null ||
                                  _selectedCity.value != null
                              ? AppColors.primary
                              : AppColors.border,
                          width:
                              _selectedState.value != null ||
                                  _selectedCity.value != null
                              ? 1.5
                              : 0.5,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              Icons.filter_list,
                              color:
                                  _selectedState.value != null ||
                                      _selectedCity.value != null
                                  ? AppColors.primary
                                  : Colors.grey.shade600,
                              size: 24,
                            ),
                          ),
                          if (_selectedState.value != null ||
                              _selectedCity.value != null)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Obx(() {
              final isLoading = homeCtrl.isLoadingClinics.value;

              if (isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final needsPermission =
                  !locationCtrl.isLocationAllowed.value &&
                  locationCtrl.userLatitude == 0.0 &&
                  locationCtrl.userLongitude == 0.0;
              final hasFilter =
                  _selectedState.value != null || _selectedCity.value != null;

              if (needsPermission && !hasFilter) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.location_off_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Location Permission Required',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Enable location to find nearby hospitals or select a state and city.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () async {
                            bool serviceEnabled =
                                await Geolocator.isLocationServiceEnabled();
                            if (!serviceEnabled) {
                              await Geolocator.openLocationSettings();
                              await Future.delayed(
                                const Duration(milliseconds: 500),
                              );
                              await _checkLocationPermission();
                              return;
                            }

                            LocationPermission permission =
                                await Geolocator.checkPermission();

                            if (permission == LocationPermission.whileInUse ||
                                permission == LocationPermission.always) {
                              await locationCtrl.fetchCurrentLocation();
                              await homeCtrl.getClinicsbyLocation();
                              return;
                            }

                            if (permission == LocationPermission.denied ||
                                permission ==
                                    LocationPermission.deniedForever) {
                              await Geolocator.openAppSettings();
                              await Future.delayed(
                                const Duration(milliseconds: 500),
                              );
                              await _checkLocationPermission();
                            } else {
                              final hasPermission = await locationCtrl
                                  .checkLocationPermissions();
                              if (hasPermission) {
                                await locationCtrl.fetchCurrentLocation();
                                await homeCtrl.getClinicsbyLocation();
                              } else {
                                await Geolocator.openAppSettings();

                                await Future.delayed(
                                  const Duration(milliseconds: 500),
                                );

                                await _checkLocationPermission();
                              }
                            }
                          },
                          icon: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                          ),
                          label: const Text(
                            'Enable Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final clinics = homeCtrl.clinicsResponse.value;
              final searchQuery = _hospitalSearchQuery.value.toLowerCase();
              final selectedState = _selectedState.value;
              final selectedCity = _selectedCity.value;

              if (clinics == null || clinics.isEmpty) {
                return Center(
                  child: Text(
                    'No hospitals found.',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              List<Clinic> filteredClinics = clinics.where((clinic) {
                bool matchesName =
                    searchQuery.isEmpty ||
                    (clinic.clinicName?.toLowerCase().contains(searchQuery) ??
                        false);
                bool matchesState =
                    selectedState == null ||
                    (clinic.clinicState?.toLowerCase() ==
                        selectedState.toLowerCase());
                bool matchesCity =
                    selectedCity == null ||
                    (clinic.clinicCity?.toLowerCase() ==
                        selectedCity.toLowerCase());
                return matchesName && matchesState && matchesCity;
              }).toList();

              if (filteredClinics.isEmpty) {
                List<String> filters = [];
                if (searchQuery.isNotEmpty) {
                  filters.add('matching "$searchQuery"');
                }
                if (selectedState != null) {
                  filters.add('in $selectedState');
                }
                if (selectedCity != null) {
                  filters.add('in $selectedCity');
                }
                final message = filters.isEmpty
                    ? 'No hospitals found.'
                    : 'No hospitals found ${filters.join(' ')}.';
                return Center(
                  child: Text(
                    message,
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.only(
                    top: 0,
                    bottom: MediaQuery.of(context).padding.bottom + 30,
                  ),
                  itemCount:
                      filteredClinics.length +
                      (homeCtrl.isLoadingMoreClinics.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= filteredClinics.length) {
                      return Obx(() {
                        if (homeCtrl.isLoadingMoreClinics.value) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        return const SizedBox.shrink();
                      });
                    }

                    final clinic = filteredClinics[index];
                    return _HospitalCard(clinic: clinic);
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  void _showFilterOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.filter_list, color: AppColors.primary, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Filter Options',
                      style: AppTextStyles.roboto.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                  ),

                  if (_selectedState.value != null ||
                      _selectedCity.value != null)
                    TextButton(
                      onPressed: () {
                        _selectedState.value = null;
                        _selectedCity.value = null;
                        Navigator.pop(context);
                        homeCtrl.getClinicsbyLocation();
                      },
                      child: Text(
                        'Clear All',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 14,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'State',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                        Future.microtask(() {
                          if (mounted) {
                            _showStateSelection(this.context);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: _selectedState.value != null
                                  ? AppColors.primary
                                  : Colors.grey.shade400,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedState.value ?? 'Select State',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 14,
                                  color: _selectedState.value != null
                                      ? Colors.black87
                                      : Colors.grey.shade400,
                                  fontWeight: _selectedState.value != null
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_selectedState.value != null)
                              Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'City',
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => GestureDetector(
                      onTap: _selectedState.value != null
                          ? () {
                              Navigator.pop(context);
                              _showCitySelection(context);
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: _selectedState.value != null
                              ? AppColors.background
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border,
                            width: 0.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              color: _selectedState.value != null
                                  ? (_selectedCity.value != null
                                        ? AppColors.primary
                                        : Colors.grey.shade400)
                                  : Colors.grey.shade400,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedCity.value ?? 'Select City',
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 14,
                                  color: _selectedState.value != null
                                      ? (_selectedCity.value != null
                                            ? Colors.black87
                                            : Colors.grey.shade400)
                                      : Colors.grey.shade400,
                                  fontWeight: _selectedCity.value != null
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_selectedCity.value != null)
                              Icon(
                                Icons.check_circle,
                                color: AppColors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_selectedState.value == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Please select a state first',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showStateSelection(BuildContext context) async {
    if (!mounted) return;

    if (homeCtrl.statesList.isEmpty) {
      await homeCtrl.getClinicStates();
    }
    if (!mounted) return;

    _stateSearchController.clear();

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Select State',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ),

                    if (_selectedState.value != null)
                      TextButton(
                        onPressed: () {
                          _selectedState.value = null;
                          _selectedCity.value = null;
                          Navigator.pop(context);
                        },
                        child: Text(
                          'Clear',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _stateSearchController,
                    decoration: InputDecoration(
                      hintText: 'Search State',
                      hintStyle: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() {
                final searchQuery = _stateSearchQuery.value.toLowerCase();
                final filteredStates = homeCtrl.statesList.where((state) {
                  return state.toLowerCase().contains(searchQuery);
                }).toList();

                return Expanded(
                  child: homeCtrl.isLoadingStates.value
                      ? const Center(child: CircularProgressIndicator())
                      : homeCtrl.statesList.isEmpty
                      ? Center(
                          child: Text(
                            'No states available.',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : filteredStates.isEmpty
                      ? Center(
                          child: Text(
                            'No states found.',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: false,
                          itemCount: filteredStates.length,
                          itemBuilder: (context, index) {
                            final state = filteredStates[index];
                            final isSelected = _selectedState.value == state;
                            return ListTile(
                              leading: Icon(
                                Icons.location_on_outlined,
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade400,
                              ),
                              title: Text(
                                state,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.black87,
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                      Icons.check_circle,
                                      color: AppColors.primary,
                                    )
                                  : null,
                              onTap: () {
                                _selectedState.value = state;
                                _selectedCity.value = null;
                                Navigator.pop(context);
                                Future.microtask(() {
                                  if (mounted) {
                                    _showCitySelection(this.context);
                                  }
                                });
                              },
                            );
                          },
                        ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  void _showCitySelection(BuildContext context) async {
    if (!mounted) return;

    if (_selectedState.value == null) {
      _showStateSelection(context);
      return;
    }
    if (!mounted) return;

    await homeCtrl.getCitiesByState(_selectedState.value!);
    if (!mounted) return;

    _citySearchController.clear();

    if (!mounted) return;

    final stateBeforeOpen = _selectedState.value;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select City',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.black87,
                            ),
                          ),
                          if (_selectedState.value != null)
                            Text(
                              'State: ${_selectedState.value}',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),

                    if (_selectedCity.value != null)
                      TextButton(
                        onPressed: () {
                          _selectedCity.value = null;
                          Navigator.pop(context);
                          homeCtrl.getClinicsbyLocation(
                            state: _selectedState.value,
                          );
                        },
                        child: Text(
                          'Clear',
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 14,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _citySearchController,
                    decoration: InputDecoration(
                      hintText: 'Search City',
                      hintStyle: AppTextStyles.roboto.copyWith(
                        fontSize: 14,
                        color: Colors.grey.shade400,
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        color: Colors.grey.shade400,
                        size: 20,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(() {
                final searchQuery = _citySearchQuery.value.toLowerCase();
                final filteredCities = homeCtrl.citiesList.where((city) {
                  return city.toLowerCase().contains(searchQuery);
                }).toList();

                return Expanded(
                  child: homeCtrl.isLoadingCities.value
                      ? const Center(child: CircularProgressIndicator())
                      : homeCtrl.citiesList.isEmpty
                      ? Center(
                          child: Text(
                            'No cities available.',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : filteredCities.isEmpty
                      ? Center(
                          child: Text(
                            'No cities found.',
                            style: AppTextStyles.roboto.copyWith(
                              fontSize: 14,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: false,
                          itemCount: filteredCities.length,
                          itemBuilder: (context, index) {
                            final city = filteredCities[index];
                            final isSelected = _selectedCity.value == city;
                            return ListTile(
                              leading: Icon(
                                Icons.location_city_outlined,
                                color: isSelected
                                    ? AppColors.primary
                                    : Colors.grey.shade400,
                              ),
                              title: Text(
                                city,
                                style: AppTextStyles.roboto.copyWith(
                                  fontSize: 16,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.black87,
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                      Icons.check_circle,
                                      color: AppColors.primary,
                                    )
                                  : null,
                              onTap: () {
                                _selectedCity.value = city;
                                Navigator.pop(context);
                                homeCtrl.getClinicsbyLocation(
                                  state: _selectedState.value,
                                  city: city,
                                );
                              },
                            );
                          },
                        ),
                );
              }),
            ],
          ),
        ),
      ),
    ).then((_) {
      if (mounted && _selectedCity.value == null && stateBeforeOpen != null) {
        homeCtrl.getClinicsbyLocation(state: stateBeforeOpen);
      }
    });
  }
}

class _HospitalCard extends StatelessWidget {
  final Clinic clinic;

  const _HospitalCard({required this.clinic});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        int? branchIdInt;
        if (clinic.branchId != null && clinic.branchId!.isNotEmpty) {
          branchIdInt = int.tryParse(clinic.branchId!);
        }
        final finalBranchId = branchIdInt ?? clinic.id;
        homeCtrl.viewClinicsResponse.value = null;
        Get.to(
          () => HospitalDetailsScreen(clinic: clinic, branchId: finalBranchId),
        );
      },
      child: Container(
        padding: const EdgeInsets.only(left: 10, right: 10, top: 5, bottom: 25),
        margin: const EdgeInsets.symmetric(horizontal: 5),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 75,
              height: 75,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
              ),
              child: clinic.clinicLogo != null && clinic.clinicLogo!.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        splashCtrl.s3BucketLink.value + clinic.clinicLogo!,
                        width: 75,
                        height: 75,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.local_hospital_outlined,
                              size: 40,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    )
                  : ClipOval(
                      child: Image.asset(
                        AppImages.logo,
                        width: 40,
                        height: 40,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey.shade300,
                            child: const Icon(
                              Icons.local_hospital_outlined,
                              size: 40,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                    ),
            ),
            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              clinic.clinicName?.toUpperCase() ??
                                  'Unknown Clinic',
                              style: AppTextStyles.roboto.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _buildAddress(clinic),
                    style: AppTextStyles.roboto.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),

                  Wrap(
                    spacing: 2,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (clinic.distance != null &&
                          _formatDistance(clinic.distance ?? 0).isNotEmpty)
                        Text(
                          _formatDistance(clinic.distance ?? 0),
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary.withOpacity(0.7),
                          ),
                        ),
                      const SizedBox(width: 2),
                      if (_getTodayTiming(clinic) != null)
                        Text(
                          _getTodayTiming(clinic)!,
                          style: AppTextStyles.roboto.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary.withOpacity(0.7),
                          ),
                        ),
                      const SizedBox(width: 5),
                      Image.asset(
                        AppImages.google,
                        width: 12,
                        height: 12,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        clinic.rating ?? '0.0',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary.withOpacity(0.7),
                        ),
                      ),
                      _buildStarRating(clinic.rating),
                      const SizedBox(width: 2),
                      Text(
                        '(${clinic.userRatingsTotal?.toString() ?? '0'})',
                        style: AppTextStyles.roboto.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildAddress(Clinic clinic) {
    final parts = <String>[];
    String? addressString;
    if (clinic.clinicLocation != null && clinic.clinicLocation!.isNotEmpty) {
      addressString = clinic.clinicLocation!;
    } else if (clinic.address != null && clinic.address.toString().isNotEmpty) {
      addressString = clinic.address.toString();
    }
    if (addressString != null && addressString.isNotEmpty) {
      final addressParts = addressString
          .split(',')
          .map((e) => e.trim())
          .toList();
      if (addressParts.length >= 4) {
        parts.addAll(addressParts.sublist(addressParts.length - 4));
      } else {
        parts.addAll(addressParts);
      }
    }
    if (parts.isEmpty &&
        clinic.clinicState != null &&
        clinic.clinicState!.isNotEmpty) {
      parts.add(clinic.clinicState!);
    }
    return parts.isEmpty ? '-' : parts.join(', ');
  }

  String _formatDistance(double distanceInKm) {
    if (distanceInKm == 0 || distanceInKm < 0.001) {
      return '';
    }

    final kmPart = distanceInKm.floor();
    final decimalPart = distanceInKm - kmPart;
    final metersPart = (decimalPart * 1000).round();

    if (kmPart > 0 && metersPart > 0) {
      return '${distanceInKm.toStringAsFixed(1)} km';
    } else if (kmPart > 0) {
      return '$kmPart km';
    } else {
      return '$metersPart m';
    }
  }

  String? _getTodayTiming(Clinic clinic) {
    if (clinic.googleTimings == null || clinic.googleTimings!.isEmpty) {
      return null;
    }
    final now = DateTime.now();
    final dayOfWeek = now.weekday;
    final dayNames = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    final todayName = dayNames[dayOfWeek - 1];
    for (final timing in clinic.googleTimings!) {
      if (timing.startsWith(todayName)) {
        final colonIndex = timing.indexOf(':');
        if (colonIndex != -1 && colonIndex < timing.length - 1) {
          final timingString = timing.substring(colonIndex + 1).trim();
          if (timingString.toLowerCase().contains('closed')) {
            return 'Closed';
          }
          final timeRanges = timingString.split(',');
          if (timeRanges.isNotEmpty) {
            final lastRange = timeRanges.last.trim();
            final rangeParts = lastRange.split(RegExp(r'[–-]'));
            if (rangeParts.length >= 2) {
              final endTime = rangeParts.last.trim();
              return 'Until: $endTime';
            }
          }

          return timingString;
        }
        return timing;
      }
    }

    return null;
  }

  Widget _buildStarRating(String? rating) {
    if (rating == null || rating.isEmpty) {
      return const SizedBox.shrink();
    }

    final ratingValue = double.tryParse(rating) ?? 0.0;
    final clampedRating = ratingValue.clamp(0.0, 5.0);
    final filledStars = clampedRating.floor();
    final partialFill = clampedRating - filledStars;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ...List.generate(
          filledStars,
          (index) => Padding(
            padding: const EdgeInsets.only(right: 1),
            child: Icon(Icons.star_rounded, size: 12, color: AppColors.rating),
          ),
        ),
        if (partialFill > 0)
          Padding(
            padding: const EdgeInsets.only(right: 1),
            child: SizedBox(
              width: 12,
              height: 12,
              child: Stack(
                children: [
                  Icon(
                    Icons.star_rounded,
                    size: 12,
                    color: Colors.grey.shade300,
                  ),
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: partialFill,
                      child: Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: AppColors.rating,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
