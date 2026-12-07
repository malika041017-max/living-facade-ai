# LIVING FACADE AI — толық іске қосу нұсқаулығы

Бұл жинақ сайттың негізгі интерфейсін сақтайды және email + Telegram авторизациясын бір Supabase аккаунтына біріктіреді.

## 1. Файлдар

- `index.html` — сайт интерфейсі, 3D құралдары, AI бөлімдері және авторизация терезесі.
- `server.py` — Render HTTP сервері, OpenAI API және Telegram телефон растауы.
- `supabase-config.js` — браузерге арналған Supabase Project URL және publishable/anon key.
- `supabase-schema.sql` — жеке жобалар мен әрекеттер тарихы, иелік және телефон расталғанын тексеретін RLS саясаттары.
- `requirements.txt` — OpenAI Python SDK.
- `render.yaml` — Render сервис конфигурациясы.
- `blender_import.py` — сайттан жүктелген OBJ моделін Blender-ге импорттауға арналған көмекші скрипт.
- `.env.example` — Environment айнымалыларының үлгісі; нақты құпия кілттерді бұл файлға жазбаңыз.

## 2. GitHub-қа орналастыру

1. Render қолданатын дәл сол GitHub репозиторийін ашыңыз.
2. Репозиторийдің негізгі (root) папкасындағы `index.html`, `server.py`, `supabase-config.js`, `requirements.txt`, `render.yaml` файлдарын осы жинақтағы нұсқаларымен ауыстырыңыз.
3. `supabase-schema.sql` және осы README файлын да root папкаға қосыңыз.
4. Өзге сайт файлдарын (суреттер, CSS, JS, Blender файлдары) өшірмеңіз. Бұл жинақта болмаған файлдар қажет болуы мүмкін.
5. `blender_import.py` файлын да root папкада қалдырыңыз — сайттағы Blender скриптін жүктеу сілтемесі осы файлға бағытталған.
6. Commit changes жасаңыз.

## 3. Render баптауы

Render → Web Service → Settings:

- Runtime: Python 3
- Build Command: `pip install -r requirements.txt`
- Start Command: `python server.py`
- Health Check Path: `/api/health`

Render → Environment ішіне:

| Айнымалы | Мәні |
|---|---|
| `SUPABASE_URL` | `https://aykotxwvyykkqfeetmum.supabase.co` |
| `SUPABASE_ANON_KEY` | Supabase Dashboard → Project Settings → API Keys ішіндегі publishable key немесе legacy anon key |
| `SUPABASE_SERVICE_ROLE_KEY` | Supabase Dashboard → Project Settings → API Keys ішіндегі secret/service_role key |
| `TELEGRAM_BOT_TOKEN` | BotFather берген нақты бот токені |
| `TELEGRAM_BOT_USERNAME` | `LivingFacadeAI_bot` (боттың нақты username-і, @ белгісінсіз) |
| `OPENAI_API_KEY` | OpenAI API кілті |
| `OPENAI_MODEL` | API аккаунтыңызға қолжетімді модель; әдепкісі `gpt-5.5` |

**Құпия кілттерді GitHub-қа салмаңыз.** `SUPABASE_SERVICE_ROLE_KEY`, `TELEGRAM_BOT_TOKEN`, `OPENAI_API_KEY` тек Render Environment ішінде тұруы керек. `supabase-config.js` ішінде тек браузерге арналған publishable/anon key болады.

Telegram polling қолданылғандықтан Render-де бір ғана белсенді Web Service instance пайдаланыңыз. Бір ботқа басқа жерде `getUpdates` polling немесе webhook қатар қосылмауы керек. Егер ботта webhook бұрын орнатылған болса, Telegram `getUpdates` жұмыс істемеуі мүмкін; Bot API webhook-ін алып тастап, polling-ті бір серверде ғана қалдырыңыз.

## 4. Supabase SQL орнату

1. Supabase Dashboard → SQL Editor ашыңыз.
2. Осы репозиторийдегі `supabase-schema.sql` файлын толық көшіріп орындаңыз.
3. SQL қайта орындалса да кестелер мен саясаттар қайталанып бұзылмайтындай жазылған.
4. `user_projects` және `user_activity` кестелеріне RLS қосылады. Тек өз аккаунтының деректерін көре алады және тек Telegram арқылы телефон растаған қолданушыға рұқсат беріледі.

## 5. Supabase Email OTP баптауы

1. Authentication → Providers → Email қосулы болсын.
2. Email confirmation міндетті түрде қосулы болсын.
3. Authentication → Email Templates ішіндегі Confirm signup шаблонында 6 таңбалы кодтың `{{ .Token }}` мәні көрсетілсін. Пайдаланушыға растау сілтемесі емес, код жіберілетінін тексеріңіз.
4. Authentication → URL Configuration ішіне Render доменін Site URL және Redirect URLs ретінде енгізіңіз.
5. Supabase SMTP/email жеткізу шектеулерін тексеріңіз. Жобаның әдепкі тестілік пошта қызметінде жіберу лимиті болуы мүмкін; нақты қолдану үшін SMTP баптауы қажет болуы ықтимал.
6. Телефон/SMS provider қажет емес: телефонды Telegram contact арқылы тексереміз.

## 6. Қолданушының нақты тіркелу реті

1. Қолданушы сайтта email мен құпиясөз енгізеді.
2. Supabase сол email-ге 6 таңбалы код жібереді.
3. Код дұрыс енгізілсе, Supabase бір email аккаунтын ашады және сессия береді.
4. Қолданушы телефон нөмірін халықаралық форматта (`+77001234567`) енгізеді.
5. Сайт жеке растау сілтемесін Telegram ботқа ашады.
6. Қолданушы ботта `/start` басып, Telegram-ның «Телефон нөмірімді бөлісу» батырмасын басады.
7. Бот тек Telegram-ның өзі жіберген contact-ті қабылдайды; ол сайтта енгізілген нөмірмен дәл сәйкес болуы керек.
8. Бот 6 таңбалы код жібереді. Қолданушы оны сайтқа енгізеді.
9. Сервер Supabase Admin API арқылы **бұрыннан бар email аккаунтын** жаңартады. Жаңа/екінші аккаунт жасамайды. Телефон және Telegram растау белгісі сол `user_id`-ге сақталады.
10. Браузер Supabase сессиясын жаңартады. Осыдан кейін ғана жеке кабинет, AI және жобаларды сақтау ашылады.
11. Келесі жолы email + құпиясөзбен кіргенде, бұрын расталған аккаунт бірден ашылады.

## 7. Қауіпсіздік тексерістері

- AI сервер endpoint-і Supabase access token-ді сервер жағында тексереді және `app_metadata.phone_verified_via=telegram` талабын қояды.
- Telegram start, status және verify сұраулары access token арқылы нақты Supabase user ID-ге байланады.
- Telegram contact иесі мен ботқа `/start` жіберген Telegram аккаунты бір адам болуы керек.
- Telegram коды 10 минут жарамды, 5 қате әрекеттен кейін сұрау жойылады.
- Бір телефон нөмірі екінші аккаунтқа байланса, Supabase unique constraint арқылы бас тартады.
- Supabase RLS саясаттары да `auth.uid()` иелігін және JWT ішіндегі сервер бақылайтын `app_metadata` растауын тексереді. Тек интерфейсте батырманы жасыруға сүйенбейді.
- Телефон расталғаннан кейін браузер `refreshSession()` шақырып, жаңа `app_metadata` claim бар JWT алады.

## 8. Deploy-тен кейінгі сынақ

1. `https://СЕНІҢ-ДОМЕНІҢ/api/health` ашыңыз. `ok: true` болуы керек.
2. `auth_configured`, `telegram_configured`, `ai_configured` мәндері тиісті Environment Variables дұрыс болғанда `true` болуы керек.
3. Жаңа email арқылы тіркеліп, 6 таңбалы email кодын тексеріңіз.
4. Telegram ботта өз contact-іңізді бөлісіп, Telegram кодын енгізіңіз.
5. Жеке кабинет ашылғанын және тест жобасын сақтағанын тексеріңіз.
6. Шығып, сол email + құпиясөзбен қайта кіріңіз. Телефонды қайта растауды сұрамауы керек.
7. Екінші тест аккаунт ашып, бірінші аккаунттың жобалары көрінбейтінін тексеріңіз.
8. Телефон расталмаған аккаунтпен `/api/ai/recommendation` сұрауын және Supabase кестелерін тексеріңіз: сервер 401, ал RLS дерекқорда рұқсат бермеуі керек.

## 9. Шектеулер мен маңызды ескертулер

- Telegram растау сұраулары сервер жадысында 10 минут сақталады. Render сервері қайта іске қосылса, дәл сол сәттегі растауды сайттан қайта бастау керек; email аккаунты жойылмайды.
- Telegram polling бір белсенді сервер процесіне арналған. Қосымша instance қоспаңыз.
- Email жеткізілуі Supabase SMTP баптауына тәуелді.
- OpenAI функциялары API кілті, модельге қолжетімділік және API billing дұрыс болғанда ғана істейді.
- Бұл файлдар синтаксистік және жергілікті HTTP тексерістерден өтеді. Нақты Supabase, Telegram және OpenAI қызметтеріне қосылып толық end-to-end тест жасау үшін Render Environment және сыртқы аккаунттарға рұқсат қажет.
