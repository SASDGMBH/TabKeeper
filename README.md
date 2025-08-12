# TabKeeper
TabKeeper is a Windows client that helps you organize and manage browser tabs, project links, and related notes in a personal database. It connects to a secure PHP API with MySQL backend, supports multiple users, and enables fast access, filtering, and categorization of your saved resources.



TabKeeper/
├─ client/
│  └─ cs/                         # Windows UI (C#, VS2022)
│     ├─ src/                     # C# sources (Forms/Views, ViewModels, Services, etc.)
│     │  ├─ Views/
│     │  ├─ ViewModels/
│     │  ├─ Services/
│     │  └─ Utilities/
│     ├─ assets/                  # Icons, Images, Fonts
│     ├─ tests/                   # Unit-/Integration-Tests (xUnit/NUnit/MSTest)
│     ├─ TabKeeper.sln
│     ├─ appsettings.json         # keine Secrets! (Secrets in user-secrets / .env.local)
│     └─ README.md
│
├─ server/                        # PHP Middleware (NetBeans, Composer)
│  ├─ public/                     # Web root (index.php, assets, .htaccess)
│  ├─ src/
│  │  ├─ Controllers/
│  │  ├─ Models/
│  │  ├─ Services/
│  │  ├─ Middlewares/
│  │  └─ Routes/                  # wenn du Routen kapseln willst
│  ├─ config/                     # PHP Konfiguration (ohne Secrets)
│  ├─ bootstrap/                  # Autoload/DI/Bootstrap
│  ├─ docs/                       # API-Doku (Markdown/HTML) – “Backend-APIs mit PHP dokumentieren”
│  ├─ tests/
│  ├─ composer.json
│  ├─ composer.lock               # wird versioniert
│  ├─ .env.example                # Vorlage, echte .env bleibt ignoriert
│  └─ README.md
│
├─ db/
│  ├─ migrations/                 # versionierte SQL-Migrationen (YYYYMMDDHHMM__desc.sql)
│  ├─ seeds/                      # optionale Seed-Daten
│  ├─ schema/                     # referenzielle Schemadateien/Diagramme
│  ├─ scripts/                    # DBeaver-/Admin-Skripte (ohne Dumps)
│  ├─ docs/                       # DB-Doku (Konventionen, Naming, Indizes)
│  └─ dumps/                      # lokale Exporte (in .gitignore)
│
├─ docs/                          # Projektweite Doku (Architektur, ADRs, HowTos)
├─ tools/                         # Dev-Tools, Helper-Skripte (ohne Secrets)
├─ .gitignore
├─ .editorconfig                  # einheitlicher Code-Style über CS/PHP
├─ .gitattributes
└─ README.md
