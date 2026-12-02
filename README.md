# SBC de orientación preliminar sobre cáncer gástrico

Prototipo académico en SWI-Prolog para presentar una orientación preliminar de factores relacionados con la progresión por la cascada de Correa. Organiza reglas en cuatro dimensiones: ambiental, biológica, conductual y simbiótica.

## Alcance y uso responsable

El marco ecológico de referencia es conceptual; el puntaje y sus umbrales no son un modelo clínico validado. La aplicación es una herramienta de apoyo a la decisión, no diagnostica ni reemplaza la valoración profesional. La Ley 1581 de 2012 aplica: el prototipo no está preparado para gestionar datos personales o de salud; use únicamente datos sintéticos.

La etapa histopatológica se recibe como dato y no se deduce. El resultado `gc` informa remisión oncológica; el prototipo no evalúa ni diagnostica cáncer.

## Requisitos

- SWI-Prolog instalado y disponible como `swipl` en PATH.
- Windows PowerShell (los comandos siguientes se ejecutan desde la raíz del proyecto).

## Ejecutar

```powershell
swipl -s servidor.pl
```

La interfaz queda disponible en `http://127.0.0.1:8080/` y la evaluación JSON en `POST /api/evaluar`.
El puerto predeterminado es 8080; puede elegirse otro en PowerShell antes de iniciar el servidor:

```powershell
$env:SBC_PORT = '8081'
swipl -s servidor.pl
```

## Probar y validar la base de conocimiento

```powershell
swipl -g run_tests -t halt tests/test_motor.pl
swipl -g validar_kb -t halt -s src/adquisicion.pl
```

El módulo de adquisición comprueba IDs duplicados, trazabilidad pendiente, referencias a párrafos inexistentes, variables de regla sin dominio y variables sin campo en el formulario. Detalles del flujo de mantenimiento: [docs/adquisicion.md](docs/adquisicion.md).

## Documentación

- [docs/protocolo.md](docs/protocolo.md): borrador conceptual y correspondencia preliminar de reglas. No es una transcripción de entrevista; esa evidencia debe añadirse y verificarse.
- [docs/red_inferencia.drawio](docs/red_inferencia.drawio): flujo de inferencia del prototipo.
- [docs/arbol_conocimiento.drawio](docs/arbol_conocimiento.drawio): organización de dimensiones y conocimiento.
