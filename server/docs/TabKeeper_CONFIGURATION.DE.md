# Konfiguration – TabKeeper API Server

Dieses Dokument beschreibt alle konfigurierbaren Parameter des TabKeeper API Servers und deren Verwendung.

---

## 📄 Konfigurationsdateien

### `.env`
Die `.env`-Datei enthält alle sensiblen und umgebungsabhängigen Einstellungen.  
Im Repository liegt nur `.env.example` als Vorlage, die produktive `.env` wird **nicht** versioniert.

**Beispiel `.env`:**
```
APP_ENV=development
APP_DEBUG=true

DB_HOST=localhost
DB_PORT=3306
DB_NAME=tabkeeper
DB_USER=tabkeeper_user
DB_PASS=geheimesPasswort

JWT_SECRET=einLangerGeheimerSchluessel123
JWT_EXPIRATION=3600

CORS_ALLOWED_ORIGINS=*
CORS_ALLOWED_METHODS=GET,POST,OPTIONS
CORS_ALLOWED_HEADERS=Authorization,Content-Type

LOG_LEVEL=info
LOG_PATH=/var/log/tabkeeper/app.log
```

---

## ⚙️ Parameterbeschreibung

| Parameter                | Beschreibung |
|--------------------------|--------------|
| `APP_ENV`                | Umgebung (`development`, `production`, `testing`) |
| `APP_DEBUG`              | Debug-Modus (true/false) |
| `DB_HOST`                | Hostname der MariaDB-Datenbank |
| `DB_PORT`                | Port der MariaDB-Datenbank (Standard: 3306) |
| `DB_NAME`                | Name der Datenbank |
| `DB_USER`                | Benutzername für DB-Zugriff |
| `DB_PASS`                | Passwort für DB-Zugriff |
| `JWT_SECRET`             | Geheimschlüssel für JWT-Signatur |
| `JWT_EXPIRATION`         | Gültigkeitsdauer des Tokens in Sekunden |
| `CORS_ALLOWED_ORIGINS`   | Erlaubte Origins (für CORS) |
| `CORS_ALLOWED_METHODS`   | Erlaubte HTTP-Methoden |
| `CORS_ALLOWED_HEADERS`   | Erlaubte HTTP-Header |
| `LOG_LEVEL`              | Log-Level (`debug`, `info`, `warning`, `error`) |
| `LOG_PATH`               | Pfad zur Log-Datei |

---

## 🔒 Sicherheitshinweise

- `.env` niemals ins Repository committen.
- Starke Passwörter für `DB_PASS` und `JWT_SECRET` verwenden.
- In Produktionsumgebungen `APP_DEBUG=false` setzen.
- `CORS_ALLOWED_ORIGINS` in Produktion **nicht** auf `*` belassen.

---

## 📂 Konfigurationsordner (`/config`)

Der Ordner `/config` enthält PHP-Dateien mit nicht-sensitiven Standardeinstellungen, z. B.:
- `config.php` – Basis-App-Einstellungen
- `database.php` – Standardwerte für DB-Verbindungen (überschreibbar durch `.env`)
- `cors.php` – CORS-Standardwerte
- `logging.php` – Logging-Standardwerte

Diese Dateien können mit den `.env`-Werten kombiniert werden (z. B. per `Config`-Klasse im Bootstrap).

---

## 🔄 Umgebungsspezifische Konfiguration

- **Development**:
  - `APP_DEBUG=true`
  - `LOG_LEVEL=debug`
  - `CORS_ALLOWED_ORIGINS=*`
- **Testing**:
  - Nutzung einer separaten Test-Datenbank
  - `LOG_LEVEL=warning` oder `error`
- **Production**:
  - `APP_DEBUG=false`
  - Eingeschränkte CORS-Einstellungen
  - Logging auf `info` oder `warning`

---

## 📌 Siehe auch

- `docs/INSTALLATION.md` – Einrichtung der Anwendung
- `docs/DEVELOPER_GUIDE.md` – Architektur & Code-Richtlinien
- `docs/API_DOKUMENTATION.md` – Endpunktbeschreibung
