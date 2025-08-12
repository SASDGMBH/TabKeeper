# Entwicklerhandbuch – TabKeeper API Server

Dieses Dokument beschreibt Architektur, Konventionen und Best Practices für die Entwicklung des TabKeeper API Servers.

---

## 🏗 Architekturüberblick

Der API-Server ist in **PHP (OOP)** implementiert und folgt dem **MVC-ähnlichen Ansatz**:
- **Controllers**: Verarbeiten eingehende HTTP-Anfragen, rufen Services/Models auf, geben JSON zurück.
- **Models**: Kapseln die Datenbankzugriffe.
- **Services**: Enthalten Business-Logik.
- **Middlewares**: Verarbeitung vor/nach den Controllern (z. B. Authentifizierung, Logging, CORS).
- **Routes**: Definieren die URL-Endpunkte und ordnen diese Controller-Methoden zu.

---

## 📂 Projektstruktur

```
server/
├─ public/                # Web root (index.php, assets, .htaccess)
├─ src/
│  ├─ Controllers/        # Controller-Klassen
│  ├─ Models/             # Datenbank-Modelle
│  ├─ Services/           # Business-Logik
│  ├─ Middlewares/        # Authentifizierung, Logging, etc.
│  └─ Routes/             # Routen-Definitionen (optional)
├─ config/                # PHP-Konfigurationsdateien
├─ bootstrap/             # Autoload, Dependency Injection
├─ docs/                  # Dokumentation
├─ tests/                 # PHPUnit-Tests
├─ composer.json
├─ .env.example
└─ README.md
```

---

## 🖊 Namenskonventionen

- **Klassen**: `PascalCase` (z. B. `AuthController`, `ProjectsService`)
- **Methoden**: `camelCase` (z. B. `getUserById`)
- **Dateien**: Eine Klasse pro Datei, Dateiname entspricht dem Klassennamen
- **Namespaces**: `TabKeeper\<Ebene>` (z. B. `TabKeeper\Controllers`)

---

## 🔄 Request-Flow

1. **Client-Anfrage** (JSON, HTTP-Header `Authorization` bei geschützten Endpunkten)
2. **Router** prüft Methode und Pfad
3. **Middleware** (z. B. Auth) wird ausgeführt
4. **Controller** verarbeitet Request
5. **Service** implementiert Business-Logik
6. **Model** greift über Prepared Statements auf die **Views** oder Tabellen in MariaDB zu
7. **Controller** gibt JSON-Response zurück

---

## 📜 Controller-Richtlinien

- Validierung der Eingaben (Server-seitig, trotz Client-Validierung)
- Rückgabe immer als JSON mit konsistentem Format:
```json
{
  "success": true,
  "data": {...}
}
```
oder
```json
{
  "error": true,
  "message": "Fehlerbeschreibung"
}
```
- Keine direkten SQL-Statements im Controller (nur in Models)

---

## 🗄 Datenbankzugriffe

- Nutzung der **Views** (`view_users`, `view_projects`, `view_links`) für Lesefunktionen
- Schreiboperationen (INSERT/UPDATE/DELETE) auf den Basistabellen (`users`, `projects`, `links`)
- **History-Tabellen** (`*_history`) werden automatisch befüllt (Trigger oder Service-Logik)
- PDO mit Prepared Statements verwenden

---

## 🔐 Authentifizierung & Berechtigungen

- Token-basiert (z. B. JWT) oder Sessions (TBD)
- Middleware prüft Token und setzt Benutzerkontext
- Rollen:
  - **user**: Zugriff nur auf eigene Projekte/Links
  - **admin**: Zugriff auf alle Ressourcen

---

## 🧪 Tests

- Unit-Tests für Controller, Services und Models
- Integrationstests für Endpunkte
- Nutzung einer Test-Datenbank
- PHPUnit als Test-Framework

---

## 📈 Logging

- Nutzung von Monolog (oder eigener Logger-Klasse)
- Log-Level (info, warning, error) konfigurierbar
- Keine sensiblen Daten (Passwörter, Tokens) ins Log schreiben

---

## 🛠 Entwicklungs-Workflow

1. **Feature-Branch** erstellen
2. Änderungen implementieren
3. PHPUnit-Tests schreiben/ausführen
4. Pull Request in den `main`-Branch
5. Code Review
6. Merge

---

## 📌 Siehe auch

- `docs/API_DOKUMENTATION.md`
- `docs/INSTALLATION.md`
- `docs/CONFIGURATION.md`
- `docs/ROUTES.md`
- `docs/TESTING.md`
- `docs/SECURITY_NOTES.md`
