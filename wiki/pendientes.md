---
tipo: pendientes
estado: activo
fuentes: [docs/especificacion-proyecto.md, docs/requisitos-funcionales.md]
actualizado: 2026-07-27
---

# Pendientes

## Resumen
Vista centralizada de decisiones aplazadas, preguntas abiertas y tareas para la próxima sesión. No duplica el detalle — cada ítem enlaza a la página donde vive la discusión completa. Se actualiza en cada Ingest y al cierre de cada sesión de trabajo (ver Workflow: Lint en `wiki/CLAUDE.md`).

## Detalle

### Decisiones de producto/arquitectura pendientes
- **Separar el realm de producción del de desarrollo — BLOQUEANTE antes de aprovisionar el VPS.** Hoy `docker/keycloak/realms/kalma-realm.json` contiene usuarios de prueba con contraseñas en texto plano y el cliente `planfinanzas-dev-cli` con password grant. Si ese archivo se usa tal cual en un servidor público, esas credenciales funcionan de verdad. La mitigación actual es solo documental (notas en README y compose) y eso **no alcanza** para producción. Lo que hace falta:
  - Realm de producción aparte, **sin** usuarios sembrados y **sin** `planfinanzas-dev-cli`.
  - Credenciales de admin inyectadas por variables de entorno o un vault, nunca desde un archivo del repo.
  - Que el `docker-compose.yml` actual quede marcado inequívocamente como solo-desarrollo, y que el despliegue use uno distinto.
  - Revisar también las credenciales por defecto de PostgreSQL y del admin de Keycloak (`admin`/`admin`) — ver el checklist de [[decisiones/0004-vps-autogestionado]].
- Nombre definitivo del proyecto (candidato: Kalma) — pendiente dominio `.co`/`.app` y antecedentes marcarios SIC. Ver [[overview]].
- Esqueleto del frontend (Next.js) — todavía no existe `frontend/`.
- ¿Se agregan reportes adicionales a los cuatro ya definidos en [[modulos/reporting]]?
- Selección de proveedor de OCR cuando se aborde esa funcionalidad (Textract, Google Document AI, Tesseract u otro).
- Diseño detallado de UI/UX.
- ¿Ambiente de staging aparte? Analizado 2026-07-27: **todavía no** — sin usuarios reales, `develop` + entorno local cumplen. El driver aparece con usuarios en producción. La config ya está lista (variables de entorno, no ramas).
- ¿Combinar esta wiki con Jira para trackear tareas, o mantener `pendientes.md` como único lugar mientras el proyecto sea de un solo desarrollador? (discutido 2026-07-13 — recomendación: aplazar Jira, sin driver de equipo todavía).

**Resueltas recientemente:**
- ~~Sistema de permisos: ¿4 roles fijos o `Permission` granular?~~ → resuelto 2026-07-13: no hace falta `Permission`; hogares compartidos se resuelven con un mecanismo de relación/concesión aparte, no con más roles. Ver [[entidades/role]].
- ~~¿Auth propio, Auth0/Clerk, o Keycloak?~~ → resuelto 2026-07-13: Keycloak autogestionado. Ver [ADR-0006](../docs/adr/0006-keycloak-en-lugar-de-auth0-o-auth-propio.md).
- ~~Estructura concreta de paquetes dentro de Spring Modulith~~ → resuelto 2026-07-20: API pública en la raíz del paquete de cada módulo + subpaquete `internal/` (convención idiomática de Modulith; la alternativa hexagonal `api/domain/infrastructure` exigiría `@NamedInterface` en cada módulo y pelea con los defaults del framework).
- ~~Esqueleto inicial del repo~~ → resuelto 2026-07-27: `backend/` con Spring Boot 4.1 + Modulith 2.1 y los 8 módulos; `docker-compose.yml` con Postgres 18 + Keycloak 26.7. Falta `frontend/`.
- ~~¿Login propio en Next.js o pantalla de Keycloak?~~ → resuelto 2026-07-27: **tema personalizado de Keycloak**. Ver [[modulos/users]].
- ~~Herramienta de migraciones: Flyway vs. Liquibase~~ → resuelto 2026-07-27: **Flyway**, ver [[decisiones/0008-flyway]]. Implementado; el Event Publication Registry quedó desbloqueado.

### Preguntas abiertas por módulo/entidad
- [[modulos/users]]: configurar SMTP en el realm para que el reset de contraseña (RF-US-04) entregue correos de verdad.
- [[modulos/users]]: construir el tema personalizado de Keycloak con la identidad visual de Kalma (cuando arranque el frontend).
- [[modulos/expenses]] / [[entidades/expense]]: alcance exacto del flag "recurrente" (RF-EX-06) — **dejado pendiente a propósito**, no resolver todavía.
- [[modulos/credits]]: ¿notificación de vencimientos de crédito entra al MVP? (RF-CR-06)
- [[modulos/reporting]]: ¿exportar reportes a PDF/Excel entra al MVP? (RF-RP-07)
- [[modulos/compliance]] / [[entidades/audit-log]]: ¿el usuario ve su propio historial de auditoría? (RF-CP-03)
- [[entidades/user]]: ¿hace falta una tabla de extensión de perfil propia además de Keycloak, y qué campos, si alguno?

### Tareas para la próxima sesión
- Migrar el CI a un workflow único que siempre corre (ej. `dorny/paths-filter`) **si y cuando** se active branch protection con required status checks — hoy el filtro por `paths` dejaría los PRs esperando un check que nunca llega. Ver [[decisiones/0005-monorepo]].
- **Primer módulo de negocio con lógica real.** Recomendado empezar por [[modulos/banking]] (catálogos de bancos y productos: CRUD simple) para fijar las convenciones de código —qué va en la API pública, qué en `internal/`, cómo se ven los tests— antes de repetirlas en los otros siete módulos.
- Montar el pipeline de CI en GitHub Actions con triggers por ruta (`paths:`), para no correr tests de frontend cuando solo cambia el backend.
- Resolver las preguntas abiertas de requisitos funcionales pendientes (gasto recurrente, alertas de crédito, exportar reportes, audit log visible al usuario).

**Completadas recientemente:**
- ~~Ingest de las 6 ADRs de `docs/adr/` a `decisiones/`~~ → hecho 2026-07-13.
- ~~Ingest de `docs/requisitos-funcionales.md`~~ → hecho 2026-07-13 (integrado como sección "Requerimientos funcionales" en cada página de `modulos/`).
- ~~Configuración inicial de Keycloak (realm, clients, roles)~~ → hecho 2026-07-27, como import declarativo versionado en `docker/keycloak/realms/kalma-realm.json`.
- ~~ADR-0008 (Flyway) + primera migración~~ → hecho 2026-07-27. `V1__create_event_publication.sql` aplicada y verificada contra el Postgres local.
- ~~Pipeline de CI en GitHub Actions con triggers por ruta~~ → hecho 2026-07-27 (`backend-ci.yml`). Cierra los "A vigilar" de [[decisiones/0005-monorepo]] y [[decisiones/0007-modelo-de-ramas]].
- ~~Cliente `planfinanzas-dev-cli` para probar la API con curl~~ → hecho 2026-08-10. Verificado: emite token con los roles correctos, y `planfinanzas-frontend` sigue rechazando password grant.

## Relaciones
- Overview: [[overview]]
- Todas las páginas con preguntas abiertas propias enlazan de vuelta aquí.

## Preguntas abiertas / pendientes
(este archivo *es* la lista — no aplica una sección recursiva de pendientes sobre sí mismo)
