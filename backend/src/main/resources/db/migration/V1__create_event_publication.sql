-- Tabla del Event Publication Registry de Spring Modulith (ADR-0002).
--
-- Es lo que hace que los eventos entre módulos sean DURABLES: la fila se escribe en la
-- misma transacción que el cambio de negocio, y si la aplicación se cae antes de que el
-- listener corra, Modulith reintenta al reiniciar. Sin esta tabla, los eventos entre
-- módulos fallan en tiempo de ejecución.
--
-- El DDL se derivó de la entidad JPA real de Modulith 2.1 (generado con Hibernate), con
-- UNA desviación deliberada:
--
--   `serialized_event` es TEXT, no varchar(255).
--
-- Hibernate genera varchar(255) porque la entidad no declara longitud, pero un evento
-- serializado a JSON supera 255 caracteres con facilidad y PostgreSQL RECHAZA el insert
-- (no lo trunca): "value too long for type character varying(255)". En PostgreSQL, TEXT
-- no tiene penalidad de almacenamiento frente a varchar, así que no hay razón para el
-- límite.

CREATE TABLE event_publication
(
    id                      UUID                     NOT NULL,
    listener_id             VARCHAR(255)             NOT NULL,
    event_type              VARCHAR(255)             NOT NULL,
    serialized_event        TEXT                     NOT NULL,
    publication_date        TIMESTAMP(6) WITH TIME ZONE NOT NULL,
    completion_date         TIMESTAMP(6) WITH TIME ZONE,
    last_resubmission_date  TIMESTAMP(6) WITH TIME ZONE,
    completion_attempts     INTEGER                  NOT NULL,
    status                  VARCHAR(255) CHECK (status IN
                                ('PUBLISHED', 'PROCESSING', 'COMPLETED', 'FAILED', 'RESUBMITTED')),

    PRIMARY KEY (id)
);

-- Modulith consulta las publicaciones incompletas al arrancar, para reintentarlas:
--   SELECT ... FROM event_publication WHERE completion_date IS NULL ORDER BY publication_date
-- Un índice parcial cubre exactamente esa consulta y se mantiene pequeño, porque solo
-- indexa las filas pendientes (que en operación normal son muy pocas).
CREATE INDEX event_publication_incomplete_idx
    ON event_publication (publication_date)
    WHERE completion_date IS NULL;
