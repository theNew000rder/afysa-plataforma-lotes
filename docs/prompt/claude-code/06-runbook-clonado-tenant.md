# Claude Code 06 · Runbook de clonado de tenant

**Herramienta:** Claude Code (documento/proceso — no ejecuta infraestructura por sí mismo, orquesta los prompts anteriores para un tenant nuevo)
**Historias:** EP1-12 (runbook de clonado)
**Depende de:** que el proyecto AFYSA haya completado exitosamente todos los prompts de `supabase/`, `claude-code/01-05` y `lovable/01-05` al menos una vez — este runbook se escribe **a partir de la experiencia real** de construir AFYSA, no de antemano.
**Bloquea:** el alta del segundo tenant.

---

## Contexto para pegar en Claude Code

```
Adjunto E1-epica-1-plataforma-base.md (EP1-12) y esta carpeta completa
docs/prompt/ (supabase/, claude-code/, lovable/). AFYSA ya pasó por
todo el proceso. Vamos a convertir esa experiencia en un runbook
reproducible para que dar de alta un lote nuevo no dependa de la
memoria de nadie, con la meta de menos de 1 día de trabajo por tenant.
```

## Prompt

```
1. Recorre cada prompt ejecutado para AFYSA (supabase/01 a 10,
   claude-code/01, 02, 03, 04, lovable/01 a 05 como mínimo — 06 en
   adelante y la Épica 5 son específicos de contenido/AI del tenant,
   no de la infraestructura base) y anota, para cada uno:
   - Qué fue específico de AFYSA (nombre del tenant, categorías
     precargadas, dominio, niveles de blindaje) vs. qué es genérico y
     se repite igual para cualquier tenant nuevo.
   - Cuánto tiempo tomó en la práctica (no en la estimación).
   - Qué credenciales o cuentas de terceros tuvo que crear un humano
     (no automatizable por Claude Code ni por el MCP): dominio,
     proveedor de correo, proveedor de AI, cuenta de Search Console.
2. Produce el runbook como una secuencia numerada de pasos, cada uno
   con: la herramienta (supabase MCP / claude code / lovable), el
   prompt de esta carpeta que lo resuelve (referencia directa al
   archivo), y los valores que cambian por tenant (nombre, slug,
   dominio, colores/tipografía en código — D9, categorías iniciales).
3. Incluye el checklist de verificación previo a marcar el tenant como
   "activo" (reutiliza la función `tenant_activation_checklist` de
   supabase/06 si existe: ≥1 categoría, ≥1 vehículo publicado, WhatsApp
   y teléfono cargados).
4. Cada clon debe anotar su versión del proyecto base (qué prompts de
   esta carpeta se ejecutaron y en qué fecha), para saber qué mejoras
   posteriores le faltan aplicar manualmente — esto es la mitigación
   de R2 (mantenimiento en fase A: mejoras replicadas manualmente por
   clon). Sugiere dónde vive ese registro (un archivo por tenant, una
   tabla interna de la agencia — no en el proyecto Supabase del propio
   tenant, para no mezclar operación interna con datos del cliente).
5. Confirma al final: con el runbook en mano, ¿el tiempo total estimado
   por tenant nuevo es menor a 1 día de trabajo? Si no, señala
   explícitamente cuál paso es el cuello de botella (candidato más
   probable: EP3-10/pre-rendering si cada tenant necesita su propia
   instancia del worker en vez de una instancia multi-tenant del
   worker).
```

## Qué NO hacer

- No escribas el runbook antes de haber completado el proceso real con AFYSA — un runbook basado en la teoría de los prompts, sin haberlos corrido, va a omitir los ajustes que solo aparecen en la práctica (igual que el pendiente que quedó documentado en `supabase/02` sobre la regla de activación).
- No mezcles el registro de "versión del proyecto base por tenant" dentro del proyecto Supabase del propio cliente — es información operativa de la agencia, no un dato del negocio del tenant.
- No prometas "menos de 1 día" si el paso de pre-rendering (claude-code/02) requiere una instancia nueva del worker por tenant y eso toma más tiempo — repórtalo con honestidad en vez de ajustar la definición del runbook para que cuadre.

## Criterio de terminado

- El runbook existe como documento reproducible, con cada paso apuntando al prompt exacto de esta carpeta que lo resuelve.
- El tiempo real observado con AFYSA está documentado, junto con cualquier cuello de botella identificado.
- El mecanismo de "versión del proyecto base por tenant" (mitigación de R2) está definido y no vive dentro del proyecto Supabase del cliente.
