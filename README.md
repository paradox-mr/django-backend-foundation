# Django Backend Foundation

A reusable foundation for building modular, scalable, and maintainable backend applications with Django.

## Overview

**Django Backend Foundation** is an initial backend project structure designed to serve as a starting point for future software systems.

The goal is to establish a clean, secure, and extensible technical foundation that can be adapted to different application requirements without rebuilding the core infrastructure from scratch.

This repository is intended to be reused as the starting point for larger projects, including modular enterprise management systems.

## Technology Stack

| Component | Technology |
|---|---|
| Programming Language | Python 3.14 |
| Backend Framework | Django 6.1 |
| Database | MySQL 8.4 |
| Database Driver | mysqlclient |
| Containerization | Docker |
| Container Orchestration | Docker Compose |
| Production Application Server | Gunicorn |
| Version Control | Git |

## Architecture

The intended architectural direction is a **Modular Monolith**.

This approach keeps the application within a single deployable system while allowing its functionality to be organized into independent, maintainable modules.

It provides a practical foundation for future expansion without introducing the operational complexity of microservices prematurely.

## Current Foundation

The repository currently includes:

- Initial Django project structure.
- Custom User Model.
- MySQL database integration.
- Docker-based development environment.
- Separate development and production Docker configurations.
- Environment-based configuration.
- File-based secret management.
- Basic container security configurations.
- Git and Docker ignore configurations.

## Project Structure

```text
django-backend-foundation/
│
├── accounts/
│   ├── migrations/
│   ├── models.py
│   └── apps.py
│
├── config/
│   ├── settings.py
│   ├── urls.py
│   ├── asgi.py
│   └── wsgi.py
│
├── project-secrets/       # Outside the repository
│
├── Dockerfile
├── compose.yaml
├── compose.prod.yaml
├── requirements.txt
├── manage.py
├── .env.example
├── .gitignore
└── .dockerignore
```

## Development Environment

The development environment uses Docker Compose.

### Prerequisites

- Docker Desktop
- Docker Compose
- Git

### Configuration

Create the required secret files outside the repository:

```text
project-secrets/
├── django_secret_key.txt
├── mysql_root_password.txt
└── mysql_app_password.txt
```

The `project-secrets` directory is expected to be located alongside the repository directory.

The secret files must contain their respective secret values as plain text, without variable names or prefixes.

### Start the Application

Build and start the development environment:

```bash
docker compose up --build -d
```

Check the running containers:

```bash
docker compose ps
```

Run Django database migrations:

```bash
docker compose exec web python manage.py migrate
```

Run Django system checks:

```bash
docker compose exec web python manage.py check
```

The development server is available at:

```text
http://127.0.0.1:8000/
```

## Production Configuration

A separate production Compose configuration is provided:

```bash
docker compose -f compose.yaml -f compose.prod.yaml config
```

This configuration establishes a separate production-oriented container setup.

It is a starting point and requires deployment-specific configuration before production use, including allowed hosts, HTTPS, reverse proxy configuration, and operational security settings.

## Security Considerations

Security-related decisions incorporated into the initial foundation include:

- Secrets are not stored in the Git repository.
- Sensitive configuration is provided through environment variables or secret files.
- Database access is restricted to the internal Docker network.
- Application containers run as a non-root user.
- Development and production configurations are separated.
- Unnecessary Linux capabilities are dropped where applicable.
- Sensitive and generated files are excluded from version control and Docker build contexts.

## Project Status

**Status: Initial Foundation**

This repository represents the initial technical foundation, not a completed backend platform.

Authentication workflows, authorization policies, business modules, APIs, automated tests, logging, monitoring, and other application-level capabilities will be introduced as the requirements of future projects become clear.

## Intended Use

This foundation is intended to be adapted and extended for:

- Enterprise Management Systems
- Internal Business Applications
- Workflow Management Platforms
- Modular Django Backend Projects

## License

No open-source license has been assigned yet.

Unless a license is added, all rights are reserved by the repository owner.