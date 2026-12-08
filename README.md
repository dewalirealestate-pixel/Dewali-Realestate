# Dewali Real Estate – وێبسایت (Vercel + Supabase)

## ناڤەڕۆکا پاکێتێ
- `index.html`  : سیستەم
- `config.js`   : **Project URL** ێ Supabase تێدا بنڤیسە (KEY ئامادەیە)
- `supabase.sql`: داتابەیس، پاراستن و گرێدانا خشتەیێن تە (properties و contracts)
- `manifest.webmanifest`, `sw.js`, `icon-*.png`: دانانا وەک بەرنامە
- `vercel.json` : ڕێکخستنێن ئاسایش

## داتا ل کوو دهێت هەلگرتن؟
| داتا | خشتە ل Supabase |
|---|---|
| مولک (ئەرد، خانی، شقە...) | **properties** (title, type, price, area, city, status, image_url ب هەمان داتا هاتینە پڕکرن؛ زانیارییێن زێدە وەک نهوم، ئاراستە، خودان، تێبینی ل ستوونا `extra`) |
| گرێبەست | **contracts** (buyer_name, seller_name, agreed_price هاتینە پڕکرن؛ هەمی فۆرما گرێبەستێ ل `app_data`). `contract_pdf_url` ناهێتە دەستکاریکرن |
| کەس، مامەلە، داخازی، زبلدان، ڕێکخستن | **records** (خشتەیەکا نوی) |
| ڤیدیۆ | Storage ← bucket **media** (تایبەت) |

## ١) Supabase
1. **Project Settings ← API ← Project URL** کۆپی بکە. ئەو وەک `https://abcdefgh.supabase.co` ە (ئەو **نە** `https://supabase.co`) و د `config.js` دا بنڤیسە. KEY یێ **publishable** ل config.js ئامادەیە. **secret / service_role** KEY هەرگیز نەنڤیسە.
2. **Authentication ← Users ← Add user ← Create new user**: ئیمەیل و پاسوۆردەکا بهێز، و **Auto Confirm User** نیشان بدە.
3. **Authentication ← Sign In / Providers**: **Allow new users to sign up** بکوژێنە (OFF).
4. **SQL Editor ← New query**: ناڤەڕۆکا `supabase.sql` کۆپی بکە ← **Run**.
   - ئەو ستوونێن نوی (user_id, app_id, extra, updated_at ل properties؛ user_id, app_id, app_data, updated_at ل contracts) زێدە دکەت و ستوونێن تە وەک خۆ دهێلیت.
   - ئەگەر ئەو ڕیزێن د خشتەیان دا هەنە، ب ئەکاونتێ تە ڤە دهێنە گرێدان.
   - **ڕاستڤەکرنا گرنگ**: ل دووماهیا فایلا SQL ڕێنیشاندانەک هەیە بۆ پشکنینا **سیاسەتێن کەڤن (policies)**. ئەگەر سیاسەتەکا کەڤن ل **anon** ڕێ بدەت، داتا دشێت **گشتی** بیت. پێشی بزانە و ئەگەر هەبوو بسڕە.
5. دڵنیا بە کو ستوونا `id` ل هەر دوو خشتەیان **بەهایەکێ ب خۆڕسک** (default) هەیە (uuid یان identity). ئەگەر نە، ل Table Editor ← ستوونا id ← Default value دانە.

## ٢) Vercel (دانانا وێبسایتی)
1. github.com: Repository یێ **Private** دروست بکە ← **uploading an existing file**: هەمی فایلێن **ل ناڤ** dewali-website بکێشە ناڤ ← **Commit changes**.
2. vercel.com ← **Continue with GitHub** ← Add New → Project ← Repository ێ خۆ **Import** ← **Deploy** (Framework: Other).
3. لینکەکێ وەک `dewali-xxxx.vercel.app` دێ بدەتە تە.
4. ئاگەهداری: پلانا **Hobby** یا Vercel تەنێ بۆ بەکارئینانا شەخسی یا نەبازرگانی یە. بۆ کۆمپانیایێ پلانا **Pro** دڤێت.

## ٣) ڤەکرنا یەکەم
1. لینکێ ڤەکە ← ب ئیمەیل و پاسوۆردێ Supabase چۆ ژوور ← ژمارەکا نهێنی (PIN) دانە.
2. داتایێن کەڤن: **«هێنانا داتا»** (مولک، کەس، مامەلە...)؛ و گرێبەست: بەشێ گرێبەست ← ئەرشیڤ ← **Import**.
3. وەک بەرنامە: Chrome/Edge ⋮ ← **Install**.

## ئاگەهداری
- پلانا Free یا Supabase: پشتی **٧ ڕۆژان** بێ بەکارئینان، پرۆژە **دوەستیت**؛ ب یەک کلیک ل داشبۆردێ ڤەدکەی.
- ئەگەر تو ڕیزەکێ ل ناڤ خشتەیێ ب دەستی (ل Supabase) دەستکاری بکەی، **سیستەم ئەڤ دەستکاریێ نابینیت** بۆ ڕیزێن ب سیستەمی هاتینە دروستکرن؛ ئەو ب ناڤەڕۆکا `extra` / `app_data` ڤە دهێن. بۆ گوهۆڕینێن ب دەستی ل Supabase پشتەڤانیا تەواو نینە.
- پاشەکەفتا داتایێ هەر چەند هەفتیان ب «پاشەکەفتکرنا داتا» بکە. ڤیدیۆ ل ناڤ فایلی ناچن.
