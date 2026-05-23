# Arquitectura — SafeMind AI

## Flujo de un mensaje

```
Usuario (Flutter)
      │
      ▼
POST /chat/send  ── JWT
      │
      ▼
FastAPI (chat.py)
      │
      ├──► historial reciente (MySQL)
      │
      ▼
openrouter_service.generar_respuesta_ia()
      │
      ▼
OpenRouter (modelo LLM)
      │
      ▼
analizador_riesgo.analizar()
   ├─ heurística por palabras clave
   └─ metadatos del modelo (RISK_LEVEL / EMOTION / TOXICITY)
      │
      ▼
Persistencia: chats, emociones, (alertas si ALTO/CRITICO)
      │
      ▼
Respuesta JSON → Flutter (BurbujaMensaje + diálogo de crisis si aplica)
```

## Niveles de riesgo

| Nivel | Origen | Acción de la app |
|-------|--------|------------------|
| BAJO | conversación normal | guarda chat, sin alerta |
| MEDIO | malestar emocional | tono empático reforzado |
| ALTO | acoso o autolesión | crea Alerta + sugiere recursos |
| CRITICO | ideación suicida | crea Alerta + diálogo de emergencia |

## Seguridad

- Hash bcrypt para contraseñas.
- JWT con expiración configurable.
- CORS abierto solo en desarrollo (ajustar en producción).
- Validación Pydantic en todos los endpoints.
- Almacenamiento seguro del token en el cliente (`flutter_secure_storage`).

## Próximos pasos sugeridos

1. Añadir migraciones con Alembic.
2. Integrar Firebase Cloud Messaging para alertas a tutores/moderadores.
3. Panel web de moderación (Flutter Web reutilizando la misma API).
4. Pruebas unitarias del `analizador_riesgo` con corpus en español.
5. Rate limiting (slowapi) y registro estructurado (loguru).
