import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/features/credit/data/consent_api.dart';

void main() {
  test('search, send, and verify use the consent proxy', () async {
    final _Script script = _Script();
    final ConsentApi api = ConsentApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final ConsentFarmer? farmer = farmerFromConsent(
      (await api.findFarmer('56789')).json,
    );
    final ConsentOtpChallenge? challenge = otpChallengeFromConsent(
      (await api.sendOtp('56789')).json,
    );
    final bool verified = otpVerified(
      (await api.verifyOtp(
        consentRequest: '068pkeibfm',
        otpCode: '042192',
      )).json,
    );

    expect(script.calls, hasLength(3));
    expect(script.calls[0].method, 'GET');
    expect(script.calls[0].url.host, 'a2c-development.oanstaging.com');
    expect(script.calls[0].url.path, ApiEndpoints.consentFarmers);
    expect(script.calls[0].url.queryParameters['fayda_id'], '56789');

    expect(script.calls[1].method, 'POST');
    expect(script.calls[1].url.path, ApiEndpoints.consentOtp);
    expect(jsonDecode(script.calls[1].body), <String, Object?>{
      'fayda_id': '56789',
    });

    expect(script.calls[2].method, 'POST');
    expect(script.calls[2].url.path, ApiEndpoints.consentOtpVerify);
    expect(jsonDecode(script.calls[2].body), <String, Object?>{
      'consent_request': '068pkeibfm',
      'otp_code': '042192',
    });

    expect(farmer?.name, 'GIRMA TILAHUN BEKELE');
    expect(farmer?.phone, '+18289997752');
    expect(farmer?.id, '88');
    expect(farmer?.image, 'data:image/png;base64,aGk=');
    expect(challenge?.consentRequest, '068pkeibfm');
    expect(challenge?.maskedPhone, '09xxxxxx55');
    expect(challenge?.transactionId, 'C210AEC96CEA4AD29CDE659C4AEBDA49');
    expect(verified, isTrue);
  });

  test('reasons, fields, and consent submit use the proxy', () async {
    final _Script script = _Script();
    final ConsentApi api = ConsentApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final List<ConsentReason> reasons = reasonsFromConsent(
      (await api.reasons()).json,
    );
    final List<ConsentField> fields = fieldsFromConsent(
      (await api.allowedFields()).json,
    );
    final bool submitted = consentSubmitted(
      (await api.submitConsent(
        consentRequest: 'n1j2b0234g',
        consentType: 'specific',
        consentReasonId: 1,
        validityMonths: 1,
        filename: 'file-sample_150kB.pdf',
        fileBase64: 'JVBERi0xLjQKJc',
        allowedFieldIds: const <int>[2],
      )).json,
    );

    expect(reasons.single.name, 'Agri Loan Processing');
    expect(reasons.single.id, 1);
    expect(fields.single.name, 'Credit Access');
    expect(fields.single.id, 2);
    expect(script.calls[2].url.path, ApiEndpoints.consentRequests);
    expect(jsonDecode(script.calls[2].body), <String, Object?>{
      'consent_request': 'n1j2b0234g',
      'consent_type': 'specific',
      'consent_reason_id': 1,
      'validity_months': 1,
      'consent_form_filename': 'file-sample_150kB.pdf',
      'consent_form_base64': 'JVBERi0xLjQKJc',
      'allowed_data_field_ids': <int>[2],
    });
    expect(submitted, isTrue);
  });

  test('a failed lookup does not invent a farmer', () {
    expect(
      farmerFromConsent(<String, Object?>{
        'status': 'error',
        'message': 'Farmer not found.',
      }),
      isNull,
    );
    expect(otpVerified(<String, Object?>{'status': 'success'}), isFalse);
  });
}

class _Script extends http.BaseClient {
  final List<http.Request> calls = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    calls.add(sent);
    final String body = switch (sent.url.path) {
      ApiEndpoints.consentFarmers => _farmer,
      ApiEndpoints.consentOtp => _otp,
      ApiEndpoints.consentReasons => _reasons,
      ApiEndpoints.consentAllowedFields => _fields,
      ApiEndpoints.consentRequests => _consentSubmitted,
      _ => _verified,
    };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      200,
    );
  }
}

const String _farmer = '''
{
  "data": {
    "farmer": {
      "id": 88,
      "mobile": null,
      "name": "GIRMA TILAHUN BEKELE",
      "phone": "+18289997752",
      "type": "FIN",
      "profile_image_url": "data:image/png;base64,aGk="
    }
  },
  "message": "Farmer found successfully.",
  "status": "success"
}
''';

const String _otp = '''
{
  "data": {
    "consent_request": "068pkeibfm",
    "masked_phone": "09xxxxxx55",
    "transaction_id": "C210AEC96CEA4AD29CDE659C4AEBDA49"
  },
  "message": "OTP sent successfully. Proceed to verify OTP.",
  "status": "success"
}
''';

const String _reasons = '''
{
  "data": [
    {
      "description": "Description for Agri Loan Processing",
      "id": 1,
      "name": "Agri Loan Processing"
    }
  ],
  "status": "success"
}
''';

const String _fields = '''
{
  "data": [
    {"code": "101010", "id": 2, "name": "Credit Access"}
  ],
  "status": "success"
}
''';

const String _consentSubmitted = '''
{
  "data": {
    "consent_receipt": "7195fb8c",
    "status": "Approved"
  },
  "status": "success"
}
''';

const String _verified = '''
{
  "data": {
    "consent_request": "068pkeibfm",
    "lead_id": null,
    "status": "OTP Verified",
    "transaction_id": "C210AEC96CEA4AD29CDE659C4AEBDA49"
  },
  "message": "OTP verified successfully. Proceed to submit consent.",
  "status": "success"
}
''';
