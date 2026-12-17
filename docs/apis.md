# APIs used in the app

Hosts can be overridden at build time.

| Host | Dart define | Default |
|---|---|---|
| Gateway | `API_BASE_URL` | `https://a2c-develop-gateway.oanstaging.com` |
| Consent | `CONSENT_API_BASE_URL` | `https://a2c-development.oanstaging.com` |
| Grievance | `GRIEVANCE_API_BASE_URL` | `https://grievance-dev.oanstaging.com` |

Calls go through `ApiClient` unless noted. JSON requests send `accept: application/json` and `content-type: application/json`.

Signed-in calls send `Authorization: Bearer` when a token is stored. Consent and grievance hosts also send the portal `Cookie` (`auth_token`, `refresh_token`, `session_remember`, `session_activity`) when a website session was saved. The gateway catalog call does not send that portal cookie.

## Auth

### Register

`POST {gateway}/v1/auth/register`

No auth.

```json
{
  "email": "",
  "password": "",
  "full_name": "",
  "phone_number": "",
  "role": "farmer"
}
```

### Login

`POST {gateway}/v1/auth/login`

No auth.

```json
{ "usr": "", "pwd": "" }
```

### Portal login

`POST {consent}/api/auth/login`

No auth. The response `Set-Cookie` supplies `auth_token`.

```json
{ "usr": "", "pwd": "", "rememberMe": true }
```

### Refresh session

`POST {consent}/api/auth/refresh`

Used before consent, profile, password, and grievance calls. No body.

## Profile

### Profile

`GET {consent}/api/proxy/v1/me/profile`

### Dashboard

`GET {consent}/api/proxy/v1/me/dashboard`

Mapped fields include `farmer_id`, `farmland_size_hectares`, `source_of_income`, `first_name`, `last_name`, `kebele`, `woreda`, and `region`.

### Change password

`PATCH {consent}/api/proxy/v1/me/password`

```json
{ "current_password": "", "new_password": "" }
```

Confirm password is checked only on the phone.

## Credit and consent

### Loan catalog

Tried in this order:

1. `GET {consent}/api/proxy/v1/catalog/products?limit=100`
2. If that is not OK or returns no products: `GET {gateway}/v1/catalog/products?limit=20&start=0`

The gateway call uses the bearer token only.

### Find farmer

`GET {consent}/api/proxy/v1/consent/farmers?fayda_id={faydaId}`

A match requires `data.farmer.name`.

### Send OTP

`POST {consent}/api/proxy/v1/consent/otp`

```json
{ "fayda_id": "" }
```

Success requires `data.consent_request`.

### Verify OTP

`POST {consent}/api/proxy/v1/consent/otp/verify`

```json
{ "consent_request": "", "otp_code": "" }
```

Success is HTTP OK and `data.status` containing `verified`.

### Consent reasons

`GET {consent}/api/proxy/v1/consent/reasons`

### Allowed fields

`GET {consent}/api/proxy/v1/consent/allowed-fields`

### Submit consent

`POST {consent}/api/proxy/v1/consent/requests`

```json
{
  "consent_request": "",
  "consent_type": "specific",
  "consent_reason_id": 1,
  "validity_months": 12,
  "consent_form_filename": "",
  "consent_form_base64": "",
  "allowed_data_field_ids": [2]
}
```

`consent_type` is `specific` or `baseline`. Duration ids `month1`, `month2`, `month6`, and `year1` map to 1, 2, 6, and 12 months. Success is `data.status` containing `approv`, or a `consent_receipt`.

### Loan metadata

`GET {consent}/api/proxy/v1/loan-applications/metadata`

### Create application

`POST {consent}/api/proxy/v1/applications`

```json
{
  "loan_product": "",
  "requested_amount": 0,
  "loan_reason": ""
}
```

The id is read from `data.application_id`.

### Submit application

`POST {consent}/api/proxy/v1/applications/{applicationId}/submit`

Body is `{}`.

### List applications

`GET {consent}/api/proxy/v1/applications?page=1&page_size=100`

### Application detail

`GET {consent}/api/proxy/v1/applications/{applicationId}`

## Grievances

Grievance calls use the grievance host. Session refresh still uses the consent host.

### Administrative areas

`GET {grievance}/api/proxy/api/v1/administrative-areas?level_name={level}&limit=200`

`parent` is added for a child level.

| Step | `level_name` | `parent` |
|---|---|---|
| Region | `Region` | none |
| Zone | `Zone` | region id |
| Woreda | `Woreda` | zone id |
| Kebele | `Kebele` | woreda id |

Rows come from `data.areas` (`area_id`, `area_name`).

### Service providers

`GET {grievance}/api/proxy/api/v1/service-providers?page_size=20`

Names are read from `data.items` (`name`, `provider_name`, `branch_name`, or `title`).

### Submit grievance

`POST {grievance}/api/proxy/api/v1/grievances`

```json
{
  "client_submission_uuid": "",
  "submitter_name": "",
  "submitter_type": "",
  "submission_channel": "",
  "contact_mobile": "",
  "contact_email": "",
  "fayda_id": "",
  "service_category": "",
  "grievance_type_name": "",
  "description": "",
  "desired_outcome": "",
  "service_provider": "",
  "administrative_area": "",
  "location": "",
  "is_anonymous": false,
  "allow_contact": true,
  "consent_to_share": false
}
```

Empty optional fields are omitted. `administrative_area` is the most specific id that contains `-`: kebele, otherwise woreda, zone, or region. Success uses `data.ticket_number`.

### List grievances

`GET {grievance}/api/proxy/api/v1/grievances?page={page}&page_size=10`

The app follows `pagination.has_next`, up to 20 pages. Rows are `data.items`.

### Track grievance

`GET {grievance}/api/proxy/api/v1/grievances?page=1&page_size=10&search={reference}`

An exact ticket match is preferred. Otherwise the first item is used.

## Notifications

All three use the gateway.

### List

`GET {gateway}/v1/notifications?read_status=all&limit=20&start=0`

Rows are `data.notifications`.

### Mark read

`PATCH {gateway}/v1/notifications/read`

```json
{ "notification_ids": [""] }
```

### Delete all

`DELETE {gateway}/v1/notifications`

## FAQ chat

`POST {gateway}/api/chat`

```json
{ "message": "", "language": "en" }
```

The answer is read from `answer`, `response`, `reply`, `content`, `text`, or `message`. Offline, the last saved answer is shown.

## Weather

`GET https://api.open-meteo.com/v1/forecast`

Not an OAN API. No auth. Results are cached on the phone for 60 minutes.

Query:

| Name | Value |
|---|---|
| `latitude` | city latitude |
| `longitude` | city longitude |
| `current` | `temperature_2m,relative_humidity_2m,weather_code` |
| `hourly` | `temperature_2m,weather_code` |
| `daily` | `weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max` |
| `timezone` | `Africa/Addis_Ababa` |
| `forecast_days` | `7` |

## Library

`POST https://www.youtube.com/youtubei/v1/browse?prettyPrint=false&key={webClientKey}`

Public videos for the Ministry of Agriculture Ethiopia channel. The web client key is in `lib/features/library/data/youtube_catalog.dart`. Playback uses `https://www.youtube-nocookie.com/embed/{videoId}`. Thumbnails use `https://i.ytimg.com/vi/{videoId}/hqdefault.jpg`.

## Offline sync

`POST {SYNC_ENDPOINT}`

Set with `--dart-define=SYNC_ENDPOINT=...`. When the define is empty, the call is skipped.

```json
{
  "operations": [
    {
      "entityType": "",
      "entityId": "",
      "action": "",
      "payload": {},
      "revision": 0
    }
  ]
}
```

This call does not send the farmer bearer token.
