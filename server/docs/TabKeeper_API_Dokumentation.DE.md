# 📡 TabKeeper Middleware Server – API-Dokumentation

**Version:** 1.0  
**Stand:** 2025-08-12  
**Technologie:** PHP (OOP), REST, JSON  
**Authentifizierung:** Token-basiert (z. B. JWT) – Details TBD

---

## 1. Überblick

Diese API stellt Endpunkte zur Verfügung, um **Benutzer**, **Projekte** und **Links** zu verwalten.  
Alle Abfragen und Änderungen erfolgen über **Views** und **Controller-Klassen** gemäß dem MVC-Ansatz.  
Datenhaltung erfolgt in einer MariaDB-Datenbank (Version 10) mit **History-Tabellen**.

---

## 2. Allgemeine Hinweise

- **Base URL:** `https://<server>/api`
- **Format:** `application/json`
- **Authentifizierung:** Über HTTP-Header `Authorization: Bearer <token>`
- **CORS:** Erlaubt (`Access-Control-Allow-Origin: *`) – Einschränkungen folgen.
- **Fehlerformat:**
```json
{
  "error": true,
  "message": "Fehlerbeschreibung",
  "code": 400
}
```

---

## 3. Endpunkte

### 3.1 Authentifizierung

#### **POST** `/auth/register`
Registriert einen neuen Benutzer.

**Body:**
```json
{
  "username": "string",
  "password": "string"
}
```

**Antwort:**
```json
{
  "success": true,
  "user_id": 123
}
```

---

#### **POST** `/auth/login`
Meldet einen Benutzer an und gibt ein Token zurück.

**Body:**
```json
{
  "username": "string",
  "password": "string"
}
```

**Antwort:**
```json
{
  "success": true,
  "token": "<jwt-token>",
  "user": {
    "id": 123,
    "username": "string",
    "role": "user"
  }
}
```

---

### 3.2 Projekte

#### **GET** `/projects`
Listet alle Projekte des angemeldeten Benutzers (Admin: alle Projekte).

**Antwort:**
```json
[
  {
    "id": 1,
    "title": "Projektname",
    "description": "Beschreibung",
    "created_at": "2025-08-12T14:22:00",
    "owner_username": "max"
  }
]
```

---

#### **POST** `/projects`
Erstellt ein neues Projekt.

**Body:**
```json
{
  "title": "Projektname",
  "description": "Beschreibung"
}
```

**Antwort:**
```json
{
  "success": true,
  "project_id": 1
}
```

---

### 3.3 Links

#### **GET** `/projects/{id}/links`
Listet alle Links eines Projekts.

**Antwort:**
```json
[
  {
    "id": 10,
    "url": "https://example.com",
    "title": "Beispielseite",
    "description": "Beschreibung",
    "created_at": "2025-08-12T14:22:00",
    "related_projects": [1, 3]
  }
]
```

---

#### **POST** `/links`
Erstellt einen neuen Link und ordnet ihn einem Projekt zu.

**Body:**
```json
{
  "project_id": 1,
  "url": "https://example.com",
  "title": "Beispielseite",
  "description": "Beschreibung"
}
```

**Antwort:**
```json
{
  "success": true,
  "link_id": 10
}
```

---

#### **POST** `/links/{id}/archive`
Archiviert einen Link (Soft-Delete).

**Antwort:**
```json
{
  "success": true
}
```

---

## 4. Rollen & Berechtigungen

| Endpunkt                     | Benutzer | Admin |
|------------------------------|:--------:|:-----:|
| `/auth/register`             | ✔        | ✔     |
| `/auth/login`                | ✔        | ✔     |
| `/projects` (GET)            | ✔ (eigene) | ✔ (alle) |
| `/projects` (POST)           | ✔        | ✔     |
| `/projects/{id}/links`       | ✔ (eigene) | ✔ (alle) |
| `/links` (POST)              | ✔        | ✔     |
| `/links/{id}/archive`        | ✔ (eigene) | ✔ (alle) |

---

## 5. Validierungen

- **URL**: Muss eindeutig sein (`links.url` UNIQUE).
- **Titel & Beschreibung**: Pflichtfelder.
- **Zugriff**: Token muss zur Benutzerrolle passen.
- **Teil-URL-Check**: Warnung bei ähnlichen URLs (siehe Anforderungsdokument).

---

## 6. Änderungsprotokoll

| Version | Datum       | Änderungen |
|---------|-------------|------------|
| 1.0     | 2025-08-12  | Erste Version der API-Dokumentation |
