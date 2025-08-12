# 📄 Datenbank-Dokumentation
**Projekt:** Benutzer- und Projektspezifische Internet-Link-Verwaltung 
**Version:** 1.0 

---

## 1. Überblick

Diese Datenbank dient der Speicherung und Verwaltung von **Benutzern**, **Projekten** und **Links** mit projektspezifischen Zuordnungen. 
Um eine flexible Weiterentwicklung zu ermöglichen, greifen die APIs nicht direkt auf die Basistabellen zu, sondern auf **Views**. 
Alle Änderungen werden in **History-Tabellen** gespeichert, um eine vollständige Änderungshistorie zu gewährleisten.

---

## 2. Haupttabellen

### 2.1. `users`
Speichert Informationen zu Benutzern.

| Feldname 	| Typ 				| Schlüssel / Einschränkungen 	| Beschreibung 		    |
|---------------|-------------------------------|-------------------------------|---------------------------|
| id 		| INT UNSIGNED AUTO_INCREMENT 	| PK 				| Eindeutige Benutzer-ID    |
| username 	| VARCHAR(100) 			| UNIQUE, NOT NULL 		| Benutzername 		    |
| password_hash | VARCHAR(255) 			| NOT NULL 			| Gehashter Passwort-Hash   |
| role 		| ENUM('user', 'admin') 	| DEFAULT 'user', NOT NULL 	| Benutzerrolle 	    |
| created_at 	| DATETIME 			| DEFAULT CURRENT_TIMESTAMP 	| Erstellungsdatum 	    |

---

### 2.2. `projects`
Speichert die Projekte der Benutzer.

| Feldname 	| Typ 				| Schlüssel / Einschränkungen | Beschreibung 			|
|---------------|-------------------------------|-----------------------------|---------------------------------|
| id 		| INT UNSIGNED AUTO_INCREMENT 	| PK 			      | Eindeutige Projekt-ID 		|
| user_id 	| INT UNSIGNED 			| FK → users.id 	      | Besitzer des Projekts 		|
| title 	| VARCHAR(200) 			| NOT NULL 		      | Projekttitel 			|
| description 	| TEXT 				| NULL 			      | Projektbeschreibung 		|
| created_at 	| DATETIME 			| DEFAULT CURRENT_TIMESTAMP   | Erstellungsdatum 		|

---

### 2.3. `links`
Speichert die Links unabhängig von Projekten.

| Feldname 	| Typ 				| Schlüssel / Einschränkungen	| Beschreibung 			|
|---------------|-------------------------------|-------------------------------|-------------------------------|
| id 		| INT UNSIGNED AUTO_INCREMENT 	| PK 				| Eindeutige Link-ID 		|
| url 		| TEXT 				| NOT NULL, UNIQUE 		| URL 				|
| title 	| VARCHAR(200) 			| NOT NULL 			| Titel des Links 		|
| description 	| TEXT 				| NULL 				| Beschreibung des Links 	|
| created_at 	| DATETIME 			| DEFAULT CURRENT_TIMESTAMP 	| Erstellungsdatum 		|

---

### 2.4. `project_links`
Verknüpfungstabelle zwischen Projekten und Links.

| Feldname 	| Typ 		| Schlüssel / Einschränkungen 	| Beschreibung 			|
|---------------|---------------|-------------------------------|-------------------------------|
| project_id 	| INT UNSIGNED 	| PK, FK → projects.id 		| Projekt-ID 			|
| link_id 	| INT UNSIGNED	| PK, FK → links.id 		| Link-ID 			|

---

## 3. History-Tabellen

Zur Nachverfolgung aller Änderungen werden separate Tabellen geführt.

### 3.1. `users_history`
Speichert Änderungen an Benutzerdaten.

| Feldname 	| Typ 			| Beschreibung 					|
|---------------|-----------------------|-----------------------------------------------|
| history_id 	| BIGINT UNSIGNED 	| Eindeutige ID des History-Eintrags 		|
| user_id 	| INT UNSIGNED 		| Betroffener Benutzer 				|
| changed_at 	| DATETIME 		| Zeitpunkt der Änderung 			|
| changed_by 	| INT UNSIGNED 		| Benutzer-ID des Ausführenden 			|
| action 	| ENUM('INSERT', 'UPDATE', 'DELETE') | Art der Änderung 		|
| old_data	| JSON 			| Vorheriger Datensatz 				|
| new_data 	| JSON 			| Neuer Datensatz 				|

---

### 3.2. `projects_history`
Speichert Änderungen an Projekten.

| Feldname 	| Typ 			| Beschreibung |
|---------------|-----------------------|-----------------------------------------------|
| history_id 	| BIGINT UNSIGNED 	| Eindeutige ID des History-Eintrags |
| project_id	| INT UNSIGNED 		| Betroffenes Projekt |
| changed_at 	| DATETIME 		| Zeitpunkt der Änderung |
| changed_by 	| INT UNSIGNED 		| Benutzer-ID des Ausführenden |
| action 	| ENUM('INSERT', 'UPDATE', 'DELETE') | Art der Änderung |
| old_data 	| JSON 			| Vorheriger Datensatz |
| new_data 	| JSON 			| Neuer Datensatz |

---

### 3.3. `links_history`
Speichert Änderungen an Links.

| Feldname 	| Typ 			| Beschreibung 					|
|---------------|-----------------------|-----------------------------------------------|
| history_id 	| BIGINT UNSIGNED 	| Eindeutige ID des History-Eintrags 		|
| link_id 	| INT UNSIGNED 		| Betroffener Link 				|
| changed_at 	| DATETIME 		| Zeitpunkt der Änderung 			|
| changed_by 	| INT UNSIGNED 		| Benutzer-ID des Ausführenden 			|
| action 	| ENUM('INSERT', 'UPDATE', 'DELETE') | Art der Änderung 		|
| old_data 	| JSON 			| Vorheriger Datensatz 				|
| new_data 	| JSON 			| Neuer Datensatz 				|

---

## 4. Views für API-Zugriff

### 4.1. `view_users`
```sql
CREATE OR REPLACE VIEW view_users AS
SELECT 
 id,
 username,
 role,
 created_at
FROM users;
```

### 4.2. `view_projects`
```sql
CREATE OR REPLACE VIEW view_projects AS
SELECT 
 p.id,
 p.user_id,
 u.username AS owner_username,
 p.title,
 p.description,
 p.created_at
FROM projects p
JOIN users u ON p.user_id = u.id;
```

### 4.3. `view_links`
```sql
CREATE OR REPLACE VIEW view_links AS
SELECT 
 l.id,
 l.url,
 l.title,
 l.description,
 l.created_at,
 GROUP_CONCAT(pl.project_id) AS related_projects
FROM links l
LEFT JOIN project_links pl ON l.id = pl.link_id
GROUP BY l.id;
```

---

## 5. Beziehungen (ER-Diagramm)

```mermaid
erDiagram
 users ||--o{ projects : "besitzt"
 projects ||--o{ project_links : "enthält"
 links ||--o{ project_links : "ist zugeordnet zu"

 users_history }o--|| users : "gehört zu"
 projects_history }o--|| projects : "gehört zu"
 links_history }o--|| links : "gehört zu"
```

---

## 6. Besondere Validierungsregeln

1. **URL-Validierung**:
 - Eindeutige URL in `links.url`.
 - Vor Einfügen: Prüfung auf exakte Übereinstimmung und Teil-Übereinstimmung.
2. **Pflichtfelder**:
 - `title` und `description` müssen angegeben werden.
3. **Rollenbasierte Einschränkungen**:
 - `users.role` steuert, welche Daten über die API zurückgegeben werden.

---

## 7. Änderungsprotokoll

| Version | Datum | Änderungen |
|---------|------------|---------------------------------------------|
| 1.0 | 2025-08-12 | Erste Fassung mit Views und History-Tabellen |
