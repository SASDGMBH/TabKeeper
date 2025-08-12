# TESTING.md – TabKeeper API Server

Dieses Dokument beschreibt, wie der TabKeeper API Server getestet wird, welche Tools verwendet werden und wie Tests strukturiert sind.

---

## 🎯 Ziel der Tests

- **Funktionalität prüfen** (Endpunkte liefern erwartete Antworten)
- **Regressionen vermeiden** (Fehler nach Änderungen erkennen)
- **Sicherheit verifizieren** (z. B. Zugriffskontrolle, Validierungen)
- **Datenkonsistenz sicherstellen** (Schreiboperationen & History-Tabellen)

---

## 🛠 Test-Setup

### Voraussetzungen
- PHP 8.2+
- Composer
- PHPUnit (`composer require --dev phpunit/phpunit`)
- Laufender TabKeeper API Server (lokal oder Testumgebung)
- Test-Datenbank (separat von Produktion)

### Testumgebung
- `.env` anpassen für Testbetrieb:
```
APP_ENV=testing
DB_NAME=tabkeeper_test
LOG_LEVEL=warning
```
- Datenbank `tabkeeper_test` mit Schema initialisieren (wie in `INSTALLATION.md` beschrieben)
- Optional: Seed-Skript für Testdaten

---

## 📂 Teststruktur

```
server/
├─ tests/
│  ├─ bootstrap.php      # Lädt Autoloader, setzt APP_ENV, Hilfsfunktionen
│  ├─ TestClient.php     # Einfacher HTTP-Client für API-Aufrufe
│  ├─ AuthApiTest.php    # Tests für Login & Registrierung
│  ├─ ProjectsApiTest.php# Tests für Projekt-Endpunkte
│  └─ ...                # Weitere Tests
├─ phpunit.xml.dist      # PHPUnit-Konfiguration
```

---

## ▶ Tests ausführen

```bash
vendor/bin/phpunit -c phpunit.xml.dist
```

- **BASE_URL** kann in `phpunit.xml.dist` gesetzt werden (Standard: `http://localhost:8000`)
- Tests prüfen zunächst, ob der Server erreichbar ist, und überspringen sich andernfalls automatisch

---

## 📌 Testarten

### 1. Unit-Tests
- Testen einzelne Komponenten (z. B. Service- oder Model-Klassen)
- Verwenden Mocks für Abhängigkeiten (kein echter DB-Zugriff)

### 2. Integrationstests
- Testen komplette Flows (Client → API → DB)
- Nutzen echte Testdatenbank
- Beispiele: `AuthApiTest`, `ProjectsApiTest`

### 3. Sicherheitstests
- Prüfen Rollen- und Berechtigungskonzept
- Versuche, auf fremde Ressourcen zuzugreifen, müssen mit `403 Forbidden` enden

### 4. Validierungstests
- Prüfen Pflichtfelder, URL-Validierungen, Duplikat-Prüfungen

---

## 🔐 Testbenutzer

Empfohlene Test-Accounts in Test-DB:
| Benutzername | Passwort      | Rolle  |
|--------------|--------------|--------|
| testuser     | secret       | user   |
| admin        | adminsecret  | admin  |

> Diese Benutzer dürfen **nicht** in Produktion verwendet werden.

---

## 🧪 Beispieltests

### AuthApiTest
- `testLoginWithInvalidCredentialsReturns401`
- `testRegisterValidUserReturns201Or409`

### ProjectsApiTest
- `testProjectsWithoutTokenReturns401`
- `testCreateProjectAndListIt`

---

## 🧱 Continuous Integration (optional)

1. **Lokalen Server starten** (z. B. in GitHub Actions via `php -S` oder Docker)
2. Test-Datenbank aufsetzen
3. PHPUnit ausführen
4. Testergebnisse auswerten

Beispiel (GitHub Actions Workflow-Ausschnitt):
```yaml
- name: Run PHP Built-in Server
  run: php -S localhost:8000 -t public &
- name: Run PHPUnit
  run: vendor/bin/phpunit -c phpunit.xml.dist
```

---

## 📌 Siehe auch

- `docs/DEVELOPER_GUIDE.md`
- `docs/INSTALLATION.md`
- `docs/CONFIGURATION.md`
- `docs/ROUTES.md`
- `docs/API_DOKUMENTATION.md`
