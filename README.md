# Elevate Jobs Portal

A Nepal-focused job portal with a static preview and a Java/JSP full-stack application. The full-stack app is the production path: it uses Tomcat, MySQL, server-side sessions, and PBKDF2 password hashing.

## Run the static preview

From this directory, start a local file server:

```powershell
py -m http.server 8000
```

Open <http://localhost:8000>. The static preview supports local candidate registration and browsing, but it does not connect to MySQL. Browser storage is not a secure authentication system. Admin sign-in and live candidate records are available only from the full-stack app.

## Run the full-stack app with Docker

1. Copy `.env.example` to `.env` and set unique values for the database passwords and the first administrator’s name, username, and password. Use at least 12 characters for the administrator password. Keep `.env` private; it is ignored by Git.
2. Start the app from this directory:

   ```powershell
   docker compose up --build -d
   ```

3. Open <http://localhost:8080> and go to Admin Login.

On first startup, the application creates the configured administrator if that username is not already present. Admin passwords are stored with PBKDF2. Existing legacy admin passwords are hashed after a successful login. Password changes require the current password and a new password of at least 12 characters.

The database container loads `database/production_init.sql` when its data volume is first created. The application initializer also ensures tables and jobs exist. Existing database volumes are preserved.

## Build a WAR without Docker

Use JDK 21 and Apache Ant, then run:

```powershell
ant dist
```

The WAR is written to `dist/JobsPortal.war`. Deploy it to Tomcat 11 with MySQL configured through environment variables described in `.env.example`.

## Project layout

- Root HTML, `modern-style.css`, and `modern-script.js`: static preview.
- `src/java`: Jakarta servlets, models, database access, authentication, and configuration.
- `web`: JSP pages and assets packaged into the full-stack WAR.
- `database`: schema and initial job data. `jobsportal_backup.sql` is retained as a legacy backup and is not loaded automatically.
- `admin`: static preview routes; production admin pages are under `web/admin`.
- `docker-compose.yml`, `Dockerfile`, and `docker-entrypoint.sh`: container deployment.

## Key workflows

Candidates can register, search jobs, apply, view application status, and update their profile. Administrators can manage jobs, candidates, applications, messages, and account settings. Candidate and administrator routes use separate server-side session roles in the full-stack deployment.

Support: [shahmuskan716@gmail.com](mailto:shahmuskan716@gmail.com) · [+977 9824751001](https://wa.me/9779824751001)
