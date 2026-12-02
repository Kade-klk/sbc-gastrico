# Protocolo Clínico y de Conocimiento — SBC Cáncer Gástrico

Fuente documental base: Caguazango et al. (2026), *Multifactorial ecological framework for intestinal-type gastric cancer*, Cancer Epidemiology 104, 103198.
Nota de alcance: El artículo propone un marco conceptual ecológico para generar hipótesis y orientar prevención/vigilancia, no un modelo predictivo cuantitativo ni un sistema de puntuación cerrado. Los umbrales numéricos y pesos implementados en el motor son PROVISIONALES hasta su validación con el experto clínico.

## 1. Cascada de Correa, alcance y factores protectores
- **[P1]** El modelo articula la carcinogénesis gástrica de tipo intestinal a lo largo de la cascada de Correa: gastritis leve (MG), gastritis crónica no atrófica (NACG), gastritis atrófica multifocal sin metaplasia intestinal (MAGWM), metaplasia intestinal (IM), displasia (DYS) y cáncer gástrico (GC).
- **[P2]** La metaplasia intestinal (IM) actúa como un umbral funcional en la cascada de Correa donde la regresión histológica es limitada y la capacidad de resiliencia/recuperación de la mucosa se reduce frente a etapas previas como MAGWM; los estadios avanzados (IM, DYS) requieren estratificación y vigilancia clínica, mientras que GC corresponde a neoplasia invasiva en manejo especializado.
- **[P3]** Los determinantes pueden actuar como factores de riesgo (impulsando progresión) o como factores protectores (modulando o frenando la progresión en etapas previas al umbral de no retorno). [PENDIENTE ENTREVISTA: confirmar regla exacta de anulación de protectores a partir de IM/DYS/GC].

## 2. Dimensión Simbiótica
- **[P4]** Aunque cerca del 50% de la población mundial porta Helicobacter pylori, solo una minoría (1–3%) desarrolla cáncer gástrico; por ello H. pylori se interpreta como un patobionte cuyo comportamiento benigno o patogénico depende del contexto ecológico, la respuesta del huésped y factores adicionales.
- **[P5]** La persistencia de H. pylori sin erradicación o con cepas de mayor virulencia (como CagA+ / VacA s1m1) y coinfecciones/interacciones microbianas (como virus de Epstein-Barr o disbiosis gástrica) se asocian a mayor alteración del microambiente gástrico; sin embargo, la erradicación por sí sola no elimina por completo el riesgo cuando ya existen lesiones avanzadas.
- **[P6]** Las interacciones entre determinantes simbióticos y conductuales/ambientales (por ejemplo, H. pylori con dieta alta en sal o tabaquismo) reflejan dinámicas multifactoriales. [PENDIENTE ENTREVISTA: confirmar si las sinergias R40/R41 son solo informativas o modifican el nivel global].

## 3. Dimensión Conductual
- **[P7]** Hábitos conductuales como el consumo elevado de sal, alimentos procesados/curados/ahumados, tabaquismo y alcohol figuran entre los determinantes modificables asociados a mayor riesgo o progresión en el marco multifactorial. [PENDIENTE ENTREVISTA / PROVISIONAL: validar umbrales numéricos de días/semana de ahumados y paquetes-año].
- **[P8]** El consumo de frutas y verduras (y micronutrientes/antioxidantes asociados) se contempla como factor protector en el modelo ecológico. [PENDIENTE ENTREVISTA / PROVISIONAL: validar umbral de consumo protector y su alcance por etapa].

## 4. Dimensión Biológica
- **[P9]** La edad opera como marcador temporal acumulativo de exposición a determinantes a lo largo del tiempo, y los antecedentes familiares / susceptibilidad del huésped forman parte de la dimensión biológica. [PENDIENTE ENTREVISTA / PROVISIONAL: validar corte de edad >= 50 años y reglas de antecedentes familiares/gástricos].

## 5. Dimensión Ambiental y Contexto Regional (Nariño)
- **[P10]** La dimensión ambiental abarca ubicación geográfica (como altitud o residencia en zonas de distinta incidencia), calidad del agua de consumo y exposiciones ocupacionales/químicas. [PENDIENTE ENTREVISTA / PROVISIONAL: validar R2 refrigeración, R3 años de exposición y criterios de zona de alta incidencia].
- **[P11]** El marco contrasta patrones territoriales en Nariño —incluyendo zonas andinas/de montaña con mayor carga como Túquerres, el contexto de Pasto y perfiles costeros como Tumaco (donde se mencionan factores protectores como helmintos y patrones alimentarios locales)— como ejemplos ilustrativos de heterogeneidad ecológica.
```[cite: 1, 2, 3, 4, 5, 6, 7, 9]

### Cómo aplicarlo en tus reglas (`kb/dim_*.pl`)

Con este borrador en `docs/protocolo.md`, ya puedes empezar a sustituir los `P?` en tus archivos de `kb/` por los párrafos correspondientes (por ejemplo, `R30:P5`, `R40:P6`, `R20:P7`, `R25:P8`, `R10:P9`, `R1:P10` / `R4:P10`), manteniendo siempre la etiqueta `PROVISIONAL` en los comentarios de umbrales que aún no ha validado el experto[cite: 1, 3, 4, 6, 7, 9].

¿Quieres que actualicemos las citas `P#` en `kb/dim_*.pl` según este borrador o prefieres integrar ya el módulo de explicación (`src/explicacion.pl`) con el servidor y la interfaz web?