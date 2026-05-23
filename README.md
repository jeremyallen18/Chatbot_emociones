# SafeMind AI — Plataforma de Apoyo Emocional y Prevención del Ciberacoso

Aplicación multiplataforma con inteligencia artificial capaz de detectar estados
emocionales, identificar ciberacoso y prevenir conductas de riesgo (incluyendo
ideación suicida), ofreciendo respuestas empáticas y escalado a recursos de
ayuda profesional.

## Tecnologías

| Capa | Tecnología |
|------|-----------|
| Frontend | Flutter (Android, iOS, Web, Desktop) |
| Backend  | Python + FastAPI |
| IA | OpenRouter API |
| Base de datos | MySQL |
| Autenticación | JWT |
| Notificaciones | Firebase Cloud Messaging |

## Estructura del proyecto

```
Chat_Support/
├── backend/          # API FastAPI + lógica IA
│   ├── app/
│   │   ├── api/          # Endpoints (auth, chat, emociones, reportes)
│   │   ├── core/         # Configuración, seguridad, dependencias
│   │   ├── models/       # Modelos SQLAlchemy
│   │   ├── schemas/      # Esquemas Pydantic
│   │   └── services/     # OpenRouter, análisis emocional, riesgo
│   ├── database/         # Scripts SQL
│   ├── requirements.txt
│   └── .env.example
├── frontend/         # App Flutter
│   └── lib/
│       ├── core/
│       ├── models/
│       ├── services/
│       ├── screens/
│       ├── widgets/
│       └── providers/
└── docs/             # Documentación adicional
```

## Puesta en marcha rápida

### 1. Backend

```bash
cd backend
python -m venv venv
venv\Scripts\activate          # Windows
pip install -r requirements.txt
copy .env.example .env         # editar con tus credenciales
python main.py                 # arranca el servidor y muestra las IPs
```

API disponible en `http://localhost:8000` · Documentación en `/docs`.

### 2. Base de datos

```bash
mysql -u root -p < backend/database/schema.sql
```

### 3. Frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run
```

### 4. Configuración desde la app

1. Abre la app y pulsa el icono **⚙️ Configuración** (arriba a la derecha en
   las pantallas de Login o Chat).
2. Introduce:
   - **Host / IP** del servidor (ej. `192.168.1.50` para tu PC en red local,
     `10.0.2.2` para emulador Android, o un dominio público).
   - **Puerto** del backend (por defecto `8000`).
   - **HTTPS** si tu servidor tiene certificado.
   - **API key de OpenRouter** (la obtienes en https://openrouter.ai/keys).
3. Pulsa **Probar conexión** para validar que el backend responde.
4. Pulsa **Guardar configuración**.

La clave de OpenRouter se almacena de forma segura en el dispositivo y se
envía al backend en cada petición mediante la cabecera `X-OpenRouter-Key`.

### Levantar el backend accesible por IP de red local

Basta con ejecutar:

```bash
cd backend
python main.py
```

El servidor escucha en `0.0.0.0:8000` y al iniciar imprime un banner con
las IPs locales detectadas, por ejemplo:

```
================================================================
  SafeMind AI  ·  servidor iniciado
================================================================
  Local:         http://127.0.0.1:8000
  Documentación: http://127.0.0.1:8000/docs

  Accesible en red local desde otros dispositivos:
     ► http://192.168.1.50:8000

  En la app Flutter → ⚙ Configuración:
     Host:   192.168.1.50
     Puerto: 8000
================================================================
```

Si vas a conectarte desde otro dispositivo, abre el puerto en el firewall:

```powershell
netsh advfirewall firewall add rule name="SafeMind" dir=in action=allow protocol=TCP localport=8000
```

## Niveles de riesgo

| Nivel | Descripción | Acción |
|-------|-------------|--------|
| BAJO | Conversación normal | Respuesta estándar |
| MEDIO | Malestar emocional | Apoyo y guía |
| ALTO | Acoso / autolesión | Alerta + escalado |
| CRÍTICO | Indicadores suicidas | Protocolo de emergencia |

## Aviso importante

Esta aplicación **no sustituye** la atención profesional de salud mental.
En caso de emergencia, contacta con líneas de ayuda locales:
- España: **024** (Línea de atención a la conducta suicida)
- México: **800 290 0024** (SAPTEL)
- Argentina: **135** (Centro de Asistencia al Suicida)
