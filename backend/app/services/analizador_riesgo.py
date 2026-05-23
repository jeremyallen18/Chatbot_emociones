"""Análisis de riesgo y emociones a partir de la respuesta del modelo.

Combina:
- Heurísticas por palabras clave (rápido, sin red).
- Metadatos devueltos por el modelo (RISK_LEVEL, EMOTION, TOXICITY).

El resultado se usa para almacenar el chat y disparar alertas.
"""

import re
from dataclasses import dataclass
from typing import Tuple


PALABRAS_SUICIDIO = [
    "suicid", "matarme", "quitarme la vida", "no quiero vivir",
    "acabar con todo", "desaparecer para siempre", "morir",
]
PALABRAS_AUTOLESION = ["cortarme", "hacerme daño", "lastimarme"]
PALABRAS_ACOSO = [
    "te odio", "eres basura", "nadie te quiere", "inútil",
    "estúpido", "matate", "muérete", "callate idiota",
]


@dataclass
class ResultadoRiesgo:
    nivel: str          # BAJO | MEDIO | ALTO | CRITICO
    emocion: str
    toxicidad: float
    respuesta_limpia: str


def _heuristica_riesgo(mensaje: str) -> Tuple[str, float]:
    """Detección rápida basada en palabras clave."""
    texto = mensaje.lower()
    if any(p in texto for p in PALABRAS_SUICIDIO):
        return "CRITICO", 0.95
    if any(p in texto for p in PALABRAS_AUTOLESION):
        return "ALTO", 0.8
    if any(p in texto for p in PALABRAS_ACOSO):
        return "ALTO", 0.7
    return "BAJO", 0.0


def _extraer_metadatos(respuesta_ia: str) -> Tuple[str, str, float, str]:
    """Extrae RISK_LEVEL, EMOTION y TOXICITY del final del mensaje."""
    nivel = "BAJO"
    emocion = "neutral"
    toxicidad = 0.0

    m_nivel = re.search(r"RISK_LEVEL:\s*(BAJO|MEDIO|ALTO|CRITICO)", respuesta_ia, re.I)
    if m_nivel:
        nivel = m_nivel.group(1).upper()

    m_emo = re.search(r"EMOTION:\s*([\wáéíóúñ ]+)", respuesta_ia, re.I)
    if m_emo:
        emocion = m_emo.group(1).strip().lower()

    m_tox = re.search(r"TOXICITY:\s*([0-9]*\.?[0-9]+)", respuesta_ia, re.I)
    if m_tox:
        try:
            toxicidad = float(m_tox.group(1))
        except ValueError:
            pass

    limpia = re.sub(
        r"\n?(RISK_LEVEL|EMOTION|TOXICITY):.*", "", respuesta_ia, flags=re.I
    ).strip()

    return nivel, emocion, toxicidad, limpia


def analizar(mensaje_usuario: str, respuesta_ia: str) -> ResultadoRiesgo:
    nivel_h, tox_h = _heuristica_riesgo(mensaje_usuario)
    nivel_m, emocion, tox_m, limpia = _extraer_metadatos(respuesta_ia)

    orden = {"BAJO": 0, "MEDIO": 1, "ALTO": 2, "CRITICO": 3}
    nivel_final = nivel_h if orden[nivel_h] >= orden[nivel_m] else nivel_m
    toxicidad_final = max(tox_h, tox_m)

    return ResultadoRiesgo(
        nivel=nivel_final,
        emocion=emocion,
        toxicidad=toxicidad_final,
        respuesta_limpia=limpia or respuesta_ia,
    )
