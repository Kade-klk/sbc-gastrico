# Adquisición y mantenimiento del conocimiento

Las reglas ejecutables están en `kb/dim_*.pl`; los dominios admitidos por la interfaz y el API se declaran en `kb/dominios.pl`. Los cambios de reglas deben ser revisados por el responsable académico y contrastados con evidencia de la fuente y del experto. No se deben cambiar umbrales clínicos por inferencia del desarrollador.

Después de editar reglas o dominios, desde la raíz del proyecto se ejecuta:

```powershell
swipl -g validar_kb -t halt -s src/adquisicion.pl
```

El validador informa IDs duplicados, trazabilidad `P?`, trazas mal formadas, variables usadas por reglas sin dominio, referencias a párrafos inexistentes y variables de reglas sin campo en el formulario. Si encuentra alguno de esos problemas, termina con error. Esta comprobación es estructural: no certifica que un párrafo respalde médicamente una regla ni que la entrevista se haya transcrito correctamente. Esa revisión se hace manualmente contra las fuentes primarias.

Cada cambio debe incluir la regla o dominio actualizado, su trazabilidad y pruebas sintéticas pertinentes. Se conserva el historial con Git: revisar el diff, registrar cambios con un mensaje que indique la regla afectada y no sobrescribir la evidencia de validación previa. La transcripción de la entrevista y sus decisiones deben mantenerse como fuente documental verificable, con autorización y control de acceso adecuados. La Ley 1581 de 2012 aplica; este prototipo no debe recibir datos personales o de salud identificables.
