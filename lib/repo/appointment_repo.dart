import 'dart:developer' as developer;

import 'package:atidi_patient/api_service/api_client.dart';
import 'package:atidi_patient/models/appointments_model/add_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/all_appointments_response.dart';
import 'package:atidi_patient/models/appointments_model/cancel_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/chief_complaints_response.dart';
import 'package:atidi_patient/models/appointments_model/clinic_slots_response.dart';
import 'package:atidi_patient/models/appointments_model/doctors_list_response.dart';
import 'package:atidi_patient/models/appointments_model/edit_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/follow_up_response.dart';
import 'package:atidi_patient/models/appointments_model/reschedule_appointment_response.dart';
import 'package:atidi_patient/models/appointments_model/slot_availability_response.dart';
import 'package:atidi_patient/models/appointments_model/time_slots_response.dart';
import 'package:atidi_patient/models/home_model/view_clinic_response.dart';

class AppointmentRepo {
  Future<AllAppointmentsResponse?> getAllAppointments(body) async {
    try {
      var response = await apiClient.post(
        '/api/patient/getallappointments',
        body,
      );
      // print('Get All Appointments Response : $response');
      // print('Get All Appointments Body : $body');
      return AllAppointmentsResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<ViewClinicsResponse?> getViewClinics(body) async {
    try {
      var response = await apiClient.post('/api/user/clinic/users', body);
      return ViewClinicsResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<FollowUpResponse?> getFollowUpDetails(body) async {
    try {
      var response = await apiClient.post(
        '/api/appointment/getfollowupdetails',
        body,
      );
      return FollowUpResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<ChiefComplaintsResponse?> getChiefComplaints(body) async {
    try {
      var response = await apiClient.post('/api/chief_complaints/zero', body);
      return ChiefComplaintsResponse.fromJson(response);
    } catch (e) {
      print('Error fetching chief complaints: $e');
      return null;
    }
  }

  Future<DoctorsListResponse?> getAllDoctors(body) async {
    try {
      var response = await apiClient.post('/api/patient/getalldoctors', body);
      return DoctorsListResponse.fromJson(response);
    } catch (e) {
      print('Error fetching doctors: $e');
      return null;
    }
  }

  Future<TimeSlotsResponse?> getTimeSlots(body) async {
    try {
      var response = await apiClient.post('/api/doctor/slots', body);
      // print('Time Slots Request: $body');
      // print('Time Slots Response: $response');
      return TimeSlotsResponse.fromJson(response);
    } catch (e) {
      print('Error fetching time slots: $e');
      return null;
    }
  }

  Future<ClinicSlotResponse?> getClinicSlots(body) async {
    try {
      var response = await apiClient.post('/api/clinic/getclinicslots', body);
      // print('Clinic Slots Response: $body');
      return ClinicSlotResponse.fromJson(response);
    } catch (e) {
      print('Error fetching time slots: $e');
      return null;
    }
  }

  Future<SlotAvailabilityResponse?> getSlotAvailability(
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await apiClient.post(
        '/api/clinic/slot-availability',
        body,
      );
      return SlotAvailabilityResponse.fromJson(response);
    } catch (e) {
      developer.log(
        'Error fetching slot availability',
        name: 'AppointmentRepo',
        error: e,
      );
      return null;
    }
  }

  Future<AddAppointmentResponse?> addAppointment(body) async {
    try {
      var response = await apiClient.post(
        '/api/appointment/addappointment',
        body,
      );
      return AddAppointmentResponse.fromJson(response);
    } catch (e) {
      print('Error adding appointment: $e');
      return null;
    }
  }

  Future<RescheduleAppointmentResponse?> rescheduleAppointment(body) async {
    try {
      var response = await apiClient.post(
        '/api/appointment/addappointment',
        body,
      );
      return RescheduleAppointmentResponse.fromJson(response);
    } catch (e) {
      print('Error rescheduling appointment: $e');
      return null;
    }
  }

  Future<CancelAppointmentResponse?> cancelAppointment(body) async {
    try {
      var response = await apiClient.post('/api/appointment/completed', body);
      return CancelAppointmentResponse.fromJson(response);
    } catch (e) {
      print('Error cancelling appointment: $e');
      return null;
    }
  }

  Future<EditBookAppointmentResponse?> getAppointment(body) async {
    try {
      var response = await apiClient.post(
        '/api/appointment/getappointment',
        body,
      );
      // print('Get Appointment Response: $body');
      // print('Get Appointment Response: ${response.toString()}');
      return EditBookAppointmentResponse.fromJson(response);
    } catch (e, stackTrace) {
      print('Error fetching appointment: $e $stackTrace');
      return null;
    }
  }
}
