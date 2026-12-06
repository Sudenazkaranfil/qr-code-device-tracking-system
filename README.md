# QR Code Device Tracking System

A web app that records who uses which device in a research laboratory, and when. Every device has a
QR code; scanning it opens the device's page, the user enters their e-mail, and the system logs the
start or end of their usage session. Lab admins see the full usage history in a password-protected
panel and get an e-mail on every check-in / check-out.

> **Project context:** Built in Feb–May 2025 for the **KUYAM Research Laboratory, Kütahya Health
> Sciences University**, and deployed on Render.

## Why

Shared lab equipment needs a usage log (who used the device, from when to when) for accountability,
maintenance and scheduling. Paper sign-in sheets are easy to forget and hard to search. A QR code on
each device turns check-in / check-out into a few seconds on the user's own phone, with no app to
install.

## Features

- **QR check-in / check-out:** each QR code opens `/cihaz/<device_id>`; the user enters their e-mail.
- **Automatic session handling** per device:
  - nobody is using the device → a new session starts;
  - the same user scans again → their session ends (check-out);
  - a different user scans → the previous session is closed and a new one starts.
- **Registered users only:** e-mails not in the `users` table are rejected.
- **Admin panel:** login-protected list of all sessions (user, device, start, end), newest first.
- **E-mail notifications** to the admin on every check-in / check-out (optional, via SMTP).
- **Health check** endpoint `/ping` (used with an uptime monitor to keep the free Render instance awake).
- **QR code generator** script for all devices.

## Tech stack

Python · Flask · PostgreSQL (psycopg2) · Jinja2 templates (HTML + CSS) · qrcode · smtplib ·
gunicorn · Render

## Architecture

```mermaid
flowchart LR
    QR[QR code on device] -->|scan| P[Phone browser<br/>/cihaz/&lt;id&gt;]
    P -->|e-mail| F[Flask app<br/>app.py]
    F <--> DB[(PostgreSQL<br/>users · devices · device_tracking)]
    F -->|SMTP| M[Admin e-mail<br/>notification]
    A[Admin browser] -->|login| F
    F -->|/admin| A
```

Database tables (see [`schema.sql`](schema.sql)):

| Table | Purpose |
|---|---|
| `users` | registered lab users (e-mail) |
| `devices` | device id (the number in the QR code) and name |
| `device_tracking` | one row per usage session; `usage_end IS NULL` means the device is in use |

## Screenshots

| Device page (after scanning) | Confirmation |
|---|---|
| ![Device page](docs/screenshots/device_entry.png) | ![Thanks](docs/screenshots/thanks.png) |
| **Admin login** | **Admin panel** |
| ![Admin login](docs/screenshots/admin_login.png) | ![Admin panel](docs/screenshots/admin_panel.png) |

## Setup (local)

Requirements: Python 3.10+ and PostgreSQL.

```bash
git clone https://github.com/Sudenazkaranfil/qr-code-device-tracking-system
cd qr-code-device-tracking-system
python -m venv .venv && source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
cp .env.example .env                                     # then fill in the values
```

**Configuration (`.env`).** All settings come from environment variables; see
[`.env.example`](.env.example).

| Variable | Required | Description |
|---|---|---|
| `DB_URL` | yes | PostgreSQL connection string |
| `SECRET_KEY` | yes | Flask session secret (`python -c "import secrets; print(secrets.token_hex(32))"`) |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | yes | admin panel login; `ADMIN_EMAIL` also receives notifications |
| `EMAIL_ADDRESS`, `EMAIL_PASSWORD`, `EMAIL_HOST`, `EMAIL_PORT` | no | SMTP account for notifications (if unset, check-ins still work and the failure is logged) |
| `DB_SSLMODE` | no | `require` (default, Render) or `disable` (local PostgreSQL without SSL) |
| `FLASK_DEBUG`, `HOST`, `PORT` | no | local dev server only; debug is off by default |
| `QR_BASE_URL` | no | base URL used by `generate_qr.py` |

The app refuses to start if a required variable is missing.

**Database.** Create the tables, then add users and devices (the app has no screen for that):

```bash
psql "$DB_URL" -f schema.sql
psql "$DB_URL" -c "INSERT INTO users (email) VALUES ('researcher@example.com');"
psql "$DB_URL" -c "INSERT INTO devices (device_id, device_name) VALUES (1, 'Centrifuge');"
```

**QR codes.** One PNG per device in `qr_codes/` (file name = device id):

```bash
python generate_qr.py --base-url http://localhost:5001/cihaz --count 10
```

**Run locally:**

```bash
python app.py            # http://127.0.0.1:5001  (set FLASK_DEBUG=1 for debug mode)
```

## Deployment (Render)

- Create a **Web Service** from this repo and a **PostgreSQL** database on Render.
- Build command: `pip install -r requirements.txt`
- Start command: `gunicorn app:app`
- Add the environment variables from `.env.example` in the service's *Environment* settings
  (`DB_URL` = the database's connection string; keep `DB_SSLMODE=require`).
- Run `schema.sql` once against the Render database, then generate the QR codes with the service URL:
  `python generate_qr.py --base-url https://<your-service>.onrender.com/cihaz`.
- Optional: point an uptime monitor at `/ping` so the free instance doesn't sleep.

## Notes and limitations

- Users and devices are managed directly in the database (no admin UI for them).
- Users identify themselves by e-mail only (no per-user password), which fits a trusted lab setting but
  is not strong authentication.
- A single admin account, configured through environment variables.

---

## 🇹🇷 Türkçe

Araştırma laboratuvarındaki cihazların kim tarafından ve ne zaman kullanıldığını kaydeden bir web
uygulaması. Her cihazın üzerinde bir QR kod bulunur. Kullanıcı kodu okutup e-posta adresini girer,
sistem de kullanım başlangıcını veya bitişini kaydeder. Yöneticiler tüm kullanım geçmişini şifreli bir
panelde görür ve her giriş/çıkışta e-posta bildirimi alır.

**Proje bağlamı:** Şubat–Mayıs 2025 arasında **Kütahya Sağlık Bilimleri Üniversitesi KUYAM Araştırma
Laboratuvarı** için geliştirildi ve Render üzerinde yayınlandı.

**Özellikler:** QR kod ile cihaz girişi/çıkışı; aynı kullanıcı tekrar okutursa çıkış, farklı kullanıcı
okutursa önceki oturumun kapatılıp yeni girişin kaydedilmesi; sadece kayıtlı kullanıcıların kabulü;
şifre korumalı yönetici paneli; yöneticiye e-posta bildirimi; tüm cihazlar için QR kod üretme betiği.

**Teknolojiler:** Python, Flask, PostgreSQL, HTML + CSS, qrcode, gunicorn, Render.

**Kurulum (kısaca):**
1. `pip install -r requirements.txt`
2. `.env.example` dosyasını `.env` olarak kopyalayıp değerleri doldurun (`DB_URL`, `SECRET_KEY`,
   `ADMIN_EMAIL`, `ADMIN_PASSWORD` zorunlu).
3. Veritabanını oluşturun: `psql "$DB_URL" -f schema.sql`, ardından kullanıcıları ve cihazları SQL
   ile ekleyin.
4. QR kodlarını üretin: `python generate_qr.py --base-url <uygulama adresi>/cihaz`
5. Çalıştırın: `python app.py` (yerel) veya Render'da `gunicorn app:app`.

Ayrıntılar için yukarıdaki İngilizce bölüme bakın.
