---
tipo: decision
estado: activo
fuentes: [docs/adr/0008-flyway-para-migraciones-de-base-de-datos.md]
actualizado: 2026-07-27
---

# Decisión: Flyway para migraciones de base de datos

## Resumen
El esquema se versiona con **Flyway**, en SQL plano bajo `backend/src/main/resources/db/migration`, con política **forward-only**. Hibernate queda permanentemente en `ddl-auto=none`.

## Detalle

**Contexto**: el esquema es estado que hay que versionar igual que el código. La necesidad era además bloqueante: el Event Publication Registry de [[decisiones/0002-spring-modulith]] requiere la tabla `event_publication`, sin la cual los eventos durables entre módulos fallaban en runtime.

**Alternativas rechazadas**:
- **Liquibase** — su ventaja principal (portabilidad entre motores vía DSL) no aplica: [[decisiones/0003-postgresql]] fijó PostgreSQL, y se usan features propias del motor (Row-Level Security) que el DSL no abstrae bien igual. A cambio se pagaría aprender un DSL de uso exclusivo y se perdería control fino del SQL — justo lo que más importa al tocar tablas de saldos.
- **Hibernate `ddl-auto=update`** — sin versionado, sin trazabilidad, sin revisión previa del SQL.

**Consecuencias**: cada cambio queda versionado y revisable en el PR; Flyway corre al arrancar, así que ningún ambiente queda desactualizado en silencio.

**A vigilar**: las migraciones ya aplicadas son **inmutables** (editarlas rompe el checksum de Flyway) — un cambio siempre es un archivo nuevo. El rollback automático está en la edición Enterprise, pero la política forward-only es la correcta con datos reales de todos modos.

### Trampas encontradas al implementarlo (2026-07-27)

1. **Spring Boot 4 dividió las auto-configuraciones en módulos.** Declarar `org.flywaydb:flyway-core` ya **no** activa Flyway — la app arranca sin migrar y sin ningún error visible. Hace falta `org.springframework.boot:spring-boot-starter-flyway`.
2. **`serialized_event` debe ser `TEXT`, no `varchar(255)`.** Hibernate genera `varchar(255)` porque la entidad de Modulith no declara longitud, pero un evento serializado a JSON supera 255 caracteres con facilidad y PostgreSQL **rechaza** el insert (`value too long for type character varying(255)`), no lo trunca. En PostgreSQL `TEXT` no tiene penalidad frente a `varchar`.
3. Desde Flyway 10, el soporte de cada motor vive en un módulo aparte (`flyway-database-postgresql`).

## Relaciones
- ADR original: `docs/adr/0008-flyway-para-migraciones-de-base-de-datos.md`
- Desbloquea: [[decisiones/0002-spring-modulith]] (Event Publication Registry)
- Decisión relacionada: [[decisiones/0003-postgresql]] (motor único, que anula el driver de Liquibase)

## Preguntas abiertas / pendientes
- Ninguna — decisión aceptada e implementada.
