# إشعارات المكالمات الواردة للدكتور: المطلوب من الباك اند

## الهدف

الدكتور يرن عنده الموبايل لما مريض يتصل، **والتطبيق مفتوح أو في الخلفية أو مقفول** (زي واتساب).

حاليًا التطبيق بيعرف بالمكالمة من SignalR (`/hubs/calls`) و`GET /api/calls`، وده بيشتغل والتطبيق مفتوح بس.

## الشكل المطلوب

1. المريض يعمل `POST /api/calls`.
2. الباك اند يبعت إشعار لكل أجهزة الدكتور المسجلة.
3. التطبيق يعرض شاشة رنين.
4. الدكتور يقبل أو يرفض بنفس الـ APIs الحالية (`accept` / `reject`)، ومكالمة Zego تبدأ زي دلوقتي.

مفيش تغيير مطلوب في الـ Calls API الحالي ولا في أحداث SignalR.

---

## 1. تسجيل توكن الجهاز (شكل مقترح)

تسجيل بعد الـ login، وكل ما التوكن يتغير:

```http
POST /api/devices
Authorization: Bearer <doctor_access_token>
Content-Type: application/json
```

```json
{
  "token": "<device_token>",
  "platform": "Android",
  "tokenType": "Fcm"
}
```

| الحقل | القيم |
|---|---|
| `platform` | `Android` أو `iOS` |
| `tokenType` | `Fcm` أو `ApnsVoip` |

مسح عند الـ logout:

```http
DELETE /api/devices
Authorization: Bearer <doctor_access_token>
Content-Type: application/json
```

```json
{
  "token": "<device_token>"
}
```

- التوكن الواحد يبقى مربوط بيوزر واحد بس. لو اتسجل ليوزر تاني، يتنقل له.
- الدكتور ممكن يكون عنده أكتر من جهاز.

---

## 2. أندرويد: مكالمة واردة (FCM HTTP v1)

```http
POST https://fcm.googleapis.com/v1/projects/<project-id>/messages:send
Authorization: Bearer <google_oauth_access_token>
Content-Type: application/json
```

```json
{
  "message": {
    "token": "<doctor_fcm_token>",
    "android": {
      "priority": "HIGH",
      "ttl": "60s"
    },
    "data": {
      "type": "IncomingCall",
      "callId": "3f9a1c2e-7b4d-4e8a-9c11-5d2f8a6b0e47",
      "doctorId": "e1a0d101-6f7a-4890-b123-456789abe101",
      "patientName": "محمد أحمد",
      "callType": "Video",
      "createdAt": "2026-11-26T10:30:00Z",
      "expiresAt": "2026-11-26T10:31:00Z"
    }
  }
}
```

## 3. أندرويد: إيقاف الرنين

يتبعت لما المكالمة تتلغى:

```json
{
  "message": {
    "token": "<doctor_fcm_token>",
    "android": {
      "priority": "HIGH",
      "ttl": "60s"
    },
    "data": {
      "type": "CallCancelled",
      "callId": "3f9a1c2e-7b4d-4e8a-9c11-5d2f8a6b0e47"
    }
  }
}
```

ولما تبقى Missed، نفس الشكل مع `"type": "CallMissed"`.

---

## 4. iOS: مكالمة واردة (APNs VoIP)

بيتبعت على APNs مباشرة، مش عن طريق FCM.

```http
POST https://api.push.apple.com/3/device/<doctor_voip_token>
authorization: bearer <apns_jwt_signed_with_p8>
apns-topic: <ios_bundle_id>.voip
apns-push-type: voip
apns-priority: 10
apns-expiration: <unix_timestamp_now_plus_60s>
```

```json
{
  "aps": {},
  "type": "IncomingCall",
  "callId": "3f9a1c2e-7b4d-4e8a-9c11-5d2f8a6b0e47",
  "doctorId": "e1a0d101-6f7a-4890-b123-456789abe101",
  "patientName": "محمد أحمد",
  "callType": "Video",
  "createdAt": "2026-11-26T10:30:00Z",
  "expiresAt": "2026-11-26T10:31:00Z"
}
```

- نسخ التطوير المتسطبة من Xcode بتستخدم `api.sandbox.push.apple.com`.

---

## 5. قواعد مهمة

1. **ممنوع** إضافة `notification` في رسالة FCM. لو اتضافت، التطبيق المقفول هيعرض إشعار عادي ومش هيرن.
2. كل القيم جوه `data` في FCM لازم تكون **string**.
3. `callId` و`doctorId` هما نفس القيم المستخدمة في الـ Calls API. القيم اللي في الأمثلة للتوضيح.
4. الإشعار يتبعت بعد نجاح `POST /api/calls` مباشرة.
5. لو الدكتور قبل أو رفض من جهاز، يتبعت `CallCancelled` لباقي أجهزته على أندرويد.
6. على iOS **ماتبعتوش** `CallCancelled` أو `CallMissed` كـ VoIP push، لأن iOS بيلزم التطبيق يعرض مكالمة مع كل VoIP push. التطبيق هيعرف الإلغاء من SignalR أو `GET /api/calls/{id}`.
7. لو FCM رجع `UNREGISTERED` أو APNs رجع `410`، التوكن يتمسح.
8. فشل إرسال الإشعار **مايفشلش** إنشاء المكالمة.

---

## 6. إعدادات هتتسلم لكم

بتتبعت بشكل خاص، وتتحفظ في إعدادات السيرفر السرية، مش في الـ repo:

| المنصة | المطلوب |
|---|---|
| أندرويد | `project-id` و Service Account Key من Firebase |
| iOS | مفتاح APNs (`.p8`) و`Key ID` و`Team ID`. الـ bundle id في development: `xyz.bs.apphealth.dev` |

هنبدأ بأندرويد، وبعده iOS.

---

## 7. محتاجين منكم رد

- [ ] موافقين على شكل `/api/devices`؟ ولو لأ، ابعتوا الشكل البديل.
- [ ] هل `expiresAt` هيتحسب على نفس مدة الـ Missed (حوالي 60 لـ 75 ثانية)؟
- [ ] إمتى أندرويد يبقى جاهز على الـ staging للتجربة؟
