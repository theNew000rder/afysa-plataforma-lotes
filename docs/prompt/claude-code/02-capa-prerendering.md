# Claude Code 02 · Capa de pre-rendering (R1 — el mayor riesgo técnico)

**Herramienta:** Claude Code (sin Supabase MCP — es un worker/servicio aparte, típicamente en Cloudflare Workers, un edge function de Vercel, o un servicio tipo Prerender.io autogestionado)
**Historias:** EP1-09 (capa activa antes de la primera indexación), EP3-10 (la historia completa — es la mitigación de R1)
**Depende de:** `claude-code/01` (dominio y SSL), `lovable/06` (necesita que existan al menos algunas fichas de vehículo reales para probarse).
**Bloquea:** `claude-code/05` (verificación de indexación, KPI 4). **No esperes al final del proyecto para este prompt** — el propio E1 lo marca como "adelanto obligatorio": pruébalo en cuanto existan 3 fichas reales.

Este es, textualmente, "el mayor riesgo técnico del proyecto" (EP3-10). Lovable renderiza con JavaScript en el navegador; los rastreadores necesitan HTML ya resuelto. Esta capa es la única forma de resolverlo sin salir de Lovable para el frontend.

---

## Contexto para pegar en Claude Code

```
Adjunto DOCUMENTO-MAESTRO-v3.md (R1, §12) y E1-epica-3-sitio-publico-
seo.md (EP3-10, y el riesgo propio de la épica al final del archivo).
El sitio público se construye en Lovable, que renderiza con JavaScript
en el cliente. Vamos a construir la capa de pre-rendering que entrega
HTML ya resuelto a los rastreadores, sin modificar Lovable ni hacer
cloaking.
```

## Prompt

```
1. Elige e implementa el mecanismo de pre-rendering: un worker/proxy
   que se sienta delante del dominio (Cloudflare Worker es la opción
   más directa si el DNS de claude-code/01 ya está en Cloudflare;
   documenta la alternativa si el proveedor de DNS es otro).
2. El worker debe:
   - Detectar el user-agent del visitante contra una lista de
     rastreadores conocidos (Googlebot, Bingbot, y los bots de vistas
     previas de redes: facebookexternalhit, WhatsApp, Twitterbot,
     LinkedInBot — al menos estos).
   - Si es un rastreador: renderizar la página del lado del servidor
     (headless browser tipo Puppeteer/Playwright, o un servicio de
     rendering) y devolver el HTML completo, con metadatos y JSON-LD ya
     presentes — el mismo contenido que vería un usuario humano, sin
     ninguna diferencia (nada de cloaking, es penalizable por Google).
   - Si es un usuario humano: pasar la petición directamente a Lovable
     sin interceptar.
3. Implementa caché con estas reglas:
   - Expiración máxima de 24 horas.
   - Invalidación inmediata al publicar/despublicar un vehículo o
     cambiar su estado — este worker expone el endpoint HTTP que
     `supabase/09` (función invalidate-prerender-cache) llama. Define
     el contrato: método, autenticación (un secreto compartido, no
     público), payload esperado (tenant_id, tipo de recurso, slug/URL).
   - Si la capa de pre-rendering cae (el renderer headless falla o
     hace timeout), el worker debe dejar pasar la petición al sitio
     normal de Lovable en vez de mostrar un error — el sitio sigue
     funcionando para usuarios humanos aunque la indexación se degrade
     temporalmente. Registra una alerta cuando esto ocurra.
4. Verificación documentada y reproducible (literal de EP3-10):
   `curl -A "Mozilla/5.0 (compatible; Googlebot/2.1;
   +http://www.google.com/bot.html)" https://<dominio>/vehiculos/<slug>`
   debe devolver HTML con title, meta description, precio y JSON-LD ya
   presentes en el código fuente, SIN ejecutar JavaScript. Compara ese
   resultado contra un `curl` sin user-agent de bot para comprobar que
   el contenido es idéntico (no cloaking) salvo por el HTML ya resuelto.
5. En cuanto `lovable/06` tenga 3 fichas de vehículo reales publicadas
   (aunque sea con datos de prueba), corre la verificación del punto 4
   sobre esas 3 URLs específicas y reporta el resultado — esto es el
   "adelanto obligatorio" que E1 exige, semanas antes del lanzamiento,
   con 3 URLs en juego y no 80.
```

## Qué NO hacer

- No implementes cloaking (contenido distinto para bots vs. humanos más allá de "ya renderizado vs. por renderizar") — el contenido debe ser el mismo, es lo que exige explícitamente EP3-10 y lo que evita una penalización de Google.
- No dejes el worker sin ruta de fallback: si el renderer headless cae y el worker devuelve un error en vez de pasar la petición al sitio normal, conviertes una falla de indexación en una caída total del sitio para todos los visitantes.
- No pospongas la prueba con 3 fichas reales hasta el final del proyecto "porque aún no está todo listo" — es exactamente el escenario que el riesgo de la Épica 3 advierte que hay que evitar.

## Criterio de terminado

- El worker de pre-rendering distingue bots de humanos y sirve HTML resuelto a los primeros.
- La verificación con `curl` y user-agent de Googlebot pasó sobre al menos 3 fichas reales, documentada con el comando exacto y su salida.
- El endpoint de invalidación de caché existe, está protegido con un secreto (no público), y su contrato está documentado para que `supabase/09` lo consuma.
- El comportamiento de fallback ante una falla del renderer está probado (forzar una falla y confirmar que el sitio sigue sirviendo a usuarios humanos).
