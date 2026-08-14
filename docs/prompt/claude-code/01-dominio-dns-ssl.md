# Claude Code 01 · Dominio, DNS y SSL

**Herramienta:** Claude Code (sin Supabase MCP — trabajo de infraestructura/DNS)
**Historias:** EP1-09 (parcial: dominio y SSL; el pre-rendering va en `02`)
**Depende de:** ninguna del backend; puede correr en paralelo a `supabase/`. Necesita: resolución de S1 (dominio AFYSA .com vs .mx) antes de ejecutarse en producción — en desarrollo usa un subdominio temporal.
**Bloquea:** `claude-code/02` (la capa de pre-rendering se conecta sobre el dominio ya apuntado).

---

## Contexto para pegar en Claude Code

```
Adjunto DOCUMENTO-MAESTRO-v3.md (D2, S1, R1) y E1-epica-1-plataforma-
base.md (EP1-09). El dominio final de AFYSA (.com o .mx) sigue sin
confirmar (S1) — esto bloquea el lanzamiento, no el desarrollo. Vamos a
dejar el mecanismo listo usando un subdominio temporal, para no
bloquear el resto del trabajo.
```

## Prompt

```
1. Define el subdominio temporal de trabajo (ej. afysa-piloto.
   <dominio-de-la-agencia>.com) y documenta el procedimiento de DNS
   como si fuera el dominio final, para que cambiar de subdominio
   temporal a afysa.com/afysa.mx el día del lanzamiento sea repetir los
   mismos pasos, no inventar un procedimiento nuevo.
2. Configura los registros DNS necesarios para apuntar el dominio (o
   subdominio) hacia donde Lovable publica el sitio, y hacia la capa de
   pre-rendering que se construirá en claude-code/02 (probablemente un
   registro adicional o una regla de proxy — decide la arquitectura
   exacta según el proveedor de pre-rendering elegido en ese prompt, y
   si ese prompt aún no corrió, dilo y deja esto parcialmente
   documentado en vez de adivinar).
3. Configura SSL con renovación automática (Let's Encrypt o el
   certificado gestionado del proveedor DNS/CDN elegido).
4. Configura la redirección canónica: una sola versión gana (con o sin
   `www`), la otra responde 301 — no un redirect en cadena ni un
   comodín que capture también subdominios no deseados.
5. Verifica con `curl -I` que:
   - La versión no canónica responde 301 hacia la canónica.
   - El certificado SSL es válido y cubre ambas versiones (con y sin
     www) aunque una redirija a la otra.
6. Documenta el procedimiento completo en un runbook reproducible
   (esto alimenta EP1-12 y claude-code/06): qué registros DNS, en qué
   proveedor, con qué TTL, y cuánto tarda en propagar.
```

## Qué NO hacer

- No apuntes el dominio final de AFYSA (afysa.net actual, o el nuevo .com/.mx) a un entorno de pruebas inestable — usa un subdominio temporal hasta que S1 esté resuelto y el sitio esté verificado.
- No configures el certificado SSL manualmente sin renovación automática "por ahora" — un certificado vencido en producción es exactamente el tipo de falla silenciosa que university/AFYSA no debe descubrir por sí misma.
- No dejes ambas versiones (con y sin www) sirviendo contenido idéntico sin redirect — es contenido duplicado y perjudica el KPI 4.

## Criterio de terminado

- El subdominio temporal (o el dominio final, si S1 ya se resolvió) responde con SSL válido.
- La redirección canónica está verificada con `curl -I`.
- El runbook de DNS/SSL está documentado de forma reproducible para el día del lanzamiento y para el próximo tenant (EP1-12).
