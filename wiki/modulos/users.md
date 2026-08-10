---
tipo: modulo
estado: activo
fuentes: [docs/especificacion-proyecto.md, docs/adr/0006-keycloak-en-lugar-de-auth0-o-auth-propio.md, docker/keycloak/realms/kalma-realm.json]
actualizado: 2026-07-27
---

# Módulo: users

## Resumen
Autenticación (delegada a Keycloak, [[decisiones/0006-keycloak|ADR-0006]]) y autorización
(roles de plataforma) para toda la app. Se llama `users` y no `auth` porque su alcance va
más allá de verificar identidad — incluye roles y, potencialmente, perfil.

## Detalle

Entidades propias: [[entidades/user]] (delgada, ver nota abajo), [[entidades/role]] (ahora
realm role en Keycloak).

Con Keycloak como identity provider, este módulo en el backend queda mayormente como
**autorización**: interpretar el rol que trae el JWT y aplicar las reglas de acceso
(`@PreAuthorize` en Spring Security), no gestionar contraseñas ni sesiones — eso lo resuelve
Keycloak.

### Estado de implementación (2026-07-27)

El realm ya existe como **configuración declarativa versionada** en
`docker/keycloak/realms/kalma-realm.json` — no se configura nada a mano en la consola:

| Elemento | Valor |
|---|---|
| Realm | `kalma` |
| Realm roles | `user` (por defecto vía `default-roles-kalma`), `admin`, `supervisor`, `support` |
| Cliente backend | `planfinanzas-backend` — bearer-only, solo valida JWT, no inicia flujos |
| Cliente frontend | `planfinanzas-frontend` — público, Authorization Code + PKCE (S256) |
| Cliente dev CLI | `planfinanzas-dev-cli` — público, password grant. **Solo desarrollo local**, no debe replicarse en producción |
| Protecciones activas | Brute force protection, registro con email como username, reset de contraseña |

> **Trampas conocidas del import de realm**:
> 1. Al declarar `realmRoles` explícitos en un usuario, Keycloak **no** le asigna además el
>    compuesto `default-roles-kalma`. Sin él, el usuario carece de `view-profile`/`manage-account`
>    del cliente `account` y la API de cuenta responde 401 aunque el login funcione. Hay que
>    listarlo explícitamente.
> 2. El campo `description` de un cliente es `varchar(255)` en el esquema de Keycloak. Una
>    descripción más larga hace que el contenedor **falle al arrancar en loop** con
>    `value too long for type character varying(255)` — el error no menciona qué campo, así que
>    cuesta ubicarlo. Las justificaciones largas van en el README, no en el JSON.
> 3. La estrategia de import es `IGNORE_EXISTING`: si el realm ya existe, el JSON **no se
>    vuelve a leer**. Aplicar cambios exige `docker compose down -v && docker compose up -d`.

### Diseño del login

**Decidido (2026-07-27)**: la pantalla de login lleva la identidad visual de Kalma mediante un
**tema personalizado de Keycloak** (plantillas + CSS propias), no un formulario propio en
Next.js contra el password grant. Así las contraseñas nunca pasan por la aplicación y se
conservan MFA, login social y políticas de contraseña sin escribir lógica de auth. El costo
es que la URL de login vive en otro host — se mitiga sirviendo Keycloak desde un subdominio
propio (ej. `auth.<dominio>`). Puede ameritar su propia ADR cuando arranque el frontend.

### Roadmap de roles (fuera del MVP, en orden)
1. Rol de asesor financiero de solo lectura, vía consentimiento explícito del usuario.
2. Relaciones de hogar compartido entre usuarios — resuelto arquitectónicamente como un
   mecanismo de relación/concesión entre usuarios, no como más roles ni permisos
   granulares (ver [[entidades/role]]).

## Requerimientos funcionales

Los RF de identidad **se cumplen vía Keycloak**, no implementándolos en el backend — el
enunciado original ("con email y contraseña") describe la capacidad del usuario, no dónde
vive el código:

- RF-US-01: registrar usuario. → registro de Keycloak, con email como username. Ya habilitado.
- RF-US-02: autenticarse. → Authorization Code + PKCE contra Keycloak. Ya habilitado.
- RF-US-03: cerrar sesión. → endpoint de logout de Keycloak.
- RF-US-04: recuperar/restablecer contraseña. → flujo propio de Keycloak, ya habilitado
  (requiere configurar SMTP para que llegue el correo).
- RF-US-05: editar datos básicos de perfil. → account console de Keycloak, ya funcional.
- RF-US-06: aceptación explícita de la política de tratamiento de datos antes de usar la app.
  → **no lo cubre Keycloak**; se implementa en el backend vía [[entidades/consent-record]].
- RF-US-07: `admin` puede asignar/cambiar el rol de un usuario. → Admin REST API de Keycloak.
- RF-AD-01: `admin`/`supervisor` gestionan catálogos sin ver montos financieros de los usuarios.
- RF-AD-02: `support` tiene acceso limitado y auditado, solo para resolución de incidencias.

## Relaciones
- Overview: [[overview]]
- Entidades: [[entidades/user]], [[entidades/role]]
- Módulo relacionado: [[modulos/compliance]] (consentimiento, auditoría de accesos de `support`/`supervisor`)
- Decisión: [[decisiones/0006-keycloak]]

## Preguntas abiertas / pendientes
- ¿Hace falta una tabla de extensión de perfil propia (`User`) además de Keycloak? Ver [[entidades/user]] y [[pendientes]].
- Configurar SMTP en el realm para que RF-US-04 (reset de contraseña) entregue correos de verdad.
- Construir el tema personalizado de Keycloak cuando arranque el frontend.
