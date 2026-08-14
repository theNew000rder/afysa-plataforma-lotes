# Lovable 11 · UI del pipeline AI: procesamiento, revisión y créditos

**Herramienta:** Lovable (chat)
**Historias:** EP5-01 (mejora automática), EP5-02 (fondo estándar), EP5-03 (difuminado de placas), EP5-05 (revisión humana obligatoria), EP5-06 (video slideshow), EP5-08 (costo visible y débito), EP5-09 (procesamiento por lote), EP5-10 (falla del proveedor)
**Depende de:** `lovable/05` (galería ya existe), `supabase/09` (Edge Function `process-vehicle-photo` ya desplegada), fotos **reales** de AFYSA — §13 del Documento Maestro es explícito en que esta épica va al final del MVP porque "construirla antes es construir a ciegas".
**Bloquea:** nada más — es el cierre del MVP funcional (quedan `claude-code/05` y `06` como verificación/documentación, no como construcción).

Lee primero el riesgo propio de la Épica 5 en `E1-epica-5-ai.md`: la revisión humana obligatoria es correcta y también el cuello de botella. La recomendación explícita del documento es **separar el momento de captura del momento de procesamiento** — este prompt la sigue: el vehículo ya se publica con fotos originales desde `lovable/04`, y esto es una cola de trabajo aparte.

---

## Contexto para pegar en Lovable

```
Adjunto E1-epica-5-ai.md completo y E2-prediseno-interfaz.md (A6). El
vehículo ya se puede publicar con fotos originales sin pasar por AI
(eso ya existe desde lovable/04 y lovable/05) — el pipeline AI es una
mejora posterior, opcional, que nunca bloquea la publicación. La Edge
Function process-vehicle-photo ya existe y hace el trabajo pesado; este
prompt es la interfaz sobre ella.
```

## Prompt

```
**Disparar procesamiento (EP5-01, EP5-02, EP5-03, EP5-08)**, desde la
galería del vehículo (lovable/05):
- Acción "Procesar con AI" disponible por foto individual y sobre la
  galería completa (selección múltiple para EP5-09).
- ANTES de confirmar, muestra el costo en créditos de la operación
  (incluido el costo TOTAL si es un procesamiento por lote) — llama a
  la Edge Function o a una consulta que calcule el costo sin ejecutar
  la operación todavía.
- Si el saldo (`tenants.ai_credit_balance`) es insuficiente, bloquea la
  acción con un mensaje claro y un enlace/botón hacia "Solicitar más
  créditos" (lovable/02, A11) — no permitas iniciar una operación que
  se sabe de antemano que no se puede pagar completa.
- Al confirmar, llama a `process-vehicle-photo` con las operaciones
  elegidas (enhance, background, plate_blur). El difuminado de placas
  (EP5-03) es la única operación que se aplica por default a toda foto
  exterior nueva — las demás son opt-in explícito del admin.
- Mientras procesa: la foto muestra un estado visible de "procesando"
  (ai_status), sin bloquear el resto de la galería.

**Cola de revisión (EP5-05, A6)** — pantalla APARTE del wizard de alta,
no dentro de él (es la recomendación explícita del riesgo de esta
épica):
- Lista de fotos con `ai_status = 'pending_review'`, agrupadas por
  vehículo.
- Al abrir una: comparador lado a lado (original vs. procesada) con
  divisor deslizable y zoom sincronizado.
- Acciones: Aprobar (pasa a `approved`, se convierte en `display_path`)
  · Rechazar — alteró el vehículo (repone el crédito: esto ya lo hace
  la Edge Function al recibir el rechazo, la UI solo dispara la acción
  y refleja el resultado) · Rechazar — mala calidad (NO repone crédito).
- "Volver al original" siempre disponible y gratuito, en cualquier
  momento, no solo durante la revisión.
- NO existe "Aprobar todas" — cada foto se revisa individualmente,
  incluso en un procesamiento por lote (EP5-09 permite procesar en
  lote, pero revisar sigue siendo uno por uno, a propósito).
- El motivo del rechazo queda visible en el historial de esa foto
  (`ai_reject_reason`).

**Video slideshow (EP5-06)**:
- Entrada: fotos APROBADAS del vehículo, en el orden de la galería,
  editable antes de generar (el admin puede reordenar solo para el
  video sin afectar el orden de la galería pública, o confirma si
  deben ser el mismo orden — si no está claro, pregúntamelo antes de
  decidir por tu cuenta).
- Muestra el costo en créditos antes de generar, igual que el
  procesamiento de fotos.
- Salidas 16:9 (sitio) y 9:16 (redes), duración 20–30s. Descargable y
  asociable al vehículo (queda como su video principal, EP2-13).
- Regenerar cuesta créditos otra vez — el sistema lo advierte
  explícitamente antes de confirmar, no lo cobra en silencio.

**Falla del proveedor (EP5-10)**:
- Si `process-vehicle-photo` reporta un error de proveedor: no se cobró
  crédito (ya lo garantiza la Edge Function con el refund automático),
  muestra un mensaje claro y un botón "Reintentar".
- Dejа explícito en la UI que el vehículo puede publicarse igual con
  las fotos originales, sin ninguna restricción — un proveedor caído
  nunca debe leerse como "no puedo publicar mi inventario".
```

## Qué NO hacer

- No agregues un botón "Aprobar todas" a la cola de revisión aunque parezca ahorrar tiempo — es una decisión explícita del proyecto que cada foto se revise individualmente, porque la regla dura (ninguna alteración del vehículo) no es verificable en lote.
- No integres la cola de revisión dentro del wizard de alta de `lovable/04` — el riesgo documentado de esta épica es exactamente que mezclar captura y revisión hace que publicar tome más de los 5 minutos del KPI 1; mantenlas separadas.
- No cobres créditos por "Volver al original" ni por reintentar después de una falla de proveedor sin cobro previo — ambas son explícitamente gratuitas/neutras en créditos.
- No proceses el difuminado de placas como opt-in — es la única operación que se aplica por default a toda foto exterior nueva (EP5-03).

## Criterio de terminado

- El costo en créditos se muestra antes de confirmar cualquier operación AI, y el saldo insuficiente bloquea la acción con un mensaje claro, verificado con un tenant de saldo bajo de prueba.
- La cola de revisión funciona con el comparador lado a lado, y ambos tipos de rechazo (alteración vs. calidad) producen el comportamiento correcto de créditos, verificado con al menos un caso de cada uno.
- El slideshow se genera con las salidas 16:9 y 9:16, avisa el costo antes de regenerar, y queda asociado como video principal del vehículo.
- Se probó el camino de falla del proveedor (aunque sea forzando un error desde el adaptador de prueba de `supabase/09`) y el vehículo sigue publicable con fotos originales sin restricción.
