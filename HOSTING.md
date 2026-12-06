# Granth Web — host kaise karein

Web login sirf Google se. Koi activity track nahi (analytics / usage / crash reports band).

Pehle GitHub repo **Settings → Secrets and variables → Actions** me ye secrets daalo:

- `FIREBASE_API_KEY`
- `FIREBASE_AUTH_DOMAIN` (jaise `granth-management.firebaseapp.com`)
- `FIREBASE_PROJECT_ID` (`granth-management`)
- `FIREBASE_STORAGE_BUCKET`
- `FIREBASE_MESSAGING_SENDER_ID`
- `FIREBASE_APP_ID`

Firebase console → Project settings → Your apps → Web app se ye values milengi. Koi secret chat ya file me mat likho.

## Option A — Firebase Hosting (seedha deploy)

1. Upar wale 6 secrets already add ho.
2. Ek aur secret: `FIREBASE_SERVICE_ACCOUNT` — Firebase console → Project settings → Service accounts → Generate new private key. Poori JSON is secret me paste karo.
3. `main` pe push (ya Actions me **Web** workflow ko Run) karo. Build ke baad hosting deploy ho jayega (project `granth-management`).
4. Jo domain mile (`*.web.app` / custom), use Firebase Auth → **Authorized domains** me add karo.
5. Backend Developer se bolo: Worker CORS me wahi domain allow ho, warna login ke baad API fail ho sakti hai.

## Option B — zip uthake kisi bhi static host pe

1. Actions run kholo, artifact `granth-web` download karo (ye `build/web` ka zip hai).
2. Is zip ko Netlify, Cloudflare Pages, ya Render Static pe upload karo (SPA / single-page app, fallback `index.html`).
3. Us domain ko bhi Firebase Auth → Authorized domains me add karo, aur Backend Developer se Worker CORS me allow karwao.

PDFs internet se in-app reader me khulte hain. Offline download / storage manager / Windows installer web pe nahi hain.
