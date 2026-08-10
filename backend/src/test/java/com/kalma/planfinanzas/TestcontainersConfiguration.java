package com.kalma.planfinanzas;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.testcontainers.postgresql.PostgreSQLContainer;
import org.testcontainers.utility.DockerImageName;

@TestConfiguration(proxyBeanMethods = false)
class TestcontainersConfiguration {

	/**
	 * Debe coincidir con la versión de PostgreSQL del {@code docker-compose.yml} y, más
	 * adelante, con la de producción: un test verde contra una versión distinta a la real
	 * no prueba lo que uno cree. Fijar la versión (en vez de {@code latest}) también hace
	 * el build reproducible — con {@code latest}, un cambio en la imagen upstream puede
	 * romper el build sin que nadie haya tocado el código.
	 */
	private static final DockerImageName POSTGRES_IMAGE = DockerImageName.parse("postgres:18-alpine");

	@Bean
	@ServiceConnection
	PostgreSQLContainer postgresContainer() {
		return new PostgreSQLContainer(POSTGRES_IMAGE);
	}

}
