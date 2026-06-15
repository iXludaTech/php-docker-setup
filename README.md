# PHP Docker Setup

> A modern PHP 8.3 development environment powered by Docker — batteries included.

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Built and maintained by [iXluda-Tech](https://github.com/iXludaTech).

---

## Stack

| Service      | Technology                          |
|--------------|-------------------------------------|
| Web Server   | Nginx (latest)                      |
| PHP          | 8.3 FPM with OPcache + Xdebug       |
| Database     | MySQL 8.0                           |
| Cache        | Redis 7 Alpine                      |
| DB Admin     | Adminer                             |
| Dependency   | Composer 2                          |
| Runtime      | Node.js 20 + npm                    |
| Process Ctrl | Supervisor                          |

## Prerequisites

- [Docker](https://docs.docker.com/get-docker/) (>= 24.x)
- [Docker Compose](https://docs.docker.com/compose/install/) (v2, built into Docker Desktop)
- Git

## Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/iXludaTech/php-docker-setup.git
cd php-docker-setup

# 2. Configure environment (optional — defaults work out of the box)
cp .env .env.local   # or edit .env directly

# 3. Build and start
docker compose up -d

# 4. Verify
curl http://localhost
# → Hello, I am iXluda-Tech
```

Open **http://localhost** in your browser. Your application code lives in `./application/`.

## Services

### Application — `http://localhost:80`

Nginx + PHP 8.3 FPM. Mount your PHP project in `./application/`. The web root is `./application/public/`.

### MySQL — `localhost:33069`

| User   | Password  | Database |
|--------|-----------|----------|
| root   | password  | my_db    |
| user1  | password  | my_db    |

Connect with any MySQL client using the external port `33069`.

### Adminer — `http://localhost:8080`

Lightweight database management UI. Auto-connected to MySQL.

### Redis — internal only

Available to the application container at hostname `application_cache` on port `6379`.

## Environment Variables

Copy `.env` to `.env.local` and adjust as needed:

| Variable           | Default            | Description                      |
|--------------------|--------------------|----------------------------------|
| `APP_ENV`          | `local`            | Application environment          |
| `APP_DEBUG`        | `true`             | Enable debug mode                |
| `APP_PORT`         | `80`               | Host port for the web server     |
| `DB_DATABASE`      | `my_db`            | MySQL database name              |
| `DB_USERNAME`      | `user1`            | MySQL application user           |
| `DB_PASSWORD`      | `password`         | MySQL application password       |
| `DB_ROOT_PASSWORD` | `password`         | MySQL root password              |
| `DB_EXTERNAL_PORT` | `33069`            | Host port for MySQL              |
| `ADMINER_PORT`     | `8080`             | Host port for Adminer            |
| `XDEBUG_MODE`      | `off`              | Xdebug mode (`debug`, `profile`) |

## Usage

### Start / Stop

```bash
docker compose up -d          # start in background
docker compose stop           # stop containers
docker compose down           # stop and remove containers
docker compose down -v       # stop and remove volumes (⚠️ destroys DB data)
```

### View Logs

```bash
docker compose logs -f                    # all services
docker compose logs -f application        # web server only
docker compose logs -f application_db     # database only
```

### Rebuild

```bash
docker compose build --no-cache
docker compose up -d
```

### Run Composer

```bash
docker compose exec application composer install
docker compose exec application composer require laravel/sail
```

### Run Artisan (Laravel)

```bash
docker compose exec application php artisan migrate
docker compose exec application php artisan make:controller UserController
```

### Run npm

```bash
docker compose exec application npm install
docker compose exec application npm run build
```

### Run Node Scripts

```bash
docker compose exec application node script.js
```

### Access MySQL CLI

```bash
docker compose exec application_db mysql -u root -p
```

### Access Redis CLI

```bash
docker compose exec application_cache redis-cli
```

### Open Shell

```bash
docker compose exec application bash
```

## Xdebug

Enable Xdebug by setting `XDEBUG_MODE=debug` in `.env`, then restart:

```bash
docker compose up -d
```

Configure your IDE to listen on port `9000` (PHP's default) or `9003` (IDE default). The container uses PHP 8.3's built-in Xdebug 3 with the following default settings:

- `xdebug.mode=debug`
- `xdebug.start_with_request=trigger`
- `xdebug.client_host=host.docker.internal`

## Project Structure

```
php-docker-setup/
├── .env                 # Environment configuration
├── .gitignore
├── Dockerfile           # PHP 8.3 + Nginx + Node.js image
├── docker-compose.yml   # Service orchestration
├── README.md
├── application/         # Your PHP application
│   ├── public/          # Web root (index.php)
│   └── ...
└── docker/
    ├── default          # Nginx site configuration
    ├── init.sh          # Container entrypoint
    ├── php-fpm.conf     # PHP-FPM global config
    └── supervisord.conf # Supervisor configuration
```

## Troubleshooting

### Port 80 already in use

Change the host port in `.env`:
```env
APP_PORT=8081
```
Then access at `http://localhost:8081`.

### Permission issues

Files created inside the container (e.g., by Composer or Artisan) may be owned by `root`. Run commands with the `-u` flag:

```bash
docker compose exec -u www-data application composer install
```

### Container won't start

Check logs:
```bash
docker compose logs application
```

### Database connection refused

The MySQL container takes a moment to initialize on first run. Wait 20–30 seconds, or check its health:

```bash
docker compose ps
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing`)
5. Open a Pull Request

## License

MIT &copy; [iXluda-Tech](https://github.com/iXludaTech)
