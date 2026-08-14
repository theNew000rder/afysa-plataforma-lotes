# Claude Code 03 · Rate limiting y antispam en la capa de borde

**Herramienta:** Claude Code (sin Supabase MCP — Postgres no ve la IP del visitante de forma confiable; esto vive en la misma capa de borde que el pre-rendering)
**Historias:** EP4-11 (protección contra escritura anónima abusiva — la mitad que no vive en la base de datos), soporte de R4
**Depende de:** `claude-code/02` (misma capa de borde/CDN), `supabase/07` (las funciones `submit_lead`/`track_event` que este límite protege ya deben existir).
**Bloquea:** el lanzamiento de producción de `lovable/09` (tracking y formularios) — puede probarse antes, pero no debe faltar al lanzar.

---

## Contexto para pegar en Claude Code

```
Adjunto 00-CONTRADICCIONES-Y-SUPUESTOS.md (R4) y E1-epica-4-leads-
crm.md (EP4-11) y E3-esquema-base-de-datos.md §8, punto 1: "el esquema
aporta la deduplicación y la validación de tipos; no aporta el freno".
El honeypot y la deduplicación de page_view ya existen en las funciones
submit_lead/track_event (supabase/07). Este prompt cubre lo que falta:
el límite de peticiones por IP, que Postgres no puede aplicar de forma
confiable.
```

## Prompt

```
En la misma capa de borde donde vive el worker de pre-rendering
(claude-code/02), o en un worker separado si la arquitectura elegida lo
requiere:

1. Aplica un límite de peticiones por IP sobre los endpoints públicos
   que llaman a submit_lead y track_event (vía PostgREST/Supabase
   client desde Lovable): un umbral configurable, con un default
   razonable para el tráfico esperado de un lote de autos (no de un
   e-commerce masivo) — documenta el número elegido y por qué.
2. El límite debe responder con un código HTTP apropiado (429) sin
   revelar detalles internos, y sin bloquear el resto del sitio para
   esa IP (una IP que abusa del formulario de contacto debe seguir
   pudiendo navegar el catálogo).
3. Registra los eventos de rate limit disparados (IP, endpoint, hora)
   en un log accesible, para poder ajustar el umbral con datos reales
   en vez de a ciegas.
4. Verifica el comportamiento: simula ráfagas de peticiones contra
   submit_lead y track_event por encima del umbral, y confirma que:
   - Las primeras N pasan normalmente.
   - Las siguientes reciben 429.
   - El catálogo público sigue respondiendo con 200 para la misma IP.
5. Documenta cómo ajustar el umbral sin redeploy completo (variable de
   entorno o configuración del proveedor de borde), porque el umbral
   correcto se conocerá con tráfico real del piloto, no de antemano.
```

## Qué NO hacer

- No implementes el límite de tasa a nivel de aplicación en Lovable (frontend) — un límite en el cliente es trivial de esquivar; tiene que vivir en la capa de borde, delante de la petición.
- No bloquees por IP de forma permanente ni pidas CAPTCHA — el propio Documento Maestro acepta que estas mitigaciones "no son a prueba de un atacante decidido; son suficientes contra bots genéricos, que es el escenario real de un lote de autos" (R4). No sobre-construyas.
- No apliques el mismo límite agresivo a la navegación normal del catálogo — el rate limit es específico de los endpoints de escritura (submit_lead, track_event), no del sitio completo.

## Criterio de terminado

- El rate limit está activo sobre los endpoints de escritura anónima, con el umbral documentado y su justificación.
- La prueba de ráfaga confirmó el comportamiento esperado (paso normal → 429 → el resto del sitio no se ve afectado).
- El procedimiento para ajustar el umbral sin redeploy está documentado.
