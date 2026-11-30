## Resumen
Describe brevemente qué cambia este Pull Request y por qué.

## Tipo de cambio
- [ ] Nueva característica (`feat`)
- [ ] Corrección de error (`fix`)
- [ ] Refactorización (`refactor`)
- [ ] Arte / Escenarios / Audio
- [ ] Documentación (`docs`)

## Pruebas realizadas
- [ ] Ejecuté `godot --headless --path . --script res://tests/smoke_test.gd` sin fallos
- [ ] Probé el flujo afectado manualmente en PC / Android (indicar qué pantallas o peleas se probaron)

## Lista de verificación
- [ ] Se respetan las reglas de `AGENTS.md` (nodos visuales en `.tscn`, sin sobrescribir ajustes del editor, controles en `project.godot`)
- [ ] Si se añadieron o modificaron sprites/escenarios, cumplen con `INTEGRATION_RULES.md` (`512×512`, `BASELINE = 488`, escala uniforme)
- [ ] No se incluyen archivos temporales, `.import`, `.godot/`, `__pycache__/` ni compilaciones (`builds/`, `.apk`)
