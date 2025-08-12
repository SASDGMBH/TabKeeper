# Anforderungsdokument 
## Projekt: Benutzer- und Projektspezifische Internet-Link-Verwaltung

---

## 1. Zielsetzung

Ziel des Projekts ist die Entwicklung eines Systems zur projektspezifischen Verwaltung von Internet-Links. 
Das System soll es Nutzern ermöglichen, innerhalb ihrer eigenen Projekte Links anzulegen, zu bearbeiten und zu löschen. 
Administratoren sollen darüber hinaus die Möglichkeit haben, alle Benutzer, Projekte und Links zu verwalten.

---

## 2. Systemübersicht

Das System besteht aus folgenden Hauptkomponenten:

- **MariaDB 10-Datenbank** (Hosting: IONOS) zur Speicherung aller relevanten Daten.
- **PHP-basierte API** als Kommunikationsschicht zwischen Client und Datenbank.
- **C#-Client-Anwendung** (Version 1), die über die API mit der Datenbank interagiert.
- **Rollenbasiertes Zugriffssystem**:
 - **Benutzer**: Zugriff auf eigene Projekte und Links.
 - **Administrator**: Zugriff auf alle Projekte, Links und Benutzer.

---

## 3. Technische Anforderungen

- **Datenbank**: 
 - MariaDB 10 (gehostet bei IONOS).
 - Tabellenstruktur gemäß Datenmodell (siehe Abschnitt 6).
 - UTF-8-Kodierung für volle Zeichenunterstützung.
 - Eindeutige Constraints für URLs zur Vermeidung von Duplikaten.
 
- **API**: 
 - Implementierung in **PHP**.
 - REST-konformes Design (JSON als Austauschformat).
 - Authentifizierung via Token (z. B. JWT) oder Session-ID.
 - Zugriffsbeschränkungen basierend auf Benutzerrollen.

- **Client**: 
 - Entwicklung in **C#** (Windows Forms oder WPF, .NET 6+ empfohlen).
 - Zugriff ausschließlich über die bereitgestellte API.
 - Benutzerfreundliche Oberfläche für Projekt- und Linkverwaltung.
 - Validierungen im Client zur Minimierung fehlerhafter API-Aufrufe.

---

## 4. Funktionale Anforderungen

1. **Benutzerauthentifizierung**:
 - Benutzer melden sich mit Benutzernamen und Passwort an.
 - Authentifizierung über API mit Rückgabe eines Zugriffstokens.

2. **Projektverwaltung**:
 - **Anlegen**: Titel und Beschreibung müssen angegeben werden.
 - **Bearbeiten**: Titel und Beschreibung können geändert werden.
 - **Löschen**: Projekte können gelöscht werden, inklusive der zugehörigen Zuordnungen zu Links.
 - **Zugriff**: Benutzer sehen nur ihre eigenen Projekte; Administratoren sehen alle.

3. **Linkverwaltung**:
 - **Anlegen**: Eingabe von URL, Titel und Beschreibung.
 - **Validierung**:
 - Prüfung, ob URL bereits existiert.
 - Prüfung, ob die neue URL Teil einer bestehenden URL ist oder umgekehrt.
 - Ausgabe einer Warnung bei potenziellen Duplikaten oder Teil-Übereinstimmungen.
 - **Bearbeiten**: Änderung aller Felder möglich.
 - **Löschen**: Entfernt die Zuordnung zwischen Projekt und Link; optional auch den Link selbst, falls er keinem anderen Projekt zugeordnet ist.
 - **Mehrfachzuordnung**: Ein Link kann mehreren Projekten zugewiesen werden.

4. **Rollen und Berechtigungen**:
 - **Benutzer**:
 - Zugriff nur auf eigene Projekte und Links.
 - **Administrator**:
 - Vollzugriff auf alle Benutzer, Projekte und Links.

---

## 5. User Stories

- **Als Benutzer** möchte ich mich anmelden können, um auf meine Projekte und Links zuzugreifen.
- **Als Benutzer** möchte ich Projekte anlegen, bearbeiten und löschen können, um meine Arbeit zu organisieren.
- **Als Benutzer** möchte ich Links anlegen, bearbeiten und löschen können, um relevante Ressourcen zu speichern.
- **Als Benutzer** möchte ich eine Warnung erhalten, wenn ich einen bereits vorhandenen oder teilweise übereinstimmenden Link einfüge, um Dubletten zu vermeiden.
- **Als Benutzer** möchte ich Links mehreren Projekten zuordnen können, um Ressourcen mehrfach nutzen zu können.
- **Als Administrator** möchte ich alle Benutzer, Projekte und Links verwalten können, um das System zu pflegen.

---

## 6. Datenmodell (Version 1)

### Tabelle: `users`
| Feldname	| Typ 			| Beschreibung 				|
|---------------|-----------------------|---------------------------------------|
| id 		| INT (PK, AI) 		| Eindeutige Benutzer-ID 		|
| username 	| VARCHAR(100) 		| Benutzername 				|
| password_hash | VARCHAR(255) 		| Passwort (gehasht) 			|
| role		| ENUM('user','admin')	| Benutzerrolle 			|
| created_at 	| DATETIME 		| Erstellungsdatum 			|

### Tabelle: `projects`
| Feldname 	| Typ 		| Beschreibung 				|
|---------------|---------------|---------------------------------------|
| id 		| INT (PK, AI) 	| Eindeutige Projekt-ID 		|
| user_id 	| INT (FK) 	| Besitzer des Projekts (`users.id`) 	|
| title 	| VARCHAR(200) 	| Projekttitel 				|
| description 	| TEXT 		| Projektbeschreibung 			|
| created_at 	| DATETIME 	| Erstellungsdatum 			|

### Tabelle: `links`
| Feldname 	| Typ 		| Beschreibung 				|
|---------------|---------------|---------------------------------------|
| id 		| INT (PK, AI) 	| Eindeutige Link-ID 			|
| url 		| TEXT 		| URL 					|
| title 	| VARCHAR(200) 	| Linktitel 				|
| description 	| TEXT 		| Linkbeschreibung 			|
| created_at 	| DATETIME 	| Erstellungsdatum 			|

### Tabelle: `project_links`
| Feldname 	| Typ 			| Beschreibung 			|
|---------------|-----------------------|-------------------------------|
| project_id 	| INT (FK) 		| Projekt-ID (`projects.id`) 	|
| link_id 	| INT (FK) 		| Link-ID (`links.id`) 		|
| PRIMARY KEY 	| (project_id, link_id) | Eindeutige Kombination 	|

---

## 7. Validierungsregeln

- **URL-Prüfung**:
 - Exakte Übereinstimmung: Verhindert Doppelanlage.
 - Teilübereinstimmung: Gibt Warnung aus.
- **Titel & Beschreibung**:
 - Pflichtfelder bei Erstellung.
- **Benutzerrechte**:
 - API validiert Zugriff anhand der Benutzerrolle und -ID.

---

## 8. Offene Punkte

- Entscheidung über Authentifizierungsverfahren (JWT oder Session).
- Entscheidung, ob Soft-Delete (Archivierung) oder Hard-Delete für Projekte/Links verwendet wird.
- UI-Design des C#-Clients.
- Definition der API-Endpunkte und Parameter (separates API-Dokument erforderlich).

---

