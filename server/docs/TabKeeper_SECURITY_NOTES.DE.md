# SECURITY_NOTES.md – TabKeeper API Server

Dieses Dokument fasst die sicherheitsrelevanten Aspekte und Empfehlungen für den Betrieb und die Weiterentwicklung des TabKeeper API Servers zusammen.

---

## 🔐 Authentifizierung

- **Verfahren**: Token-basiert (JWT) oder Sessions (Entscheidung vor Implementierung finalisieren)
- **JWT**:
  - Sicherer, zufälliger `JWT_SECRET` (mind. 32 Zeichen, `.env`)
  - Ablaufzeit (`JWT_EXPIRATION`) begrenzen (z. B. 1 Stunde)
  - Tokens niemals im Klartext speichern
- **Passwörter**:
  - Speicherung mit `password_hash()` (Algorithmus: `PASSWORD_DEFAULT`)
  - Validierung mit `password_verify()`
  - Kein Klartext-Logging von Passwörtern

---

## 🛡 Zugriffskontrolle

- Rollenbasiert gemäß Anforderungsdokument:
  - `user`: Zugriff nur auf eigene Projekte und Links
  - `admin`: Zugriff auf alle Ressourcen
- Zugriffskontrolle in **Middleware** implementieren, nicht nur in Controllern
- Immer Benutzer-ID aus Token validieren

---

## 🧹 Eingabevalidierung

- Serverseitige Validierung aller Eingaben, auch wenn Client validiert
- Spezielle Regeln (aus Anforderungsdokument & Datenbankdokument):
  - URL muss eindeutig sein (`links.url` UNIQUE)
  - Warnung oder Block bei Teil-Übereinstimmungen
  - Pflichtfelder: `title`, `description`
- Prepared Statements (PDO) zur Vermeidung von SQL-Injection

---

## 🌐 CORS & CSRF

- CORS restriktiv konfigurieren (`CORS_ALLOWED_ORIGINS` nicht `*` in Produktion)
- Nur benötigte Methoden (`GET,POST,OPTIONS`) und Header zulassen
- CSRF-Schutz für nicht-REST-konforme Clients (optional für später)

---

## 🧾 Logging

- Einsatz von Monolog oder eigener Logger-Klasse
- Log-Level steuerbar über `.env`
- Keine sensiblen Daten (Passwörter, Tokens, personenbezogene Daten) ins Log schreiben
- Separate Logs für sicherheitsrelevante Ereignisse möglich (z. B. fehlgeschlagene Logins)

---

## 📦 Datenbank

- Separate Datenbankbenutzer für API (nur benötigte Rechte)
- Keine Verwendung des Root-DB-Users
- Zugriff auf Views für Lesefunktionen (`view_users`, `view_projects`, `view_links`)
- Schreiboperationen auf Basistabellen mit History-Nachverfolgung (`*_history`)

---

## 🛠 Deployment & Umgebung

- `.env`-Datei niemals ins Repository committen
- In Produktion:
  - `APP_DEBUG=false`
  - HTTPS erzwingen (Redirect von HTTP auf HTTPS)
- Regelmäßige Sicherheitsupdates für PHP, Webserver, Datenbank

---

## 🧪 Sicherheitstests

- Penetrationstests auf API-Endpunkte durchführen
- Regelmäßige Überprüfung von Abhängigkeiten (`composer audit`)
- Tests für Rollen- und Berechtigungslogik (siehe `TESTING.md`)

---

## 📌 Siehe auch

- `docs/DEVELOPER_GUIDE.md`
- `docs/INSTALLATION.md`
- `docs/CONFIGURATION.md`
- `docs/TESTING.md`
- `docs/ROUTES.md`
- `docs/API_DOKUMENTATION.md`
