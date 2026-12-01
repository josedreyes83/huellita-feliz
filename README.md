# Adopción Huellita Feliz — sitio web

Sitio de la fundación **Adopción Huellita Feliz** (rescate y adopción de perros y gatos en Bogotá).

## Estado
v1.1: intro animada (scrollytelling), catálogo con fotos reales y video, mapa esquemático de zonas de entrega por localidad y formulario de adopción en 3 pasos (peludito → zona → hogar).

## Stack
- Sitio público: `index.html` + `config.js` + `animales.js` (respaldo local del catálogo) + `data-upz.geojson` (112 UPZ de Bogotá, simplificado desde el repo `mapasbog`). Sin build.
- Backend: Supabase (proyecto `huellita-feliz`): tablas `animales`, `zonas`, `barrios_bloqueados`, `solicitudes`, `solicitudes_historial`, `config`, `admins`; bucket `fotos`. RLS: el público lee animales/zonas y crea solicitudes; solo los correos de `admins` gestionan.
- Panel de la fundación: `admin.html` (Supabase Auth; cola de triage, peluditos, zonas, ajustes).
- Mapa: MapLibre GL + tiles de OpenFreeMap; verificación de dirección con Nominatim (OSM) + point-in-polygon en el navegador.
- Avisos WhatsApp: trigger de Postgres (`pg_net`) → webhook n8n → WhatsApp Cloud API. Ver `n8n/README.md`.
- Animaciones: GSAP 3.12 + ScrollTrigger. Tipografías: Fredoka + Nunito Sans.
- Despliegue: Vercel (estático, auto-deploy desde `main`).

## Cómo actualizar el catálogo
Las fichas de los animales viven en `animales.js` (un objeto por animal, con comentarios que explican cada campo). Las fotos van en `img/` como WebP de 800x1000 (vertical 4:5) más una miniatura `-tiny.webp` de 24x30 para la carga progresiva.

Para agregar un animal:
1. Guarda su foto como `img/<id>.webp` (800x1000) y `img/<id>-tiny.webp` (24x30).
2. Copia un bloque de `animales.js`, cambia `id`, `nombre`, `foto` y los textos.
3. Haz commit y push a `main`; Vercel publica solo.

Para retirar un animal adoptado pon `disponible: false` (no borres la ficha).

Script de referencia para optimizar fotos (Python + Pillow):
```python
from PIL import Image, ImageOps
im = ImageOps.exif_transpose(Image.open('foto.jpeg'))
im = ImageOps.fit(im, (800, 1000), Image.LANCZOS, centering=(0.5, 0.45))
im.save('img/<id>.webp', 'WEBP', quality=78, method=6)
im.resize((24, 30)).save('img/<id>-tiny.webp', 'WEBP', quality=40)
```

## Páginas
- `/` portada: intro animada, criollos con orgullo, catálogo, historias de adopción (antes/después, solo si hay publicadas), mapa de zonas y formulario.
- `/p/<id>` ficha individual del peludito (`peludito.html` vía rewrite en `vercel.json`): galería, historia, cómo es en casa, qué incluye, qué pasa después, compartir.
- `/admin.html` panel de la fundación.

## Panel de la fundación
`https://huellita-feliz.vercel.app/admin.html`. Entra con un correo que esté en la tabla `admins` (se agregan desde Ajustes). Desde el panel se editan los peluditos (con subida de foto), el estado de cada UPZ, los barrios bloqueados y la configuración de avisos.

## Próximos pasos
1. Confirmar con la fundación nombres, sexo y edades (hoy varios están marcados como provisionales).
2. Conectar n8n + WhatsApp Cloud API (ver `n8n/README.md`).
3. Plantilla de WhatsApp aprobada por Meta para el primer mensaje al adoptante.

## Desarrollo local
Abrir `index.html` en el navegador, o `npx serve .`
