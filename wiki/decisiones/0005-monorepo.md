---
tipo: decision
estado: activo
fuentes: [docs/adr/0005-monorepo-en-lugar-de-repos-separados.md, .github/workflows/backend-ci.yml]
actualizado: 2026-07-27
---

# Decisión: Monorepo en lugar de repos separados

## Resumen
Un único repositorio (`planfinanzas`) contiene `backend/`, `frontend/`, `docs/` y `wiki/` — no repos separados por aplicación.

## Detalle

**Contexto**: backend (Spring Boot/Modulith) + frontend (Next.js) + futura app móvil, un solo desarrollador, sin equipos separados dueños de cada parte. Al generar un cliente TypeScript desde el OpenAPI del backend, conviene actualizar backend + cliente + frontend en un commit atómico.

**Alternativa rechazada**: repos separados — mismo razonamiento que [[decisiones/0001-monolito-modular]]: resuelve un problema organizacional que hoy no existe. Agregaría dos PRs para sincronizar cada cambio de contrato de API, y la wiki/documentación quedaría partida o duplicada.

**Consecuencias positivas**: cambios de contrato de API en un commit atómico, una sola wiki describiendo todo el sistema, un solo lugar para issues/PRs.

**A vigilar**: si el equipo crece con dueños distintos por aplicación, separar después es mecánico.

**Resuelto (2026-07-27)**: el CI ya usa triggers por ruta. `backend-ci.yml` solo se dispara ante cambios en `backend/**` o en el propio workflow, así que un PR que solo toca `docs/` o `wiki/` no gasta tiempo compilando Java. Cuando exista `frontend/`, se agrega un workflow espejo con su propio filtro.

> **Trampa a futuro**: el filtro por `paths` choca con los *required status checks* de branch protection — un workflow que no se dispara deja el PR esperando un check que nunca llega. El día que se active branch protection hay que migrar a un workflow único que siempre corre y decide internamente qué jobs ejecutar.

## Relaciones
- ADR original: `docs/adr/0005-monorepo-en-lugar-de-repos-separados.md`
- Decisión relacionada: [[decisiones/0001-monolito-modular]] (mismo razonamiento de "sin driver organizacional")

## Preguntas abiertas / pendientes
- Ninguna — decisión aceptada.
