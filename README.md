# اليوم مباشر — Elyoum Live (elyoum.live)

## خطوات النشر السريع على GitHub و Vercel:
1. فك ضغط ملف `elyoum-live-web.zip`.
2. أنشئ مستودعاً جديداً (New Repository) على **GitHub** باسم `elyoum-live`.
3. اضغط **uploading an existing file** واسحب جميع ملفات المجلد ثم اضغط **Commit changes**.
4. افتح **Vercel** واضغط **Add New Project** → اختر `elyoum-live` → اضغط **Deploy**.
5. من **Settings → Domains** في Vercel، أضف الدومين `elyoum.live` واربطه بسجلات DNS في **GoDaddy**.
6. لتفعيل قاعدة البيانات، نفّذ ملف `supabase_schema.sql` في **SQL Editor** داخل **Supabase**.

## تفعيل المزامنة الحية (بدل الأرقام التجريبية):

1. من **Supabase → Project Settings → API**، انسخ **Project URL** و **anon public key**.
2. الصقهم في `SUPABASE_URL` و `SUPABASE_ANON_KEY` في أول `<script>` بكل من `index.html` و `admin.html` (نفس القيمتين في الملفين).
3. من **Supabase → Authentication → Users → Add user**، أنشئ حساب مدير واحد ببريدك وكلمة مرور قوية — ده الحساب اللي هيدخل بيه `admin.html`.
4. ادخل على `admin.html`، سجّل دخولك، وحدّث الأسعار — هتتنشر فورًا على `elyoum.live` لكل الزوار.

## المزامنة التلقائية من مصادر مفتوحة (شغالة فعليًا):

أسعار الذهب والفضة والعملات في `market_prices` بقت بتتحدّث **تلقائيًا كل ساعة** من غير أي تدخل بشري، عن طريق:
- **Edge Function** اسمها `sync-market-prices` على مشروع Supabase، بتجيب:
  - سعر الذهب/الفضة العالمي محوّل لجنيه مصري من [xaus.com/api](https://xaus.com/api) (مجاني، من غير مفتاح API).
  - أسعار صرف اليورو والريال من [open.er-api.com](https://open.er-api.com) (مجاني، من غير مفتاح API)، محوّلة لجنيه مصري بنفس سعر الدولار اللي جاي من xaus.com.
  - بتحسب عيار 21 وعيار 18 وجنيه الذهب (٨ جرام عيار ٢١) من سعر عيار ٢٤، وبتحدّث نسبة التغيير والسباركلاين تلقائيًا كل مرة.
- **Cron Job** (`pg_cron` + `pg_net`) جوه قاعدة البيانات نفسها، بيشغّل الـ Edge Function دي كل ساعة (الدقيقة ٥ من كل ساعة) من غير أي سيرفر خارجي أو جهاز شغال عندك.

يعني مفيش حاجة مطلوبة منك هنا — شغالة لوحدها. لو حبيت تغيّر دورية التحديث، عدّل الجدول الزمني من **Supabase → Database → Cron Jobs**.

ملاحظات أمان:
- `anon key` آمن إنه يكون ظاهر في كود الموقع (ده طبيعي في أي مشروع Supabase) — الحماية الفعلية جايه من قواعد RLS في `supabase_schema.sql`، اللي بتمنع أي حد غير مسجّل دخول إنه يعدّل أي جدول.
- بدون تنفيذ الخطوة الجديدة في `supabase_schema.sql` (قسم "Admin write access")، الحفظ من `admin.html` هيفشل حتى بعد تسجيل الدخول — لازم تشغّل الملف كامل (أو القسم الجديد بس لو شغّلت القديم قبل كده).
- رابط `admin.html` بقى غير ظاهر في تذييل الموقع العام؛ شاركه بس مع اللي هيديروا المحتوى.
