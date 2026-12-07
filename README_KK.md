# LIVING FACADE AI — түзетілген жинақ

Бұл жинақ бастапқы `index.html` интерфейсін, Three.js студиясын және климаттық талдауын сақтайды. Серверге AI ұсыныстары мен AI құралдарына арналған endpoint қосылды. Телефонмен тіркелу және телефонмен кіру Telegram растау кодын талап етеді.

## Қалтада қалатын файлдар

- `index.html` — сайттың негізгі интерфейсі.
- `server.py` — Render сервері, OpenAI endpoint-тері, Telegram растауы және ауа райы API.
- `supabase-config.js` — браузерге арналған Supabase URL және publishable/anon key.
- `supabase_schema.sql` — жеке жобалар мен әрекеттер тарихы, RLS қауіпсіздігі.
- `requirements.txt` — Python тәуелділігі.
- `render.yaml` — Render Web Service конфигурациясы.
- `blender_import.py` — OBJ моделін Blender-ге импорттау көмекшісі.
- `.env.example` — айнымалылардың бос үлгісі; нақты кілттер жоқ.

## 1. Supabase

1. Supabase Dashboard → SQL Editor ашыңыз.
2. `supabase_schema.sql` ішіндегі кодты толық орындаңыз.
3. Authentication → Providers → Email қосулы болсын.
4. Email confirmations қосыңыз.
5. Confirm signup email шаблонында `{{ .Token }}` алты таңбалы код ретінде көрінетінін тексеріңіз.
6. Production email жеткізуі үшін SMTP баптаңыз.
7. Authentication → URL Configuration ішіне Render доменін Site URL және Redirect URLs ретінде қосыңыз.
8. Project Settings → API Keys ішінен publishable key немесе legacy anon key алыңыз.
9. Сол public key-ді `supabase-config.js` ішіндегі placeholder орнына қойыңыз. Бұл файлға service_role/secret key қоймаңыз.

## 2. Render Environment

Render → Web Service → Environment ішіне:

- `SUPABASE_URL` — Supabase Project URL.
- `SUPABASE_ANON_KEY` — publishable/anon key.
- `SUPABASE_SERVICE_ROLE_KEY` — Supabase secret/service_role key.
- `TELEGRAM_BOT_TOKEN` — BotFather токені.
- `TELEGRAM_BOT_USERNAME` — бот username, @ белгісінсіз.
- `OPENAI_API_KEY` — OpenAI API кілті.
- `OPENAI_MODEL` — API жобаңызда қолжетімді модель атауы.

Құпия кілттерді GitHub-қа салмаңыз. `SUPABASE_SERVICE_ROLE_KEY`, `TELEGRAM_BOT_TOKEN`, `OPENAI_API_KEY` тек Render Environment ішінде болуы керек.

## 3. Telegram

Telegram бот `getUpdates` polling қолданады. Render-де бір ғана белсенді Web Service instance ұстаңыз. Сол ботқа басқа серверде polling немесе webhook қатар қосылмауы керек. Бұрын webhook орнатылған болса, оны Bot API арқылы алып тастаңыз.

Телефон тіркелуі/кіруі: сайтта телефон + құпиясөз енгізіледі → Telegram ашылады → `/start` → Telegram-ның өз contact бөлісу батырмасы → бот жіберген 6 таңбалы кодты сайтқа енгізу → Supabase Auth арқылы кіру.

## 4. Email

Email тіркелуі: email + құпиясөз → поштаға 6 таңбалы код → кодты растау. Қайта кіру: email + құпиясөз.

## 5. GitHub-қа орналастыру

Алдымен репозиторийдің backup көшірмесін жасаңыз. Render қолданатын дәл сол репозиторийдің root қалтасына осы жинақтағы негізгі файлдарды орналастырыңыз. Ескі файлдарды backup жасамай өшірмеңіз. Төмендегі «Өшіруге болатын көшірмелер» бөлімін қараңыз.

Render Settings:
- Build Command: `pip install -r requirements.txt`
- Start Command: `python server.py`
- Health Check Path: `/api/health`

## 6. Deploy-тен кейінгі тексеру

`https://СІЗДІҢ-ДОМЕНІҢІЗ/api/health` ашыңыз. `ok`, `auth_configured`, `telegram_configured`, `ai_configured` мәндерін тексеріңіз. Барлығы тиісті кілттер Render Environment-те орнатылғанда ғана true болады.

Содан кейін email тіркелуін, email OTP, email login, Telegram телефон тіркелуін, телефон login, жеке жоба сақтау/жүктеу және AI құралдарын тексеріңіз.

## 7. Маңызды шектеулер

Бұл код жинағы түзетілді және жергілікті синтаксистік тексеруден өтеді. Бірақ нақты сыртқы қызметтерге толық end-to-end тест жүргізу үшін сіздің Supabase, Render, Telegram және OpenAI аккаунттарыңыздағы кілттер мен провайдер баптаулары қажет. Сондықтан Deploy және шынайы тест аяқталмайынша сайтты 100% live деп айтуға болмайды.
