# ADR-0008: Flyway para migraciones de base de datos

- **Fecha**: 2026-07-27
- **Estado**: Aceptada

## Contexto

El esquema de base de datos es estado que hay que versionar igual que el código. Sin una
herramienta dedicada, los cambios de esquema terminan como scripts SQL sueltos, sin registro
de cuáles se aplicaron en qué ambiente — inaceptable para una aplicación que maneja datos
financieros.

La necesidad ya es concreta y bloqueante: el Event Publication Registry de Spring Modulith
([ADR-0002](0002-spring-modulith-en-lugar-de-monolito-de-capas.md)) requiere una tabla
`event_publication` que hoy no existe, y sin ella los eventos durables entre módulos fallan
en tiempo de ejecución.

Se descartó desde el inicio dejar que Hibernate genere el esquema (`ddl-auto=update`): no deja
rastro de qué cambió ni permite revisar el SQL antes de que corra, algo inaceptable cuando las
tablas guardan saldos y amortizaciones.

## Decisión

Se usa **Flyway** con migraciones en SQL plano, ubicadas en
`backend/src/main/resources/db/migration`, con la convención de nombres `V<n>__<descripcion>.sql`.

Hibernate queda permanentemente en `ddl-auto=none`: el esquema es responsabilidad exclusiva
de Flyway.

Se adopta además una política **forward-only**: si una migración causa un problema, se corrige
con una migración nueva que avanza, nunca revirtiendo el esquema con datos vivos encima.

## Alternativas consideradas

- **Liquibase** — rechazada. Su ventaja principal es la portabilidad entre motores mediante
  un DSL propio (XML/YAML/JSON) que se traduce al dialecto de cada base. Ese driver no aplica
  acá: [ADR-0003](0003-postgresql-en-lugar-de-nosql.md) ya fijó PostgreSQL como único motor, y
  el proyecto usa features específicas de PostgreSQL (Row-Level Security) que el DSL no abstrae
  bien de todos modos. A cambio, se pagaría aprender un DSL que solo sirve dentro de Liquibase
  y se perdería control fino sobre el SQL exacto que se ejecuta — justo lo que más importa al
  tocar tablas de saldos.
- **Hibernate `ddl-auto=update`** — rechazada. Sin versionado, sin trazabilidad, sin revisión
  previa del SQL.

## Consecuencias

**Positivas**
- Cada cambio de esquema queda versionado, revisable en el PR y aplicado exactamente una vez
  por ambiente.
- Las migraciones son SQL plano: conocimiento transferible, y control exacto de lo que corre.
- Flyway se ejecuta automáticamente al arrancar la aplicación, así que ningún ambiente puede
  quedar con el esquema desactualizado silenciosamente.
- Desbloquea el Event Publication Registry.

**A vigilar**
- **Las migraciones aplicadas son inmutables**: editar un archivo ya ejecutado rompe la
  validación de checksum de Flyway. Un cambio siempre es un archivo nuevo.
- El rollback automático está detrás de la edición Enterprise. No se considera una pérdida:
  la política forward-only es la práctica correcta en producción con datos reales, y es la
  misma situación en Liquibase cuando se usan changesets de SQL crudo.
- Desde Flyway 10 el soporte de cada motor vive en un módulo aparte
  (`flyway-database-postgresql`), que debe declararse además de `flyway-core`.
