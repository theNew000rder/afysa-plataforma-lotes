# Claude Code 04 · Sitemap automático e invalidación de caché end-to-end

**Herramienta:** Claude Code (sin Supabase MCP — es la integración entre la base de datos y la capa de pre-rendering, ambas ya construidas)
**Historias:** EP3-07 (sitemap y robots), EP3-08 (retiro de vendidos con redirección — verificación de la invalidación instantánea)
**Depende de:** `supabase/09` (función `invalidate-prerender-cache`), `claude-code/02` (endpoint de purga del worker), `lovable/06` y `lovable/07` (rutas públicas y metadatos ya existen para tener algo que listar en el sitemap).
**Bloquea:** `claude-code/05` (verificación de indexación necesita un sitemap real y aceptado).

---

## Contexto para pegar en Claude Code

```
Adjunto E1-epica-3-sitio-publico-seo.md (EP3-07, EP3-08). El webhook de
invalidación de caché (supabase/09, invalidate-prerender-cache) y el
endpoint de purga del worker de pre-rendering (claude-code/02) ya
existen por separado. Este prompt los conecta de extremo a extremo y
construye la generación del sitemap.
```

## Prompt

```
1. Implementa la generación de `sitemap.xml` a partir de la base de
   datos (no a mano): incluye home, categorías visibles, fichas
   publicadas y visibles (disponible/apartado), servicio especial si
   está activo, nosotros, contacto, aviso de privacidad. Excluye
   vendidos, borradores, categorías ocultas y la ruta de login
   (admin_login_path de site_settings) — este último punto es crítico,
   ver C4 en 00-CONTRADICCIONES-Y-SUPUESTOS.md: la ruta de login no
   debe aparecer NI en el sitemap NI en robots.txt.
2. `lastmod` de cada entrada debe reflejar la fecha real de la última
   modificación de esa página (updated_at de vehicles/categories/
   content_blocks/services según corresponda), no la fecha de
   generación del sitemap completo.
3. Decide dónde vive la generación: como parte del worker de
   pre-rendering (claude-code/02, más simple si ya tiene acceso a la
   base) o como una función aparte que el worker consulta. Documenta la
   decisión.
4. Conecta el sitemap y `robots.txt` a la regeneración: se disparan al
   publicar, despublicar o cambiar de estado un vehículo, o al activar/
   desactivar una categoría o un servicio — usando el mismo webhook de
   invalidate-prerender-cache de supabase/09, extendido para que
   también dispare la regeneración del sitemap (no dupliques el
   mecanismo de disparo).
5. Verifica de extremo a extremo (EP3-08): marca un vehículo de prueba
   como 'vendido' en la base de datos, y confirma en menos de lo que
   tarda la propagación normal (documenta cuánto tarda) que:
   - Su URL responde 301 hacia su categoría principal (o al catálogo
     general si la categoría está oculta).
   - Sale del sitemap.xml en la siguiente consulta.
   - La caché de pre-rendering de esa URL específica ya no sirve la
     versión vieja.
6. Verifica `robots.txt`: permite el rastreo general, declara la URL
   del sitemap, y al buscar la ruta de login dentro del archivo, no
   aparece ninguna mención.
```

## Qué NO hacer

- No generes el sitemap con un cron periódico como único mecanismo "porque es más simple" — EP3-07 exige que se regenere al publicar/despublicar/cambiar estado, no solo cada N horas; un cron puede ser un respaldo, no el mecanismo primario.
- No incluyas la ruta de login en `robots.txt` ni siquiera como `Disallow` — es la contradicción C4 explícita del proyecto: eso revela justo lo que se quería ocultar.
- No dejes la redirección 301 de un vehículo vendido dependiendo únicamente de la caché de pre-rendering — el 301 debe funcionar también para tráfico que no pasa por el worker (verifica el comportamiento directo contra Lovable/Supabase, no solo contra la capa cacheada).

## Criterio de terminado

- `sitemap.xml` y `robots.txt` se generan desde la base de datos y excluyen correctamente lo que deben excluir.
- La prueba de extremo a extremo del punto 5 se ejecutó con un vehículo real marcado como vendido y los tres efectos (301, fuera del sitemap, caché invalidada) se confirmaron.
- `robots.txt` no menciona la ruta de login bajo ninguna forma.
