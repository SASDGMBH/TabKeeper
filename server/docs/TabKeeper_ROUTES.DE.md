# Routenübersicht – TabKeeper API Server

Dieses Dokument beschreibt alle verfügbaren Endpunkte, ihre Parameter, erwartete Antworten, Statuscodes, erforderliche Rollen und zugehörige Controller-Methoden. Es ergänzt **DEVELOPER_GUIDE.md**, das **Anforderungsdokument** und das **Datenbankdokument**.

---

## 🔐 Authentifizierung

- **Auth-Header**: `Authorization: Bearer <token>`
- **Content-Type**: `application/json`
- **CORS**: Gemäß Konfiguration (`docs/CONFIGURATION.md`)

**Rollen**
- `user`: Zugriff auf eigene Ressourcen
- `admin`: Zugriff auf alle Ressourcen

---

## 🧭 Übersicht (Kurzform)

| Methode | Pfad                      | Beschreibung                          | Auth | Controller::Methode           |
|--------:|---------------------------|---------------------------------------|:----:|--------------------------------|
| POST    | `/auth/register`          | Benutzer registrieren                 |  –   | `AuthController::register`     |
| POST    | `/auth/login`             | Login & Token erhalten                |  –   | `AuthController::login`        |
| GET     | `/projects`               | Projekte auflisten                    | ✔    | `ProjectsController::list`     |
| POST    | `/projects`               | Projekt anlegen                       | ✔    | `ProjectsController::create`   |
| GET     | `/projects/{id}/links`    | Links eines Projekts auflisten        | ✔    | `LinksController::list`        |
| POST    | `/links`                  | Link anlegen & Projekt zuordnen       | ✔    | `LinksController::create`      |
| POST    | `/links/{id}/archive`     | Link archivieren (Soft-Delete)        | ✔    | `LinksController::archive`     |

> Hinweis: Weitere Endpunkte (Update/Delete) können später ergänzt werden. Diese Fassung deckt den initialen MVP ab.

---

## 📝 Konventionen

- **Zeitformat**: ISO 8601, z. B. `2025-08-12T14:22:00Z`
- **Paginierung** (bei Listen): `?page=1&limit=25`
- **Sortierung** (bei Listen): `?sort=created_at&order=desc`
- **Filter** (bei Links): optional `?q=stichwort` (Titel/URL enthält)

**Standard-Fehlerformat**
```json
{
  "error": true,
  "message": "Fehlerbeschreibung",
  "code": 400,
  "details": { "feld": "Hinweis zur Validierung" }
}
```

**Statuscodes (verwendet)**
`200 OK`, `201 Created`, `204 No Content`, `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `409 Conflict`, `422 Unprocessable Entity`, `500 Internal Server Error`

---

## 1) POST `/auth/register`

**Beschreibung**: Legt einen neuen Benutzer an.  
**Auth**: –  
**Rolle**: –  
**Controller**: `AuthController::register`  
**DB**: schreibt `users`, History in `users_history`

**Request-Body**
```json
{
  "username": "max",
  "password": "Str0ngPass!"
}
```

**Antworten**
- `201 Created`
```json
{ "success": true, "user_id": 123 }
```
- Fehler
  - `409 Conflict` (Username existiert)
  - `422 Unprocessable Entity` (Validierung fehlgeschlagen)

---

## 2) POST `/auth/login`

**Beschreibung**: Authentifiziert Benutzer und liefert Token.  
**Auth**: –  
**Controller**: `AuthController::login`  
**DB**: liest `view_users`

**Request-Body**
```json
{
  "username": "max",
  "password": "Str0ngPass!"
}
```

**Antworten**
- `200 OK`
```json
{
  "success": true,
  "token": "<jwt-token>",
  "user": { "id": 123, "username": "max", "role": "user" }
}
```
- Fehler
  - `401 Unauthorized` (falsche Anmeldedaten)
  - `422 Unprocessable Entity` (Validierung)

---

## 3) GET `/projects`

**Beschreibung**: Listet Projekte des angemeldeten Benutzers; Admin sieht alle.  
**Auth**: ✔  
**Controller**: `ProjectsController::list`  
**DB**: liest `view_projects`

**Query-Parameter (optional)**
- `page` (int, Standard: 1)
- `limit` (int, Standard: 25, Max: 100)
- `sort` (Felder: `created_at`, `title`)
- `order` (`asc` | `desc`)

**Antworten**
- `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Projektname",
      "description": "Beschreibung",
      "created_at": "2025-08-12T14:22:00Z",
      "owner_username": "max"
    }
  ],
  "pagination": { "page": 1, "limit": 25, "total": 1 }
}
```
- Fehler
  - `401 Unauthorized`
  - `500 Internal Server Error`

---

## 4) POST `/projects`

**Beschreibung**: Erstellt ein neues Projekt für den angemeldeten Benutzer.  
**Auth**: ✔  
**Controller**: `ProjectsController::create`  
**DB**: schreibt `projects`, History in `projects_history`

**Request-Body**
```json
{
  "title": "Projektname",
  "description": "Beschreibung"
}
```

**Antworten**
- `201 Created`
```json
{ "success": true, "project_id": 1 }
```
- Fehler
  - `401 Unauthorized`
  - `422 Unprocessable Entity` (Titel Pflicht, Beschreibung Pflicht)
  - `500 Internal Server Error`

---

## 5) GET `/projects/{id}/links`

**Beschreibung**: Listet Links eines Projekts (Eigentümer oder Admin).  
**Auth**: ✔  
**Controller**: `LinksController::list`  
**DB**: liest `view_links` via `project_links`

**Path-Parameter**
- `id` (int, Projekt-ID)

**Query-Parameter (optional)**
- `page`, `limit` (Paginierung)
- `sort` (Felder: `created_at`, `title`)
- `order` (`asc` | `desc`)
- `q` (Filter: in `title` oder `url` enthalten)

**Antworten**
- `200 OK`
```json
{
  "success": true,
  "data": [
    {
      "id": 10,
      "url": "https://example.com",
      "title": "Beispielseite",
      "description": "Beschreibung",
      "created_at": "2025-08-12T14:22:00Z",
      "related_projects": [1, 3]
    }
  ],
  "pagination": { "page": 1, "limit": 25, "total": 1 }
}
```
- Fehler
  - `401 Unauthorized`
  - `403 Forbidden` (kein Zugriff auf Projekt)
  - `404 Not Found` (Projekt nicht gefunden)

---

## 6) POST `/links`

**Beschreibung**: Legt einen Link an und ordnet ihn einem Projekt zu.  
**Auth**: ✔  
**Controller**: `LinksController::create`  
**DB**: schreibt `links`, `project_links`, History in `links_history`

**Request-Body**
```json
{
  "project_id": 1,
  "url": "https://example.com",
  "title": "Beispielseite",
  "description": "Beschreibung"
}
```

**Validierung**
- `url` Pflicht, eindeutig (exakt)
- Warnung/Block bei Teil-Übereinstimmungen (Konzept aus Anforderungsdokument)
- `title`, `description` Pflicht

**Antworten**
- `201 Created`
```json
{ "success": true, "link_id": 10 }
```
- Fehler
  - `401 Unauthorized`
  - `403 Forbidden` (Projekt gehört nicht zum Benutzer)
  - `409 Conflict` (URL existiert bereits)
  - `422 Unprocessable Entity` (Validierung)
  - `500 Internal Server Error`

---

## 7) POST `/links/{id}/archive`

**Beschreibung**: Archiviert einen Link (Soft-Delete), sofern der Benutzer Zugriff hat.  
**Auth**: ✔  
**Controller**: `LinksController::archive`  
**DB**: Update in `links` (Archiv-Flag) und History in `links_history`

**Path-Parameter**
- `id` (int, Link-ID)

**Antworten**
- `204 No Content`
- Fehler
  - `401 Unauthorized`
  - `403 Forbidden` (kein Zugriff)
  - `404 Not Found` (Link nicht gefunden)

---

## 🧱 Middleware-Matrix

| Route                     | Auth | RateLimit | CORS | Logging |
|---------------------------|:----:|:---------:|:----:|:-------:|
| `/auth/register`          |  –   |  ✔        | ✔    | ✔       |
| `/auth/login`             |  –   |  ✔        | ✔    | ✔       |
| `/projects` (GET/POST)    |  ✔   |  ✔        | ✔    | ✔       |
| `/projects/{id}/links`    |  ✔   |  ✔        | ✔    | ✔       |
| `/links` (POST)           |  ✔   |  ✔        | ✔    | ✔       |
| `/links/{id}/archive`     |  ✔   |  ✔        | ✔    | ✔       |

> Implementierungsdetails siehe `docs/DEVELOPER_GUIDE.md` (Middlewares).

---

## 🔁 Versionierung der API (optional für später)

- Prefix wie `/v1` in Base-URL vorsehen, um Breaking Changes zu ermöglichen.

---

## 🔎 Hinweise zur Datenquelle

- **Reads**: bevorzugt über **Views** (`view_users`, `view_projects`, `view_links`)  
- **Writes**: gegen Basistabellen mit History-Nachverfolgung

---

## 🧩 Beispiel-Routing (index.php)

```php
$router->add('POST','/auth/register', fn()=>AuthController::register());
$router->add('POST','/auth/login',    fn()=>AuthController::login());
$router->add('GET', '/projects',      fn()=>ProjectsController::list());
$router->add('POST','/projects',      fn()=>ProjectsController::create());
$router->add('GET', '/projects/{id}/links', function($m){ return LinksController::list((int)$m['id']); });
$router->add('POST','/links',         fn()=>LinksController::create());
$router->add('POST','/links/{id}/archive', function($m){ return LinksController::archive((int)$m['id']); });
```

---

## 📌 Siehe auch

- `docs/API_DOKUMENTATION.md`
- `docs/DEVELOPER_GUIDE.md`
- `docs/CONFIGURATION.md`
- `docs/INSTALLATION.md`
