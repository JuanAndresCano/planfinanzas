# Log

> Registro cronológico, append-only. Formato: `## [YYYY-MM-DD] tipo | descripción corta`.
> Tipos: `ingest`, `query`, `lint`. Ver `wiki/CLAUDE.md` para el detalle de cada workflow.
> Tip: `grep "^## \[" wiki/log.md | tail -5` da las últimas 5 entradas.

## [2026-07-12] setup | creación del schema de la wiki

Se creó `wiki/CLAUDE.md` (schema, convenciones, workflows de Ingest/Query/Lint),
`wiki/index.md` y este `log.md`. Carpetas `modulos/`, `entidades/`, `decisiones/`
creadas vacías, listas para el primer Ingest.

Próximo paso: Ingest de `docs/especificacion-proyecto.md` como primera fuente.

## [2026-07-12] ingest | docs/especificacion-proyecto.md

Primera fuente migrada a la wiki. Páginas creadas (24):
- `overview.md`
- `modulos/`: users, income, expenses, credits, investments, banking, compliance, reporting (8)
- `entidades/`: income-source, income, expense-category, expense, credit, credit-payment,
  investment, investment-return, bank, financial-product, user-financial-product,
  consent-record, data-subject-request, audit-log (14)
- `glosario.md`

`decisiones/` queda vacía a propósito — el spec remite el razonamiento de arquitectura a
`docs/adr/`, así que esas páginas se crean en el próximo Ingest (las 4 ADRs).

Preguntas abiertas detectadas y anotadas en las páginas correspondientes: entidad `User`
no modelada explícitamente (ver `modulos/users.md`), alcance de "recurrente" en `Expense`,
notificación de vencimientos de crédito, exportación de reportes, y si el usuario ve su
propio `AuditLog` — todas ya vivían como preguntas en `docs/requisitos-funcionales.md`,
solo se enlazaron desde la página correspondiente en vez de duplicarse.

Próximo paso: Ingest de las 4 ADRs de `docs/adr/`.

## [2026-07-13] query | "¿users o auth? ¿entidades User/Role? ¿pendientes centralizados?"

Páginas creadas: `entidades/user.md`, `entidades/role.md`, `pendientes.md` (nueva sección
en la wiki para decisiones aplazadas y tareas de próxima sesión, en vez de Jira mientras
el proyecto sea de un solo desarrollador). Actualizados: `modulos/users.md` (ya no lista
`User` como hueco, enlaza a las entidades nuevas), `index.md`.

Decisión: módulo se llama `users`, no `auth` (cubre perfil y roles, no solo verificación
de identidad). Pendiente de confirmar: si `Permission` se agrega como entidad separada
(sistema de permisos granular) — ver [[pendientes]].

## [2026-07-13] ingest | Discusión de permisos granulares + Keycloak

Fuente: discusión en chat (no un documento existente). Decisiones tomadas:
1. No se necesita `Permission` granular — hogares compartidos se resuelven con un
   mecanismo de relación/concesión entre usuarios, no con más roles.
2. Autenticación delegada a Keycloak autogestionado (no Auth0/Clerk, no Spring Security
   desde cero) — ver ADR-0006.

Archivos nuevos: `docs/adr/0005-monorepo-en-lugar-de-repos-separados.md`,
`docs/adr/0006-keycloak-en-lugar-de-auth0-o-auth-propio.md`.

Páginas de wiki actualizadas: `entidades/user.md` (ahora tabla de extensión delgada,
identidad vive en Keycloak), `entidades/role.md` (roles ahora son realm roles de
Keycloak), `modulos/users.md`, `pendientes.md` (preguntas resueltas movidas a
"Resueltas recientemente", nuevas tareas de próxima sesión agregadas).

`decisiones/` sigue vacía — el Ingest formal de las 6 ADRs sigue pendiente para la
próxima sesión.

## [2026-07-13] ingest | docs/adr/0001 a 0006 (las 6 ADRs)

Páginas creadas en `decisiones/`: 0001-monolito-modular, 0002-spring-modulith,
0003-postgresql, 0004-vps-autogestionado, 0005-monorepo, 0006-keycloak. Cada una
enlazada a los módulos/entidades que le corresponden (ej. 0003 a las entidades
relacionales, 0004 y 0006 a `consent-record` por el tema de transferencia
internacional de datos, 0006 a `modulos/users` y sus entidades).

`index.md` actualizado con la sección de Decisiones completa (ya no "pendiente").

Wiki queda con 33 páginas: overview (1) + módulos (8) + entidades (16) + decisiones (6)
+ glosario (1) + pendientes (1).

## [2026-07-13] ingest | docs/requisitos-funcionales.md

Última fuente pendiente de `docs/`, ya ingerida. No se crearon páginas nuevas — los RF
mapean 1:1 a los módulos existentes, así que se integraron como sección "Requerimientos
funcionales" dentro de cada una de las 8 páginas de `modulos/`.

`pendientes.md` actualizado: se agregó la pregunta que faltaba (RF-US-04/05, recuperación
de contraseña y edición de perfil — no estaba trackeada hasta ahora) y se movieron las
tareas de Ingest de ADRs y de requisitos funcionales a "Completadas recientemente".

Con esto, todas las fuentes existentes en `docs/` (spec, 6 ADRs, requisitos funcionales)
quedaron migradas a la wiki. La próxima fuente será lo que se produzca de aquí en
adelante — código, nuevas decisiones, research externo.

## [2026-07-13] ingest | docs/adr/0007-modelo-de-ramas-main-desplegado-y-develop-como-colchon.md

Página creada: `decisiones/0007-modelo-de-ramas.md`. Enlazada a
`decisiones/0004-vps-autogestionado` (mismo tema de despliegue continuo). `index.md`
actualizado. Este es el primer commit del repo — README.md, `.gitignore`, `docs/` y
`wiki/` completos van juntos a `main`, y de ahí nace `develop` para el trabajo siguiente.

## [2026-07-27] lint | primera pasada de salud sobre la wiki

Resultado: 0 enlaces rotos reales, 0 páginas huérfanas, cobertura completa de módulos y
entidades. Un hallazgo de fondo: los RF de `modulos/users` describían auth como si la app
manejara email+contraseña directamente, contradiciendo ADR-0006 (Keycloak). Corregido en
el ingest del 2026-07-27.

## [2026-07-27] ingest | hito: scaffold del backend + stack de desarrollo local

Fuentes: el código del propio repo (`backend/`, `docker-compose.yml`,
`docker/keycloak/realms/kalma-realm.json`) — primera vez que se ingiere código y no
documentos.

Decisiones tomadas y registradas:
1. Estructura de módulos Modulith: API pública en la raíz del paquete + `internal/`
   (opción idiomática; la alternativa hexagonal exigiría `@NamedInterface` y pelea con
   los defaults del framework).
2. Pantalla de login: **tema personalizado de Keycloak**, no formulario propio contra
   password grant — las contraseñas nunca pasan por la aplicación.
3. Migraciones: recomendación de **Flyway** sobre Liquibase, pendiente de formalizar como
   ADR-0008.
4. Sin ambiente de staging todavía; la config se inyecta por variables de entorno y nunca
   varía por rama.

Páginas actualizadas: `modulos/users.md` (estado real del realm, RF ahora marcados como
cumplidos vía Keycloak, decisión del tema, trampa de `default-roles-kalma`),
`pendientes.md` (cerradas 4 decisiones, abiertas las de Flyway/staging/dev-cli/SMTP),
`overview.md` (nueva tabla de estado actual, enlaces a las 7 decisiones).

Hallazgo técnico que vale conservar: en el import de realm de Keycloak, declarar
`realmRoles` explícitos en un usuario **omite** el compuesto `default-roles-kalma`,
dejándolo sin `view-profile`/`manage-account` — el login funciona pero la API de cuenta
devuelve 401. Detectado reproduciendo el error en el navegador, no leyendo la config.

## [2026-07-27] ingest | ADR-0008 (Flyway) + primera migración

Página creada: `decisiones/0008-flyway.md`. Actualizados: `index.md`, `overview.md`
(migraciones y Registry ahora funcionales), `pendientes.md` (cerrado el ítem bloqueante).

Dos trampas encontradas al implementarlo, ambas documentadas en la página de la decisión
porque no son obvias y cuestan tiempo:

1. **Spring Boot 4 dividió las auto-configuraciones en módulos separados.** Declarar
   `org.flywaydb:flyway-core` ya no activa Flyway: la app arranca, no migra nada, y **no
   emite ningún error** — solo se nota porque la tabla nunca aparece. Requiere
   `org.springframework.boot:spring-boot-starter-flyway`.
2. **`serialized_event` debe ser `TEXT`.** El DDL que genera Hibernate desde la entidad de
   Modulith usa `varchar(255)`, y PostgreSQL rechaza (no trunca) cualquier evento serializado
   más largo. Comprobado empíricamente antes de escribir la migración.

Verificado end-to-end: `flyway_schema_history` con V1 aplicada, tabla `event_publication`
creada con `serialized_event` en `text`, índice parcial y check constraint de `status`.

## [2026-07-27] ingest | pipeline de CI + plantilla de PR

Fuentes: `.github/workflows/backend-ci.yml`, `.github/PULL_REQUEST_TEMPLATE.md`.

No se creó ADR: el CI no es una decisión arquitectónica nueva, es la **implementación**
de consecuencias que [[decisiones/0005-monorepo]] y [[decisiones/0007-modelo-de-ramas]]
ya habían anotado como "A vigilar". Ambas páginas se actualizaron para cerrar ese hilo
en vez de abrir una decisión paralela.

Páginas actualizadas: `decisiones/0005-monorepo.md` (triggers por ruta implementados +
trampa de branch protection), `decisiones/0007-modelo-de-ramas.md` (CI en ambas ramas
hecho; CD sigue pendiente y debe salir solo de `main`), `overview.md` (filas de CI y
convenciones), `pendientes.md`.

Convención adoptada: los PR siguen la estructura **Context / What has been changed /
How to test the changes**, forzada por plantilla en vez de por memoria. Se lee desde la
rama base, así que aplica desde el PR siguiente al que la introdujo.

Detalle técnico que costó una corrección: las versiones de las GitHub Actions habían
avanzado más de lo esperado — `checkout` y `upload-artifact` van en **v7**, no en v4/v5.
Conviene verificarlas contra la API de GitHub en vez de escribirlas de memoria.

## [2026-08-10] ingest | cliente planfinanzas-dev-cli

Fuente: `docker/keycloak/realms/kalma-realm.json`, `README.md`.

Se agregó un tercer cliente al realm de desarrollo, `planfinanzas-dev-cli`, público y con
password grant habilitado, para poder pedir tokens con curl/Postman mientras no exista el
frontend. Decisión deliberada: **no** se relajó `planfinanzas-frontend` — se verificó que
sigue respondiendo `unauthorized_client` al password grant. El cliente nuevo no debe
replicarse en el realm de producción.

Trampa encontrada, y es la **segunda vez en dos días que aparece el mismo patrón**: la
columna `description` de los clientes en el esquema de Keycloak es `varchar(255)`, y una
descripción más larga hizo que el contenedor entrara en **crash loop** con
`value too long for type character varying(255)`. El error no dice qué campo es, así que
cuesta ubicarlo — el síntoma visible es Keycloak reiniciándose cada ~20s. Documentado en
[[modulos/users]] junto con las otras trampas del import.

Lección transferible: cuando un esquema ajeno usa `varchar(255)`, cualquier texto libre que
uno escriba es una bomba de tiempo. Las justificaciones largas van en el README o la wiki,
no en campos de configuración.

Páginas actualizadas: `modulos/users.md` (tercer cliente + tres trampas del import),
`pendientes.md` (cerrado el dev-cli; el siguiente paso pasa a ser el primer módulo de
negocio, recomendado `banking`).

Riesgo detectado al revisar el texto del PR: se estaban inlineando usuario y contraseña de
prueba en la descripción. No es una fuga real (ya están en el repo y solo sirven contra
localhost), pero se quitó igual — dispara escáneres de secretos y normaliza un hábito que
un día se paga caro con una credencial de verdad. El PR ahora referencia el README.

Eso destapó un riesgo de fondo mayor, anotado como **bloqueante** en `pendientes.md` y
agregado al checklist pre-producción de [[decisiones/0004-vps-autogestionado]] (y a la ADR
correspondiente): el archivo del realm versionado contiene contraseñas en texto plano y el
cliente con password grant. Hoy solo lo protege la documentación; antes de aprovisionar el
VPS eso tiene que volverse estructural — realm de producción separado, sin usuarios
sembrados, sin `dev-cli`, con credenciales inyectadas por entorno.
