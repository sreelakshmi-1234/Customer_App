import 'package:atidi_patient/api_service/api_client.dart';
import 'package:atidi_patient/models/bills_model/bills_response.dart';
import 'package:atidi_patient/models/bills_model/clinics_response.dart';
import 'package:atidi_patient/models/bills_model/detailed_bill_view_response.dart';
import 'package:atidi_patient/models/bills_model/payment_response.dart';

class BillsRepo {
  Future<BillsResponse?> getAllBills(body) async {
    try {
      var response = await apiClient.post('/api/payments/getbills', body);
      return BillsResponse.fromJson(response);
    } catch (e) {
      print('Register Error : $e');
      return null;
    }
  }

  Future<DetailedBillViewResponse?> getDetailedBillView(body) async {
    try {
      var response = await apiClient.post('/api/payments/getbills/items', body);
      return DetailedBillViewResponse.fromJson(response);
    } catch (e) {
      print('Get Detailed Bill View Error : $e');
      return null;
    }
  }

  Future<PaymentResponse?> createOrderCashfree(body) async {
    try {
      var response = await apiClient.post('/api/create-order/cashfree', body);
      return PaymentResponse.fromJson(response);
    } catch (e) {
      print('Create Order Cashfree Error : $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> verifyPayment(body) async {
    try {
      var response = await apiClient.post('/api/verify-payment', body);
      return response;
    } catch (e) {
      print('Verify Payment Error : $e');
      return null;
    }
  }

  Future<ClinicsResponse?> getClinics(body) async {
    try {
      var response = await apiClient.post(
        '/api/payments/bills/getclinics',
        body,
      );
      return ClinicsResponse.fromJson(response);
    } catch (e) {
      print('Get Clinics Error : $e');
      return null;
    }
  }

  Future<dynamic> getBillItems(body) async {
    try {
      final type = body is Map<String, dynamic> ? body['type'] : null;

      if (type == 'download') {
        final fileBytes = await apiClient.postDownload(
          '/api/payments/getbills/items',
          body,
        );
        return fileBytes;
      } else {
        var response = await apiClient.post(
          '/api/payments/getbills/items',
          body,
        );

        return response;
      }
    } catch (e) {
      print('Get Bill Items Error : $e');
      return null;
    }
  }

  Future<DetailedBillViewResponse?> getDetailedBillViewForPrint(body) async {
    try {
      var response = await apiClient.post('/api/payments/getbills/items', body);
      return DetailedBillViewResponse.fromJson(response);
    } catch (e) {
      print('Get Detailed Bill View For Print Error : $e');
      return null;
    }
  }

  Future<dynamic> previewInvoice(body) async {
    try {
      final type = body is Map<String, dynamic> ? body['type'] : null;

      if (type == 'download') {
        final fileBytes = await apiClient.postDownload(
          '/api/preview-invoice',
          body,
        );
        return fileBytes;
      } else {
        var response = await apiClient.post('/api/preview-invoice', body);
        return response;
      }
    } catch (e, stackTrace) {
      print('Preview Invoice Error : $e');
      print('Preview Invoice Stack Trace : $stackTrace');
    }
  }
}
