# LIVING FACADE AI — Accounts, Private Workspace, AI, Render

## Жаңа мүмкіндіктер
- Supabase Auth: email + password және телефон + password тіркелу/кіру.
- Телефон тіркелгенде SMS растау коды (Supabase SMS provider бапталса).
- Әр пайдаланушыға жеке жобалар тізімі.
- Жоба параметрлерін және AI чат тарихын сақтау.
- PostgreSQL Row Level Security (RLS): әр пайдаланушы тек өзінің деректерін оқиды.
- AI endpoint-і Supabase Auth access token арқылы қорғалған.
- Бұрынғы Three.js студиясы, климаттық талдау және Blender OBJ экспорты сақталған.

## 1. Supabase жобасын жасау
1. Supabase Dashboard-та жаңа жоба ашыңыз.
2. Project Settings → API (немесе Data API / API Keys) бөлімінен:
   - Project URL
   - Publishable key (немесе legacy anon key)
   мәндерін алыңыз.
3. Репозиторийдегі `supabase-config.js` файлына осы екі PUBLIC мәнді енгізіңіз.
   **service_role / secret key ешқашан браузерге, HTML-ге немесе GitHub-қа салынбайды.**
4. Supabase → SQL Editor ашып, `supabase_schema.sql` ішіндегі SQL кодты толық орындаңыз.
5. Authentication → Sign In / Providers бөлімінде Email қосулы екенін тексеріңіз.
6. Site URL және Redirect URLs ішіне Render доменін қосыңыз:
   `https://living-facade-ai.onrender.com/**`
   Email confirmation қосулы болса, SMTP/email confirmation баптаңыз.

## 2. Телефон арқылы кіру
Телефон + password тіркелу Supabase Phone provider мен SMS жеткізушісін қажет етеді.
1. Authentication → Sign In / Providers → Phone қосыңыз.
2. Supabase қолдайтын SMS провайдерін (мысалы, Twilio немесе Vonage) ересек адамның көмегімен баптаңыз.
3. SMS шығынын, rate limits және CAPTCHA шектеулерін орнатыңыз.
Телефон нөмірі жеке дерек болғандықтан, тек нақты келісіммен жинаңыз. SMS провайдері бапталмаса, email/password арқылы кіруді пайдаланыңыз.

## 3. Render Environment Variables
Render → living-facade-ai → Environment бөлімінде:
- `OPENAI_API_KEY` = OpenAI құпия API кілті
- `OPENAI_MODEL` = аккаунтыңызда қолжетімді модель атауы (мысалы `gpt-5.5`)
- `SUPABASE_URL` = Supabase Project URL
- `SUPABASE_ANON_KEY` = Supabase publishable/anon key

Supabase anon/publishable key браузерге берілуі мүмкін, бірақ тек RLS саясаттары қосылғанда. `service_role` кілтін ешқашан қолданбаңыз.

## 4. GitHub және Render жариялау
Алдымен GitHub репозиторийінің backup/көшірмесін жасаңыз.
Осы пакеттен репозиторий түбіріне мына файлдарды жүктеңіз:
- `index.html`
- `server.py`
- `requirements.txt`
- `supabase-config.js`
- `supabase_schema.sql` (SQL Editor-ге арналған; веб-серверге міндетті емес)
- `blender_import.py`

Render Web Service → Settings:
- Build Command: `pip install -r requirements.txt`
- Start Command: `python server.py`

GitHub `main` тармағына commit жасаған соң Auto-Deploy іске қосылады. Егер Auto-Deploy өшірулі болса, Render → Manual Deploy → Deploy latest commit таңдаңыз.

## 5. Тексеру
1. `https://living-facade-ai.onrender.com/api/health` ашыңыз.
2. JSON ішінде `auth_configured: true` және `ai_configured: true` болуы керек.
3. Сайтта тіркеліп, email-ді растаңыз немесе SMS кодын енгізіңіз.
4. 3D студияда параметрлерді өзгертіп, «Жобаны сақтау» батырмасын басыңыз.
5. Аккаунттан шығып, қайта кіріп, сақталған жобаның тізімде барын тексеріңіз.
6. AI-ға сұрақ қойып, әрекеттер тарихында жазылғанын тексеріңіз.

## Қауіпсіздік
- Парольдерді өз серверіңіздің дерекқорында сақтамаңыз. Supabase Auth оларды қауіпсіз басқарады.
- `supabase-config.js` ішіне тек Project URL және publishable/anon key қойылады.
- `service_role` кілтін браузерге/репозиторийге ешқашан қоймаңыз.
- Әр кестеде RLS қосылған; SQL саясаттары user_id = auth.uid() шартын қолданады.
- AI endpoint access token-ді Supabase Auth арқылы тексереді.
- Телефон/SMS және API шығындары болуы мүмкін. Ересек адамның көмегімен баптап, лимиттер қойыңыз.
- Жоба тарихында пайдаланушы өзі енгізген ақпарат сақталады. Құпия немесе қажетсіз жеке деректерді енгізбеңіз.

## Шектеулер
- Supabase жобасын, URL және publishable key мәндерін иесі өзі жасауы керек; бұл архивке енгізілмеген.
- Телефон SMS кіруі SMS провайдері қосылғаннан кейін ғана жұмыс істейді.
- Нақты жарияланған сайтта жұмыс істейтінін Deploy және end-to-end тестілеуден кейін ғана растауға болады.
