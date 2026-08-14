# Claude Code 05 · Verificación de indexación (KPI 4)

**Herramienta:** Claude Code (sin Supabase MCP — trabajo de configuración en Google Search Console y verificación externa)
**Historias:** EP3-16 (verificación de indexación — es el KPI 4 en sí mismo)
**Depende de:** `claude-code/04` (sitemap real y aceptado), `claude-code/02` (pre-rendering ya verificado con fichas reales).
**Bloquea:** nada técnicamente, pero es la evidencia que sostiene R1 y el cierre del piloto (E5, checklist de lanzamiento).

---

## Contexto para pegar en Claude Code

```
Adjunto E1-epica-3-sitio-publico-seo.md (EP3-16, y KPI 4 en §10 del
Documento Maestro). El KPI 4 se mide dos semanas después del
lanzamiento. Este prompt cubre el alta en Search Console y, dos semanas
después, la medición real — está pensado para ejecutarse en dos
momentos distintos, no en una sola sesión.
```

## Prompt

```
Momento 1 — al lanzar (o al tener el dominio final apuntado):
1. Da de alta la propiedad del dominio de AFYSA en Google Search
   Console y verifica la propiedad (por DNS TXT, preferible sobre
   verificación por archivo, para que sobreviva cambios de hosting).
2. Envía el sitemap.xml (claude-code/04) desde Search Console y
   confirma que fue aceptado sin errores de formato.
3. Solicita indexación manual de al menos las 3 fichas usadas en la
   prueba de pre-rendering de claude-code/02, para adelantar el
   proceso en vez de esperar el rastreo orgánico.
4. Documenta la fecha exacta de esta alta — es el punto de partida
   para contar las "dos semanas" del KPI 4.

Momento 2 — dos semanas después:
5. En Search Console, registra: fichas publicadas (según la base de
   datos, no una estimación) vs. fichas indexadas (según la cobertura
   de Search Console). Toma una captura de pantalla del reporte de
   cobertura como evidencia.
6. Calcula el porcentaje de indexación. Si es 100%, el KPI 4 se cumple
   y R1 queda mitigado.
7. Si es menor al 100%, NO toques la arquitectura de pre-rendering
   todavía: primero documenta la causa exacta que reporta Search
   Console para cada ficha no indexada (errores de rastreo, contenido
   duplicado, "detectada, actualmente sin indexar", etc.) — el
   Documento Maestro es explícito en que "se ajusta la capa, no la
   herramienta" (R1, §12), así que el diagnóstico va primero.
8. Con el diagnóstico en mano, propone el ajuste puntual a la capa de
   pre-rendering o al sitemap que corresponda a la causa real reportada
   — no un cambio genérico "para mejorar SEO".
```

## Qué NO hacer

- No interpretes un porcentaje bajo de indexación como "hay que abandonar Lovable" o "hay que rehacer el sitio" — el riesgo R1 fue diseñado explícitamente para resolverse ajustando la capa de pre-rendering, no la herramienta de frontend.
- No reportes el KPI 4 antes de que se cumplan las dos semanas completas desde el alta en Search Console — es parte de la definición del KPI, no un detalle flexible.
- No uses verificación por archivo si el hosting puede cambiar antes del lanzamiento final (recuerda que S1 puede implicar migrar de dominio) — la verificación por DNS sobrevive ese cambio mejor.

## Criterio de terminado

- La propiedad está verificada en Search Console y el sitemap fue aceptado (Momento 1), con la fecha de alta documentada.
- Dos semanas después, existe un reporte con el porcentaje real de indexación y una captura de evidencia (Momento 2).
- Si el porcentaje es menor a 100%, existe un diagnóstico específico por causa (no genérico) antes de proponer cualquier cambio.
