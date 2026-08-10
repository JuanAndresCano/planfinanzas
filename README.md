# Kalma (nombre provisional) — App de Finanzas Personales

Aplicación de finanzas personales para el mercado colombiano: control de ingresos, gastos, créditos e inversiones, con foco educativo (estados financieros personales) y cumplimiento normativo desde el diseño.

> El nombre "Kalma" es un candidato de trabajo, pendiente de confirmar dominio y antecedentes marcarios — ver [pendientes de la wiki](wiki/pendientes.md).

## Qué hace

- Registro de ingresos (opcional) desde múltiples fuentes catalogadas.
- Registro de gastos categorizados (fijos y variables).
- Gestión de créditos con amortización real y abonos a capital separados de la cuota.
- Gestión de inversiones con seguimiento de rendimiento esperado vs. real.
- Catálogo de bancos y productos financieros colombianos.
- Estados financieros personales: Estado de Resultados, Flujo de Efectivo, Balance General, desglose de gasto por categoría y estimación de capacidad de ahorro/inversión.
- Cumplimiento de la Ley 1581 de 2012 (habeas data) desde el diseño, no como añadido posterior.

## Estado actual

Backend con su esqueleto ya en pie: Spring Boot 4 + Spring Modulith con los 8 módulos de negocio y verificación automática de sus límites. Todavía no hay lógica de negocio ni frontend. La base de decisiones y requerimientos está cerrada (ver Documentación abajo).

## Desarrollo local

Requisitos: Docker, y JDK 25 (se recomienda [SDKMAN](https://sdkman.io): `sdk install java 25-tem`).

```bash
# 1. Levantar PostgreSQL + Keycloak
docker compose up -d

# 2. Compilar y correr los tests del backend
cd backend && ./gradlew test
```

| Servicio | URL | Credenciales |
|---|---|---|
| PostgreSQL | `localhost:5432` | `planfinanzas` / `planfinanzas` |
| Keycloak (consola admin) | http://localhost:8081 | `admin` / `admin` |
| Realm de la aplicación | http://localhost:8081/realms/kalma | usuarios de prueba: `dev@kalma.local` / `dev`, `admin@kalma.local` / `admin` |

El realm `kalma` se importa automáticamente desde [`docker/keycloak/realms/`](docker/keycloak/realms/) con sus 4 roles y sus clientes ya configurados — no hace falta configurar nada a mano en la consola.

> Estas credenciales son **solo para desarrollo local**. Copiá [`.env.example`](.env.example) a `.env` si querés cambiarlas.

> **Al editar el realm**: Keycloak importa con estrategia `IGNORE_EXISTING`, así que si el realm ya existe **no vuelve a leer el JSON**. Para aplicar cambios hay que recrear el volumen: `docker compose down -v && docker compose up -d` (se pierden los usuarios creados a mano; los del JSON vuelven solos).

### Obtener un token para probar la API

Mientras no exista el frontend, se puede pedir un token con el cliente
`planfinanzas-dev-cli`. Las credenciales de prueba son las de la tabla de arriba.

> Correr esto en la terminal de **WSL/Linux**, no en PowerShell: en Windows `curl` es un
> alias de `Invoke-WebRequest`, con sintaxis distinta, y falla de forma confusa.

```bash
curl -s -X POST http://localhost:8081/realms/kalma/protocol/openid-connect/token \
  -d client_id=planfinanzas-dev-cli \
  -d username=dev@kalma.local \
  -d password=dev \
  -d grant_type=password
```

Para guardarlo en una variable y usarlo contra la API (requiere `jq`:
`sudo apt install jq`):

```bash
TOKEN=$(curl -s -X POST http://localhost:8081/realms/kalma/protocol/openid-connect/token \
  -d client_id=planfinanzas-dev-cli \
  -d username=dev@kalma.local \
  -d password=dev \
  -d grant_type=password | jq -r .access_token)

curl -H "Authorization: Bearer $TOKEN" http://localhost:8080/...
```

### Alternativa: Postman / Insomnia

Postman maneja OAuth2 nativamente y renueva el token solo, así que es más cómodo que
`curl` para explorar la API. En la pestaña **Authorization** del request o de la
colección:

| Campo | Valor |
|---|---|
| Type | OAuth 2.0 |
| Grant type | Password Credentials |
| Access Token URL | `http://localhost:8081/realms/kalma/protocol/openid-connect/token` |
| Client ID | `planfinanzas-dev-cli` |
| Client Secret | *(vacío — es un cliente público)* |
| Username / Password | los usuarios de prueba de la tabla de arriba |

Con **Get New Access Token** obtenés el token y Postman lo adjunta como header
`Authorization: Bearer` en cada request de la colección.

> `planfinanzas-dev-cli` existe **únicamente** en este realm de desarrollo. Es el único
> cliente con *password grant* habilitado, porque ese flujo expone la contraseña en texto
> plano y OAuth 2.1 lo elimina del estándar. Los usuarios reales entran por
> `planfinanzas-frontend` con Authorization Code + PKCE, que sigue rechazando password
> grant a propósito. Este cliente no debe replicarse en el realm de producción.

## Clientes de Keycloak

| Cliente | Tipo | Flujo | Para qué |
|---|---|---|---|
| `planfinanzas-backend` | Confidencial, bearer-only | Ninguno — solo valida JWT | La API de Spring Boot como OAuth2 Resource Server |
| `planfinanzas-frontend` | Público | Authorization Code + PKCE | La web Next.js y, a futuro, la app móvil |
| `planfinanzas-dev-cli` | Público | Password grant | **Solo desarrollo local**: probar la API con curl/Postman |

## Stack tecnológico

| Componente | Tecnología |
|---|---|
| Backend | Java + Spring Boot + Spring Modulith (monolito modular) |
| Base de datos | PostgreSQL |
| Autenticación | Keycloak (OAuth2/OIDC) |
| Frontend web | Next.js + TypeScript + React |
| Frontend móvil (futuro) | React Native |
| Monitoreo | Spring Boot Actuator + Micrometer + Prometheus + Grafana |
| Hosting | VPS autogestionado (Hetzner) |
| Reverse proxy | nginx |

## Arquitectura

- **Monolito modular**, no microservicios — sin driver organizacional ni de escala que los justifique hoy.
- 8 módulos de negocio (Spring Modulith): `users`, `income`, `expenses`, `credits`, `investments`, `banking`, `compliance`, `reporting` — con límites verificados automáticamente (`ApplicationModules.verify()`).
- Cada decisión de arquitectura está documentada como ADR, con contexto, alternativas consideradas y consecuencias — ver [`docs/adr/`](docs/adr/README.md).

## Documentación

- [Especificación del proyecto](docs/especificacion-proyecto.md) — misión, visión, alcance del MVP, roles, modelo de datos, marco legal.
- [ADRs](docs/adr/README.md) — decisiones de arquitectura con su razonamiento completo.
- [Requerimientos funcionales](docs/requisitos-funcionales.md) — borrador de RF por módulo.
- [`wiki/`](wiki/overview.md) — base de conocimiento interconectada (Obsidian), con una página por módulo, entidad y decisión, más un glosario y una vista centralizada de pendientes.

## Roadmap (fuera del MVP)

1. Hogares/presupuestos compartidos entre varios usuarios.
2. Rol de asesor financiero de solo lectura, vía consentimiento explícito.
3. Captura de facturas por cámara + extracción automática de datos (OCR).
4. Insights avanzados sobre patrones de gasto.
5. Integración con Open Finance / APIs bancarias reales.
