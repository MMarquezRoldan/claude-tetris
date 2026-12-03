---
name: clima
description: Consulta el clima actual y el pronóstico de los próximos días para la ubicación local del usuario (detectada por IP) o para una ciudad concreta. Úsala cuando el usuario pregunte por el clima, el tiempo, la temperatura, si va a llover, o invoque /clima.
argument-hint: "[ciudad] [días]"
allowed-tools: PowerShell
---

# Clima

Obtén el clima con el script incluido, que consulta wttr.in (sin API key).

## Cómo ejecutarlo

Con la herramienta PowerShell:

```powershell
& "${CLAUDE_SKILL_DIR}/scripts/clima.ps1" -Ciudad "<ciudad>" -Dias <n>
```

- `-Ciudad`: opcional. Si el usuario no indica lugar, omítelo: se usa la ubicación local detectada por la IP pública.
- `-Dias`: opcional, de 1 a 3 (por defecto 3).

Argumentos recibidos: `$ARGUMENTS`. Si incluyen un nombre de lugar, pásalo como `-Ciudad`; si incluyen un número, como `-Dias`.

## Respuesta

- Responde en español con un resumen breve: ubicación, condición actual, temperatura y sensación térmica, y el pronóstico día a día.
- Si el usuario hizo una pregunta concreta (p. ej. "¿necesito paraguas?"), respóndela directamente a partir de la probabilidad de lluvia.
- Si la ubicación detectada por IP no parece la correcta, menciónalo y sugiere indicar la ciudad.
- Si el script falla (sin red o servicio caído), informa del error tal cual; no inventes datos.
