# Aviso automático por WhatsApp (n8n)

Cuando alguien envía una solicitud en el sitio, Supabase llama a un webhook de n8n y n8n envía dos mensajes de WhatsApp: uno al adoptante (confirmación con número de radicado) y uno a la fundación (resumen con puntaje y enlace al panel).

```
Formulario → Supabase (insert en solicitudes)
           → trigger notificar_solicitud() → POST n8n_webhook_url
           → n8n: Armar mensajes → WhatsApp Cloud API → adoptante + fundación
```

## 1. Requisitos
- Una instancia de n8n accesible por internet (n8n Cloud o la tuya).
- WhatsApp Cloud API de Meta (gratis hasta 1.000 conversaciones/mes):
  1. En https://developers.facebook.com crea una app de tipo *Business* y agrega el producto **WhatsApp**.
  2. Anota el **Phone number ID** y genera un **token permanente** (System User con permiso `whatsapp_business_messaging`).
  3. Verifica el número de la fundación como remitente (o usa el número de prueba mientras tanto; el de prueba solo escribe a 5 números registrados).
  4. Para escribir primero al adoptante, Meta exige una **plantilla aprobada** si han pasado más de 24 h sin que la persona escriba. Como el adoptante acaba de enviar el formulario (no ha escrito por WhatsApp), lo más seguro es registrar una plantilla `confirmacion_solicitud` con el mismo texto del nodo *Armar mensajes* y cambiar el cuerpo del nodo a `type: 'template'`. Durante pruebas, el mensaje de texto libre funciona con los números registrados en la app.

## 2. Importar el flujo
1. En n8n: *Workflows → Import from file* → `huellita-whatsapp.json`.
2. Crea una credencial **Header Auth** llamada `Meta WhatsApp Bearer`: Name `Authorization`, Value `Bearer <TU_TOKEN>`. Asígnala a los dos nodos HTTP.
3. Define la variable de entorno `WA_PHONE_ID` en n8n (Settings → Variables, o en `.env`), con el Phone number ID.
4. Activa el workflow y copia la **Production URL** del nodo Webhook (termina en `/webhook/huellita-solicitud`).

## 3. Conectar con Supabase
En el panel (`admin.html` → Ajustes) pega la URL del webhook y el WhatsApp de la fundación, y toca **Probar aviso**. Eso actualiza la tabla `config`; el trigger de Postgres lee esa URL en cada solicitud nueva.

Alternativa sin panel (SQL en Supabase):
```sql
update config set valor = 'https://TU-N8N/webhook/huellita-solicitud' where clave = 'n8n_webhook_url';
update config set valor = '573001234567' where clave = 'whatsapp_fundacion';
```

## 4. Payload que recibe n8n
```json
{
  "evento": "solicitud_nueva",
  "id": "uuid", "radicado": 12, "estado": "nueva", "puntaje": 8,
  "nombre": "Ana Pérez", "telefono": "3001234567",
  "animal": "Princesa", "localidad": "Usaquén", "barrio": "Cedritos",
  "upz": "Los Cedros", "zona_estado": "go",
  "whatsapp_fundacion": "573001234567", "created_at": "2026-11-30T23:00:00Z"
}
```
`zona_estado` vale `go`, `wait` o `stop`; el nodo *Armar mensajes* cambia el texto según el caso (en `stop` explica por qué no hay entrega y ofrece hogar de paso).

## 5. Si prefieres Twilio en vez de Meta
Reemplaza los dos nodos HTTP por el nodo **Twilio** (Send SMS/WhatsApp) con `From: whatsapp:+14155238886` (sandbox) y `To: whatsapp:+{{ $json.tel }}`. El resto del flujo no cambia.
