# Al-Madina Electroplating - Workshop Manager

Installable web app (works offline) with login, Admin and Staff roles, and an online database (Firebase, free plan).

Files
- `index.html` - the whole app
- `sw.js`, `manifest.webmanifest`, `icons/` - install and offline support
- `vendor/` - Firebase libraries (kept local so the app opens offline)
- `firestore.rules` - database security rules (paste into Firebase console, Firestore, Rules, Publish)

The first account that signs up becomes Admin. Everyone else signs up and waits for the Admin to approve them as Staff or Admin.
