# Installation – TabKeeper API Server

Dieses Dokument beschreibt die vollständige Installation und Einrichtung des TabKeeper API Servers.

---

## 📋 Voraussetzungen

- **PHP** 8.2+ mit aktivierten Erweiterungen:
  - pdo_mysql
  - mbstring
  - json
- **Composer** (für PHP-Abhängigkeiten)
- **MariaDB** 10+ (oder MySQL)
- **Webserver** (Apache oder Nginx) – alternativ PHP Built-in Server
- **Git** (zum Klonen des Repositories)

---

## 📂 Projekt herunterladen

```bash
git clone git@github.com:SASDGMBH/TabKeeper.git
cd tabkeeper/server
```

---

## 📦 Abhängigkeiten installieren

```bash
composer install
```

---

## ⚙️ Konfiguration

1. `.env`-Datei aus der Vorlage erstellen:
```bash
cp .env.example .env
```

2. `.env` anpassen:
   - Datenbankverbindung (`DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASS`)
   - JWT-Secret setzen (`JWT_SECRET`)
   - Weitere Parameter siehe `docs/CONFIGURATION.md`

---

## 🗄 Datenbank einrichten

1. In MariaDB/MySQL einloggen:
```bash
mysql -u root -p
```

2. Datenbank und Benutzer anlegen:
```sql
CREATE DATABASE tabkeeper CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'tabkeeper_user'@'%' IDENTIFIED BY 'geheimesPasswort';
GRANT ALL PRIVILEGES ON tabkeeper.* TO 'tabkeeper_user'@'%';
FLUSH PRIVILEGES;
```

3. Datenbankschema importieren (Anhand des Datenbankdokuments):
```bash
mysql -u tabkeeper_user -p tabkeeper < /path/to/schema.sql
```

4. Optional: Views und History-Tabellen anlegen (siehe `Datenbankdokument`)

---

## ▶ Server starten

### PHP Built-in Server (Entwicklung)
```bash
php -S localhost:8000 -t public
```

### Apache / Nginx
- `DocumentRoot` auf `public/` setzen
- `.htaccess`-Datei verwenden (für Apache)
- Nginx-Rewrite-Regeln anlegen

---

## ✅ Installation testen

- Im Browser oder mit cURL `http://localhost:8000` aufrufen
- API-Endpunkt testen, z. B.:
```bash
curl -X POST http://localhost:8000/auth/register   -H "Content-Type: application/json"   -d '{"username": "testuser", "password": "secret"}'
```

---

## 📌 Nächste Schritte

- Siehe `docs/API_DOKUMENTATION.md` für verfügbare Endpunkte
- Siehe `docs/DEVELOPER_GUIDE.md` für Architekturhinweise
- Siehe `docs/CONFIGURATION.md` für alle Konfigurationsparameter
