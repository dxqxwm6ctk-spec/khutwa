# نشر خِطوة على Railway أو Heroku

المشروع جاهز للنشر على المنصتين. اختر واحدة؛ الخطوات لكل منهما أدناه.

## مكوّنات النظام

| المكوّن | المجلد / المستودع | ماذا يحتاج |
|---|---|---|
| **السيرفر (API)** | `backend/` | Postgres. الملفات المرفوعة تُحفظ في قاعدة البيانات، فلا يحتاج قرصاً دائماً |
| **لوحة الإدارة** | `khutwa-admin/` | موقع ثابت؛ يحتاج رابط السيرفر وقت البناء (`VITE_API_URL`) |
| **بوابة واتساب (OpenWA)** | مستودعك `dxqxwm6ctk-spec/OpenWA` | **قرص دائم** لحفظ جلسة واتساب (وإلا يلزم مسح QR بعد كل إعادة تشغيل) |
| **التطبيق (Flutter)** | `khutwa_physio/` | يُبنى برابط السيرفر: `--dart-define=API_URL=https://…` |

واتساب اختياري: بدونه تُرسل رموز الدخول عبر SMS (إن أُعدّ) وتبقى الإشعارات داخل التطبيق فقط.

## أيهما تختار؟

| | Railway | Heroku |
|---|---|---|
| OpenWA (واتساب) | ✅ يدعم الأقراص الدائمة (Volumes) | ⚠️ لا أقراص دائمة: تُفقد جلسة واتساب عند كل إعادة تشغيل (مرة يومياً على الأقل) |
| الإعداد | مشروع واحد فيه كل الخدمات | تطبيق لكل مكوّن |
| طريقة البناء | Docker (`Dockerfile` في كل مجلد) | Node buildpack (`Procfile` في كل مجلد) |

**التوصية:** Railway لكل شيء. إن اخترت Heroku للسيرفر واللوحة، شغّل OpenWA على Railway أو أي خادم فيه قرص دائم.

---

## الخيار 1: Railway

أنشئ مشروعاً جديداً على Railway، ثم أضف الخدمات التالية.

### 1. قاعدة البيانات
**New → Database → PostgreSQL.**

### 2. السيرفر (khutwa-api)
1. **New → GitHub Repo →** `dxqxwm6ctk-spec/khutwa`.
2. في **Settings**: اجعل **Root Directory** = `backend`. سيقرأ Railway الملف `backend/railway.json` ويبني بـ `Dockerfile`، وفحص الصحة على `/api/health`.
3. في **Variables**:

| المتغيّر | القيمة |
|---|---|
| `DATABASE_URL` | `${{Postgres.DATABASE_URL}}` |
| `JWT_SECRET` | نص عشوائي طويل (مثلاً ناتج `openssl rand -hex 32`) |
| `NODE_ENV` | `production` |
| `CORS_ORIGINS` | رابط لوحة الإدارة، مثل `https://khutwa-admin.up.railway.app` |
| `ADMIN_PHONE` | رقم أول مدير للوحة، مثل `0791234567` |
| `ADMIN_NAME` | اسمه |
| متغيرات واتساب | انظر قسم OpenWA أدناه |

4. **Settings → Networking → Generate Domain.** هذا رابط السيرفر.

عند كل نشر يطبّق السيرفر الـ migrations تلقائياً. في أول نشر يُنشئ مكتبة التمارين والمدير الأول فقط (لا بيانات تجريبية في الإنتاج). لبيئة تجريبية بحسابات وهمية: `SEED_DEMO=true`.

### 3. لوحة الإدارة (khutwa-admin)
1. **New → GitHub Repo →** نفس المستودع، و**Root Directory** = `khutwa-admin`.
2. **Variables:** `VITE_API_URL` = رابط السيرفر من الخطوة السابقة، بدون `/` في آخره.
3. **Generate Domain**، ثم ضع هذا الرابط في `CORS_ORIGINS` للسيرفر.

### 4. بوابة واتساب (OpenWA)
> **على Render:** البوابة معرّفة جاهزة في `render.yaml` باسم `khutwa-openwa`، وربط الجهاز محفوظ مشفّراً في قاعدة البيانات. المطلوب فقط: افتح رابطها، ادخل بـ `API_MASTER_KEY` (من Environment في الخدمة نفسها)، أنشئ جلسة اسمها `whatsapp` بالضبط، وامسح رمز QR. الخطوات التالية لـ Railway.

1. **New → GitHub Repo →** `dxqxwm6ctk-spec/OpenWA` (يُبنى بـ `Dockerfile` الخاص به).
2. **Settings → Volumes → Add Volume** مع Mount path = `/app/data`. هنا تُحفظ جلسة واتساب وقاعدة بيانات OpenWA.
3. **Variables:**

| المتغيّر | القيمة |
|---|---|
| `API_MASTER_KEY` | نص عشوائي 32 حرفاً أو أكثر |
| `DATABASE_TYPE` | `sqlite` |
| `ENGINE_TYPE` | `whatsapp-web.js` (أقل خطراً على الرقم، ذاكرة أكبر ~500MB) أو `baileys` (ذاكرة أقل) |
| `AUTO_START_SESSIONS` | `true` |

4. **Generate Domain**، ثم افتح الرابط (لوحة OpenWA) وادخل بـ `API_MASTER_KEY`.
5. أنشئ جلسة (Session)، وامسح رمز QR من واتساب على **رقم مخصّص للمنصة** (ليس رقماً شخصياً).
6. أنشئ مفتاح API بصلاحية **operator**.
7. في متغيرات **السيرفر** أضف:

| المتغيّر | القيمة |
|---|---|
| `WHATSAPP_PROVIDER` | `openwa` |
| `WHATSAPP_API_URL` | رابط OpenWA، مثل `https://openwa-production.up.railway.app` |
| `WHATSAPP_SESSION_ID` | معرّف الجلسة (UUID) من لوحة OpenWA |
| `WHATSAPP_API_KEY` | مفتاح الـ operator |

بعدها افتح لوحة خِطوة ← **الإعدادات ← واتساب (OpenWA)**: يجب أن تظهر الحالة "متصل" مع الرقم.

---

## الخيار 2: Heroku

المستودع فيه أكثر من مشروع، لذلك نستخدم buildpack يختار المجلد الصحيح (`APP_BASE`).
تحتاج [Heroku CLI](https://devcenter.heroku.com/articles/heroku-cli).

### 1. السيرفر

```bash
heroku create khutwa-api
heroku buildpacks:add -a khutwa-api https://github.com/lstoll/heroku-buildpack-monorepo
heroku buildpacks:add -a khutwa-api heroku/nodejs
heroku addons:create heroku-postgresql:essential-0 -a khutwa-api

heroku config:set -a khutwa-api \
  APP_BASE=backend \
  NODE_ENV=production \
  JWT_SECRET="$(openssl rand -hex 32)" \
  ADMIN_PHONE=0791234567 \
  ADMIN_NAME="اسم المدير" \
  CORS_ORIGINS=https://khutwa-admin.herokuapp.com
```

`DATABASE_URL` يُضاف تلقائياً مع قاعدة البيانات. الـ `Procfile` في `backend/` يشغّل الـ migrations والـ seed في مرحلة `release` قبل كل إطلاق.

### 2. لوحة الإدارة

```bash
heroku create khutwa-admin
heroku buildpacks:add -a khutwa-admin https://github.com/lstoll/heroku-buildpack-monorepo
heroku buildpacks:add -a khutwa-admin heroku/nodejs
heroku config:set -a khutwa-admin \
  APP_BASE=khutwa-admin \
  VITE_API_URL=https://khutwa-api.herokuapp.com
```

(استبدل الروابط بالروابط الفعلية التي يعطيك إياها Heroku، وحدّث `CORS_ORIGINS` للسيرفر بها.)

### 3. النشر

من مجلد المستودع على جهازك:

```bash
heroku git:remote -a khutwa-api -r heroku-api
heroku git:remote -a khutwa-admin -r heroku-admin
git push heroku-api claude/new-session-w2nnrs:main
git push heroku-admin claude/new-session-w2nnrs:main
```

(بعد دمج الفرع في `main` استخدم `git push heroku-api main:main`.)

أو من لوحة Heroku: **Deploy → GitHub** لكل تطبيق، واختر الفرع.

### 4. واتساب مع Heroku
شغّل OpenWA على Railway كما في الخطوة 4 من الخيار الأول، ثم أضف متغيرات `WHATSAPP_*` نفسها إلى `khutwa-api` بـ `heroku config:set`.

---

## التطبيق (Flutter)

بعد نشر السيرفر، ابنِ التطبيق برابطه:

```bash
cd khutwa_physio
flutter build apk --release --dart-define=API_URL=https://<رابط-السيرفر>
flutter build ipa --release --dart-define=API_URL=https://<رابط-السيرفر>
```

## فحص بعد النشر

1. `https://<رابط-السيرفر>/api/health` يعيد `{"ok":true}`.
2. افتح لوحة الإدارة وادخل برقم `ADMIN_PHONE`: يصلك الرمز على واتساب (أو SMS).
3. في **الإعدادات** اضبط الأسعار، ومدة الحجز، ومهلة العمولة، والمناطق.

## متغيرات السيرفر كاملة

| المتغيّر | إلزامي | الوصف |
|---|---|---|
| `DATABASE_URL` | نعم | Postgres |
| `JWT_SECRET` | نعم | يرفض السيرفر الإقلاع في الإنتاج بدونه |
| `CORS_ORIGINS` | نعم | روابط الواجهات المسموح لها (مفصولة بفواصل) |
| `NODE_ENV` | نعم | `production` |
| `ADMIN_PHONE`, `ADMIN_NAME` | أول نشر | المدير الأول |
| `SEED_DEMO` | لا | `true` لبيانات تجريبية (بيئة staging فقط) |
| `WHATSAPP_PROVIDER`, `WHATSAPP_API_URL`, `WHATSAPP_SESSION_ID`, `WHATSAPP_API_KEY` | لا | بوابة OpenWA |
| `WHATSAPP_BASE_PATH` | لا | الافتراضي `/api` (كما في OpenWA) |
| `SMS_PROVIDER`, `SMS_API_URL`, `SMS_API_KEY` | لا | بديل لرموز الدخول |
| `PORT` | لا | تضبطه المنصة تلقائياً |
