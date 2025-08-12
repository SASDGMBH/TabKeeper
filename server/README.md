# TabKeeper API Server

PHP-basierte Middleware zur Benutzer-, Projekt- und Linkverwaltung, entwickelt im objektorientierten Stil (OOP). 
Die API ist REST-konform, verwendet JSON als Austauschformat und greift auf eine MariaDB-Datenbank zu.

---

## 🚀 Installation

### Voraussetzungen
- PHP 8.2+ mit aktiviertem PDO-MySQL
- Composer
- MariaDB 10+
- Webserver (Apache/Nginx) oder PHP Built-in Server

### Schritte
1. Repository klonen:
```bash
git clone git@github.com:SASDGMBH/TabKeeper.git
cd tabkeeper/server
```

2. Abhängigkeiten installieren:
```bash
composer install
```

3. Konfigurationsdatei anlegen:
```bash
cp .env.example .env
```
   - `.env` anpassen (Datenbank-Zugang, Auth-Settings, Logging)

4. Datenbank einrichten:
   - Datenbank erstellen
   - Initialschema importieren (siehe `docs/INSTALLATION.md`)

5. Server starten (für Entwicklung):
```bash
php -S localhost:8000 -t public
```

---

## ⚙️ Konfiguration

Die Konfiguration erfolgt über die `.env`-Datei. 
Alle Parameter sind in `docs/CONFIGURATION.md` beschrieben.

---

## 📚 Weitere Dokumente

- **API-Dokumentation:** `docs/API_DOKUMENTATION.md`
- **Installation (Details):** `docs/INSTALLATION.md`
- **Konfiguration:** `docs/CONFIGURATION.md`
- **Entwicklerhandbuch:** `docs/DEVELOPER_GUIDE.md`
- **Routenübersicht:** `docs/ROUTES.md`
- **Tests:** `docs/TESTING.md`
- **Sicherheitsnotizen:** `docs/SECURITY_NOTES.md`

---

## 📄 Lizenz
MIT License – siehe `LICENSE` im Projektverzeichnis.
