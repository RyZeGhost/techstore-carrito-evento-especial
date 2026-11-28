# Documentación Técnica Completa — SecureHome Seguridad

**Fecha de emisión:** 2026-11-28  
**Repositorio:** `RyZeGhost/techstore-carrito-evento-especial` (rama de trabajo `docs/documentacion-tecnica-securehome`)  
**Destino del documento:** `docs/DOCUMENTACION-TECNICA.md`  
**Audiencia:** desarrollador nuevo que debe hacerse cargo del proyecto.

---

## 0. Advertencia metodológica

Este documento se redactó **solo con evidencia presente en el repositorio y en la copia de seguridad local de SecureHome**. No existe en este entorno un repositorio denominado `ecommerce-chile`; la aclaración del usuario fue que “el ecommerce se trata de la copia de seguridad de SecureHome” (`README.md:1`, `README.md:3`).

Por tanto:

1. **No existen** `CLAUDE.md`, `docs/architecture/EAD.md`, `docs/ROADMAP.md`, `docs/HANDOFF.md`, `docs/architecture/ARB-review-fase1.md`, `docs/architecture/canal-whatsapp.md`, `ADR-template.md`, `services/*`, `apps/storefront`, `packages/shared`, `packages/contracts`, `infra/terraform`, `docker-compose.yml`, `Dockerfile` ni `.github/workflows`. Cualquier afirmación sobre esos artefactos se marca como **Sin evidencia en el repo — a confirmar**.
2. Existen 15 ADR reales en `docs/adr/` (`docs/adr/README.md:17-33`). Los ADR-016 a ADR-021 **no existen** y se documentan como **Sin evidencia en el repo — a confirmar**.
3. El formato solicitado (Status, Fecha, Context, Decision, Justificación Técnica, Trade-offs, Alternativas descartadas, Referencias) se aplica a los 15 ADR existentes. Los campos sin respaldo explícito se marcan literalmente con la frase indicada; no se completan por inferencia.
4. Se distingue en todo momento entre **lo que el código hace hoy** y **lo que los documentos planifican o proponen**. Los ADR con estado **Propuesto** no se presentan como implementados (`docs/adr/README.md:10-12`).

---

# PARTE 1 — ADR COMPLETOS

## 1.1 Índice de decisiones

| ADR | Título | Estado | Fecha | Archivos de código que implementan la decisión |
|---|---|---|---|---|
| 001 | Separar el motor determinista del carrito de sesión de Shopify | Aceptado | 2026-11-27 | `carrito_evento_especial/imperativo.py`, `poo.py`, `funcional.py`; `copia_seguridad_securehome_20261127_232405/tema/assets/combo-carrito.js` |
| 002 | Exigir paridad byte-exacta entre los tres paradigmas del kit | Aceptado | 2026-11-27 | `carrito_evento_especial/comparar_resultados.py:1-9`; `resultado_*.json`; `tests/test_carrito_kit.py:61-66` |
| 003 | Cliente Shopify único con client credentials, backoff y logs | Aceptado | 2026-11-27 | `shopify_client.py:66-78,106-128,131-208`; `scripts/poblar_catalogo.py`, `scripts/actualizar_tema.py`, `scripts/estilizar_tema.py` |
| 004 | Catálogos JSON como fuente de verdad local e importación idempotente | Supersedido por ADR-015 | 2026-11-27 | `carrito_evento_especial/catalogo_shopify.json`; `scripts/poblar_catalogo.py:168-176,337-391` |
| 005 | API HTTP mínima con la librería estándar | Supersedido por ADR-015 | 2026-11-27 | `scripts/api_carrito.py` (archivado; `ADR-005:9`) — sin archivo activo |
| 006 | Mantener tres paradigmas con un contrato de salida común | Aceptado | 2026-11-28 | `carrito_evento_especial/imperativo.py`, `poo.py`, `funcional.py`, `comparar_resultados.py:8` |
| 007 | Unificar y hacer configurable la versión de Admin API | Propuesto | 2026-11-28 | `shopify_client.py:39`; `.env.example:17`; `carrito_evento_especial/catalogo_shopify.json` (`meta`) |
| 008 | Prohibir SKU o variante artificial con descuento embebido | Aceptado | 2026-11-28 | `copia_seguridad_securehome_20261127_232405/tema/sections/combo_oferta.liquid:8-11,34-41`; `tests/test_carrito_kit.py:19,68-72` |
| 009 | Usar `KIT10` como descuento real y aceptar la divergencia de totales | Aceptado | 2026-11-28 | `combo-carrito.js:8,167-208`; `combo_oferta.liquid:56-61,106`; `carrito_evento_especial/ARQUITECTURA_SESION.md:60-62` |
| 010 | Sincronizar el carrito en vivo por AJAX, sin recarga `F5` | Aceptado | 2026-11-28 | `combo-carrito.js:186-208,236-265,277-300`; `combo_oferta.liquid:73-106`; `layout/theme.liquid:162` |
| 011 | Publicar en el tema Horizon y respaldar fuera de Git | Aceptado | 2026-11-28 | `.gitignore:7-8`; `copia_seguridad_securehome_20261127_232405/tema/layout/theme.liquid`; `VERIFICACION.txt:1-18` |
| 012 | Calcular en CLP entero; migrar textos del kit a `locales` | Aceptado para montos; i18n propuesto | 2026-11-28 | `carrito_evento_especial/imperativo.py:440-445`; `combo-carrito.js:24-25`; `tema/locales/` |
| 013 | Verificar por pruebas, demo, hash y simulación; declarar límites | Aceptado | 2026-11-28 | `tests/test_carrito_kit.py:16-19,44-72`; `comparar_resultados.py:8`; `VERIFICACION.txt:6-17` |
| 014 | Gobernar documentación histórica y estado Git sin commit implícito | Propuesto | 2026-11-28 | `.gitignore:1-8`; `docs/adr/README.md:7-13`; `git status --short` |
| 015 | Eliminar el catálogo general obsoleto del repositorio activo | Aceptado | 2026-11-28 | `README.md:5,122-142`; `tests/test_carrito_kit.py:44-50`; `scripts/poblar_catalogo.py:24,27-33` |
| 016 | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar |
| 017 | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar |
| 018 | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar |
| 019 | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar |
| 020 | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar |
| 021 | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar | Sin evidencia en el repo — a confirmar |

---

## 1.2 ADR-001 — Separar el motor determinista del carrito de sesión de Shopify

- **Status:** Aceptado (`docs/adr/ADR-001-separacion-motor-y-sesion.md:3`)
- **Fecha:** 2026-11-27 (`docs/adr/ADR-001-separacion-motor-y-sesion.md:4`)
- **Context:** Shopify identifica el carrito con una cookie de sesión `cart`; un proceso Python externo no puede decidir de forma segura qué carrito mutar sin recibir ese token, lo que acoplaría el motor a la plataforma (`docs/adr/ADR-001-separacion-motor-y-sesion.md:10`; `carrito_evento_especial/ARQUITECTURA_SESION.md:7-9`).
- **Decision:** Los tres motores calculan solo SKU, cantidades, descuentos y regalo; la aplicación al carrito activo se delega al tema mediante `/cart/add.js`, `/cart/update.js` o permalinks (`docs/adr/ADR-001-separacion-motor-y-sesion.md:14`; `carrito_evento_especial/ARQUITECTURA_SESION.md:17-20`).
- **Justificación Técnica:** La sesión nunca sale del navegador y el motor permanece puro, reproducible y testeable (`docs/adr/ADR-001-separacion-motor-y-sesion.md:25-27`).
- **Trade-offs**
  - **Ventajas:** (1) motor independiente de Shopify (`ADR-001:25`); (2) resultado determinista y paritable (`ADR-001:27`); (3) la sesión del comprador no se exporta (`ARQUITECTURA_SESION.md:18`).
  - **Desventajas:** (1) la integración vive en el tema y no en Python (`ADR-001:26`); (2) requiere coordinar dos despliegues (código y tema) (`ADR-001:27`); (3) la validación visual real quedó limitada por contraseña de la tienda (`ADR-001:28`).
  - **Riesgos:** (1) cambios en las rutas `/cart/*.js` rompen la integración (`ADR-010:38`); (2) el tema puede reemplazar el HTML del carrito (`combo-carrito.js:290-300`); (3) sin acceso visual no se puede afirmar UX validada (`ADR-013:24-35`).
- **Alternativas descartadas:** enviar `cart_token` al Python, implementar la regla solo en Liquid, mantener un carrito propio y crear un producto artificial con descuento embebido (`docs/adr/ADR-001-separacion-motor-y-sesion.md:18-21`).
- **Referencias:** `docs/adr/ADR-001-separacion-motor-y-sesion.md`; `carrito_evento_especial/ARQUITECTURA_SESION.md:5-28`; `carrito_evento_especial/imperativo.py`; `carrito_evento_especial/poo.py`; `carrito_evento_especial/funcional.py`.

## 1.3 ADR-002 — Exigir paridad byte-exacta entre los tres paradigmas del kit

- **Status:** Aceptado (`docs/adr/ADR-002-paridad-byte-exacta-tres-paradigmas.md:3`)
- **Fecha:** 2026-11-27 (`docs/adr/ADR-002-paridad-byte-exacta-tres-paradigmas.md:4`)
- **Context:** Existieron un desajuste de esquema (`precio_original` vs. `precio_unitario_original`) y la conversión de 141 saltos LF a CRLF por Windows; con totales iguales los archivos seguían siendo distintos (`docs/adr/ADR-002-paridad-byte-exacta-tres-paradigmas.md:10`).
- **Decision:** Escritura con `encoding="utf-8"`, `newline="\n"`, `ensure_ascii=False`, `indent=2` y salto final; esquema normalizado y huella canónica `0B99768E…DED26093` de 2.472 bytes (`docs/adr/ADR-002-paridad-byte-exacta-tres-paradigmas.md:14`; `tests/test_carrito_kit.py:16,61-66`).
- **Justificación Técnica:** La igualdad semántica se valida con `assert imp == poo == fun` (`carrito_evento_especial/comparar_resultados.py:8`) y la byte-exacta con SHA-256 (`tests/test_carrito_kit.py:64-66`).
- **Trade-offs**
  - **Ventajas:** (1) evidencia académica verificable (`comparar_resultados.py:9`); (2) detección de cambios accidentales de esquema (`ADR-002:10`); (3) control de saltos de línea multiplataforma (`ADR-002:14`).
  - **Desventajas:** (1) código repetido (`ADR-002:26`); (2) restricción fuerte a la evolución (`ADR-002:26`); (3) exige réplica manual en tres motores (`ADR-006:29`).
  - **Riesgos:** (1) una mejora en un motor rompe la huella (`ADR-002:26`); (2) editores Windows reintroducen CRLF (`ADR-002:10`); (3) cambiar el JSON canónico para igualar el checkout destruiría la huella (`ADR-009:22`).
- **Alternativas descartadas:** refactorizar a biblioteca común, comparar solo totales y dejar que Windows convierta LF en CRLF (`docs/adr/ADR-002-paridad-byte-exacta-tres-paradigmas.md:18-20`).
- **Referencias:** `docs/adr/ADR-002-paridad-byte-exacta-tres-paradigmas.md`; `carrito_evento_especial/comparar_resultados.py:1-9`; `tests/test_carrito_kit.py:61-66`.

## 1.4 ADR-003 — Cliente Shopify único con client credentials, backoff y logs

- **Status:** Aceptado (`docs/adr/ADR-003-cliente-shopify-unico.md:3`)
- **Fecha:** 2026-11-27 (`docs/adr/ADR-003-cliente-shopify-unico.md:4`)
- **Context:** La app entrega `shpss_...` como Client Secret, no un token `shpat_...`; Shopify limita tasa y los fallos debían registrarse sin mezclar secretos con el repo (`docs/adr/ADR-003-cliente-shopify-unico.md:10`; `.env.example:8-11`).
- **Decision:** `shopify_client.py` normaliza el dominio, intercambia credenciales por `access_token`, lo cachea, usa GraphQL para datos y REST para assets, aplica backoff ante 429/`THROTTLED` y escribe errores en `logs/shopify_errores.log` (`docs/adr/ADR-003-cliente-shopify-unico.md:14-21`; `shopify_client.py:45-52,81-103,131-165,168-208`).
- **Justificación Técnica:** `validar_configuracion()` falla tempranamente si falta alguna credencial (`shopify_client.py:66-78`); el token se solicita por `client_credentials` (`shopify_client.py:138-148`) y se reutiliza en memoria (`shopify_client.py:133-135`).
- **Trade-offs**
  - **Ventajas:** (1) modelo de credenciales real de la tienda (`ADR-003:31`); (2) diagnósticable vía log fuera del repo (`ADR-003:32`; `.gitignore:5`); (3) reintentos ante limitación (`shopify_client.py:94-102`).
  - **Desventajas:** (1) un único punto de integración (`ADR-003:14`); (2) la versión de API quedó fija en código (`ADR-003:33`); (3) el token en memoria se pierde al reiniciar (`shopify_client.py:133-135`).
  - **Riesgos:** (1) divergencia de versión de API (`ADR-007:9`); (2) logs con mensajes de error pueden contener fragmentos de respuesta (`shopify_client.py:122-127`); (3) scopes insuficientes bloquean operaciones (`README.md:30`).
- **Alternativas descartadas:** `ShopifyAPI` con token `shpat_` estático, token fijo versionado y ausencia de reintentos/log (`docs/adr/ADR-003-cliente-shopify-unico.md:25-27`).
- **Referencias:** `docs/adr/ADR-003-cliente-shopify-unico.md`; `shopify_client.py`; `.env.example:8-11`; `.gitignore:5`.

## 1.5 ADR-004 — Catálogos JSON como fuente de verdad local e importación idempotente

- **Status:** Supersedido por ADR-015 (`docs/adr/ADR-004-catalogos-json-fuente-verdad.md:3,6`)
- **Fecha:** 2026-11-27 (`docs/adr/ADR-004-catalogos-json-fuente-verdad.md:4`)
- **Context:** El motor necesita etiquetas funcionales deterministas que no dependan de la red; Shopify gestiona precios y stock publicados (`docs/adr/ADR-004-catalogos-json-fuente-verdad.md:13`).
- **Decision:** Dos catálogos con responsabilidades distintas: el general de 34 SKU (hoy archivado) y el activo de 14 SKU (`docs/adr/ADR-004-catalogos-json-fuente-verdad.md:17-22`; `README.md:5`). `scripts/poblar_catalogo.py` consulta SKUs existentes y solo crea los que faltan (`scripts/poblar_catalogo.py:168-176,354-357`).
- **Justificación Técnica:** Idempotencia por SKU y sin dependencia de red para el motor (`docs/adr/ADR-004-catalogos-json-fuente-verdad.md:22,32`).
- **Trade-offs**
  - **Ventajas:** (1) reproducibilidad alta (`ADR-004:32`); (2) importación idempotente (`scripts/poblar_catalogo.py:354-357`); (3) separación de datos funcionales y de tienda (`ADR-004:13`).
  - **Desventajas:** (1) riesgo de doble fuente de verdad (`ADR-004:33`); (2) gobernanza manual (`ADR-004:34`); (3) documentación histórica quedó desactualizada (`ADR-004:33`).
  - **Riesgos:** (1) recrear productos eliminados (`ADR-015:14`); (2) confundir al desarrollador nuevo (`ADR-015:15`); (3) ejecutar el script sin revisión (`ADR-015:14`).
- **Alternativas descartadas:** leer Shopify en cada ejecución, introducir base de datos relacional y mezclar ambos catálogos (`docs/adr/ADR-004-catalogos-json-fuente-verdad.md:26-28`).
- **Referencias:** `docs/adr/ADR-004-catalogos-json-fuente-verdad.md`; `docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:5`; `carrito_evento_especial/catalogo_shopify.json`; `scripts/poblar_catalogo.py:24-33`.

## 1.6 ADR-005 — API HTTP mínima con la librería estándar

- **Status:** Supersedido por ADR-015 (`docs/adr/ADR-005-api-http-minima-desarrollo.md:3,6`)
- **Fecha:** 2026-11-27 (`docs/adr/ADR-005-api-http-minima-desarrollo.md:4`)
- **Context:** Se necesitaba exponer el motor para demostración sin añadir frameworks (`docs/adr/ADR-005-api-http-minima-desarrollo.md:13`).
- **Decision:** `scripts/api_carrito.py` usaba `HTTPServer` en `127.0.0.1` con `/health`, `/eventos`, `/segmentos` y `POST /carrito` (`docs/adr/ADR-005-api-http-minima-desarrollo.md:17`). El archivo fue archivado y ya no está en el repo activo (`docs/adr/ADR-005-api-http-minima-desarrollo.md:9`; `git status --short` muestra `D scripts/api_carrito.py`).
- **Justificación Técnica:** Cero dependencias nuevas y demostración local sencilla (`docs/adr/ADR-005-api-http-minima-desarrollo.md:27`).
- **Trade-offs**
  - **Ventajas:** (1) cero dependencias (`ADR-005:27`); (2) enlace local `127.0.0.1` (`ADR-005:17`); (3) respuestas JSON con errores 400/404/500 (`ADR-005:17`).
  - **Desventajas:** (1) sin autenticación (`ADR-005:28`); (2) sin TLS (`ADR-005:28`); (3) sin despliegue (`ADR-005:28`).
  - **Riesgos:** (1) exposición a Internet insegura (`ADR-005:28`); (2) sin control CORS (`ADR-005:28`); (3) sin rate limiting (`ADR-005:28`).
- **Alternativas descartadas:** FastAPI/Flask, Shopify Function y ejecución solo por CLI (`docs/adr/ADR-005-api-http-minima-desarrollo.md:21-23`).
- **Referencias:** `docs/adr/ADR-005-api-http-minima-desarrollo.md`; `docs/adr/ADR-014-gobierno-documental-y-estado-git.md:9-11`.

## 1.7 ADR-006 — Mantener tres paradigmas con un contrato de salida común

- **Status:** Aceptado (`docs/adr/ADR-006-tres-paradigmas-contrato-comun.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-006-tres-paradigmas-contrato-comun.md:4`)
- **Context:** El proyecto es una demostración académica de tres paradigmas, pero los tres deben producir el mismo JSON canónico (`docs/adr/ADR-006-tres-paradigmas-contrato-comun.md:9`).
- **Decision:** Conservar `imperativo.py` (sin `def`/`class`, mutación in-place), `poo.py` (clases, ABC, repositorio) y `funcional.py` (`@dataclass(frozen=True)`, `reduce`, E/S en el borde) con un único esquema de salida (`docs/adr/ADR-006-tres-paradigmas-contrato-comun.md:13-19`; `carrito_evento_especial/funcional.py:5-11`; `carrito_evento_especial/poo.py:51-70`).
- **Justificación Técnica:** Cada estilo ejerce una restricción deliberada y la paridad se comprueba con `comparar_resultados.py` (`docs/adr/ADR-006-tres-paradigmas-contrato-comun.md:30`; `carrito_evento_especial/comparar_resultados.py:8`).
- **Trade-offs**
  - **Ventajas:** (1) demostración paradigmática (`ADR-006:9`); (2) contrato común verificable (`ADR-006:19`); (3) control por hash (`ADR-006:30`).
  - **Desventajas:** (1) código repetido (`ADR-006:29`); (2) réplica manual por cambio (`ADR-006:29`); (3) refactor sensible (`ADR-006:31`).
  - **Riesgos:** (1) perder la distinción de estilos (`ADR-006:31`); (2) romper la huella canónica (`ADR-002:26`); (3) divergencia silenciosa de esquema (`ADR-002:10`).
- **Alternativas descartadas:** biblioteca común, conservar solo la versión funcional y permitir esquemas distintos (`docs/adr/ADR-006-tres-paradigmas-contrato-comun.md:23-25`).
- **Referencias:** `docs/adr/ADR-006-tres-paradigmas-contrato-comun.md`; los tres motores en `carrito_evento_especial/`; `comparar_resultados.py:1-9`.

## 1.8 ADR-007 — Unificar y hacer configurable la versión de Admin API

- **Status:** Propuesto — **no implementado** (`docs/adr/ADR-007-version-api-unica-configurable.md:3,31`; `docs/adr/README.md:11`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-007-version-api-unica-configurable.md:4`)
- **Context:** `shopify_client.py` usa `API_VERSION = "2026-01"` (`shopify_client.py:39`) mientras `.env.example` y el `meta` del catálogo declaran `2026-10` (`.env.example:17`; `docs/adr/ADR-007-version-api-unica-configurable.md:9`).
- **Decision (propuesta):** una sola variable de entorno `SHOPIFY_API_VERSION`, validación `YYYY-MM`, fallo temprano y actualización simultánea de código, documentos y runbook (`docs/adr/ADR-007-version-api-unica-configurable.md:15-19`).
- **Justificación Técnica:** Evitar que documentación, respaldo y peticiones reales apunten a superficies distintas (`docs/adr/ADR-007-version-api-unica-configurable.md:11`).
- **Trade-offs**
  - **Ventajas:** (1) única fuente de verdad (`ADR-007:29`); (2) fallos tempranos (`ADR-007:30`); (3) runbook alineado (`ADR-007:19`).
  - **Desventajas:** (1) requiere tocar varios archivos (`ADR-007:18`); (2) cambio no aplicado (`ADR-007:31`); (3) valor por defecto provisional (`ADR-007:17`).
  - **Riesgos:** (1) configuración silenciosamente distinta (`ADR-007:23`); (2) ocultar la divergencia actual (`ADR-007:24`); (3) detección automática no determinista (`ADR-007:25`).
- **Alternativas descartadas:** confiar en `.env` sin validar, cambiar solo la documentación y detectar la versión en cada petición (`docs/adr/ADR-007-version-api-unica-configurable.md:23-25`).
- **Referencias:** `docs/adr/ADR-007-version-api-unica-configurable.md`; `shopify_client.py:39`; `.env.example:17`; `copia_seguridad_securehome_20261127_232405/README.txt`.

## 1.9 ADR-008 — Prohibir SKU o variante artificial con descuento embebido

- **Status:** Aceptado (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:4`)
- **Context:** La versión v30 usó `CAM-EZVIZH6C-COMBO`, variante `68338640290156`, producto `gid://shopify/Product/15527008829804` y precio `$18.891`; no reaccionaba a cambios del carrito (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:10`; `carrito_evento_especial/ARQUITECTURA_SESION.md:25`).
- **Decision:** Prohibir SKU/variante artificiales; combo con cuatro variantes reales (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:14-19`; `combo_oferta.liquid:8-11,34-41`). El producto artificial fue eliminado y verificado (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:21`; `ARQUITECTURA_SESION.md:75`).
- **Justificación Técnica:** Trazabilidad, reversibilidad y validación por patrones prohibidos en cada respaldo (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:33`; `VERIFICACION.txt:16`; `tests/test_carrito_kit.py:19,68-72`).
- **Trade-offs**
  - **Ventajas:** (1) catálogo real como única fuente (`ADR-008:31`); (2) descuento auditable en `KIT10` (`ADR-008:32`); (3) verificación activa de patrones (`VERIFICACION.txt:16`).
  - **Desventajas:** (1) dependencia de una promoción real (`ADR-009:29`); (2) validación en tema y checkout (`ARQUITECTURA_SESION.md:60`); (3) exige revisión de cada backup (`ADR-008:33`).
  - **Riesgos:** (1) reintroducir el SKU falso (`tests/test_carrito_kit.py:68-72`); (2) publicar asset con patrones prohibidos (`VERIFICACION.txt:16`); (3) perder trazabilidad (`ADR-008:25`).
- **Alternativas descartadas:** producto con precio descontado, variante oculta por cliente y metafields por cliente (`docs/adr/ADR-008-prohibicion-producto-combo-falso.md:25-27`).
- **Referencias:** `docs/adr/ADR-008-prohibicion-producto-combo-falso.md`; `carrito_evento_especial/ARQUITECTURA_SESION.md:22-28,75`; `combo_oferta.liquid:8-11`; `VERIFICACION.txt:16`.

## 1.10 ADR-009 — Usar `KIT10` como descuento real y aceptar la divergencia de totales

- **Status:** Aceptado (`docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md:4`)
- **Context:** El motor canónico calcula 10 % solo sobre cámaras y produce `$216.593`; el flujo en vivo aplica 10 % al combo completo y muestra `$200.601` sobre `$222.890` (`docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md:9`; `ARQUITECTURA_SESION.md:62`).
- **Decision:** `KIT10` es un descuento real (`gid://shopify/DiscountCodeNode/1785216172396`, `ACTIVE`, 0.1, mínimo 11 unidades); el tema valida la composición exacta; fallback `/discount/KIT10?redirect=/cart`; se conservan los motores y el JSON canónico (`docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md:13-17`; `ARQUITECTURA_SESION.md:60`; `combo_oferta.liquid:59,106`).
- **Justificación Técnica:** `routes.discount_path` no existe en Liquid y quedó descartado (`docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md:15`; `tests/test_carrito_kit.py:19`).
- **Trade-offs**
  - **Ventajas:** (1) descuento real en checkout (`ADR-009:29`); (2) evidencia académica intacta (`ADR-009:17`); (3) fallback sin JavaScript (`combo_oferta.liquid:56-61`).
  - **Desventajas:** (1) dos totales vigentes (`ADR-009:28`); (2) explicación necesaria a soporte (`ADR-009:28`); (3) cambio sensible (`ADR-009:30`).
  - **Riesgos:** (1) confusión del comprador (`ADR-009:28`); (2) cambiar motores destruye la huella (`ADR-009:22`); (3) aplicar `KIT10` sin validar composición (`ADR-009:24`).
- **Alternativas descartadas:** precio artificial, cambiar motores a `$200.601`, ruta Liquid inexistente y aplicación sin validación (`docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md:21-24`).
- **Referencias:** `docs/adr/ADR-009-kit10-descuento-real-y-divergencia-totales.md`; `carrito_evento_especial/ARQUITECTURA_SESION.md:49-62`; `combo-carrito.js:8,167-208`; `combo_oferta.liquid:56-61,106`.

## 1.11 ADR-010 — Sincronizar el carrito en vivo por AJAX, sin recarga `F5`

- **Status:** Aceptado (`docs/adr/ADR-010-sincronizacion-ajax-carrito.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-010-sincronizacion-ajax-carrito.md:4`)
- **Context:** El descuento debe aplicarse y retirarse en la sesión activa sin recarga visible y con el drawer consistente (`docs/adr/ADR-010-sincronizacion-ajax-carrito.md:9`).
- **Decision:** Ciclo AJAX en `combo-carrito.js`: `POST /cart/add.js`, `GET /cart.js`, validación estricta, `POST /cart/update.js` con `discount` y `sections`, conservación de otros códigos, evento `shopify:cart:discount-update`, interceptación de `fetch` y escucha de eventos del tema (`docs/adr/ADR-010-sincronizacion-ajax-carrito.md:13-25`; `combo-carrito.js:40-48,167-208,236-265,277-300`; `combo_oferta.liquid:73-106`).
- **Justificación Técnica:** `sessionStorage` es solo respaldo de detección, no fuente de verdad (`docs/adr/ADR-010-sincronizacion-ajax-carrito.md:23`; `combo-carrito.js:70-79,215`).
- **Trade-offs**
  - **Ventajas:** (1) sin `F5` (`ADR-010:1`); (2) sincronización servidor/UI (`ADR-010:36`); (3) conserva otros códigos (`combo-carrito.js:179-181`).
  - **Desventajas:** (1) depende de IDs de sección (`ADR-010:37`); (2) lógica en JavaScript de tema (`ADR-010:13`); (3) interceptación global de `fetch` (`combo-carrito.js:248-265`).
  - **Riesgos:** (1) cambio de rutas `/cart/*.js` (`ADR-010:38`); (2) cambio del modelo de eventos (`ADR-010:38`); (3) reemplazo de DOM por el tema (`combo-carrito.js:290-300`).
- **Alternativas descartadas:** recarga `F5`, aplicación sin revalidar, borrar todos los descuentos y usar `localStorage` como verdad (`docs/adr/ADR-010-sincronizacion-ajax-carrito.md:29-32`).
- **Referencias:** `docs/adr/ADR-010-sincronizacion-ajax-carrito.md`; `carrito_evento_especial/ARQUITECTURA_SESION.md:30-45,64-71`; `combo-carrito.js`; `combo_oferta.liquid:73-106`.

## 1.12 ADR-011 — Publicar en el tema Horizon y respaldar fuera de Git

- **Status:** Aceptado (`docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md:4`)
- **Context:** Tienda `games4you-k5xbi4h0.myshopify.com`, tema activo `Horizon` ID `195083731308`, `role=main`; documentos históricos mencionaban Dawn y `test-data` (`docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md:9`; `scripts/estilizar_tema.py:3`).
- **Decision:** Publicar solo en `195083731308`; assets finales; respaldo completo fuera de Git con `MANIFEST.json`, `VERIFICACION.txt` y 631 archivos byte a byte; restauración por REST Admin API (`docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md:15-20`; `.gitignore:7-8`; `VERIFICACION.txt:4-6`).
- **Justificación Técnica:** Alineación por hash entre tienda y respaldo (`docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md:31`; `VERIFICACION.txt:9-15`).
- **Trade-offs**
  - **Ventajas:** (1) tienda y respaldo alineados (`ADR-011:31`); (2) binarios y locales fuera de Git (`ADR-011:25`); (3) runbook explícito (`README.txt` de la copia).
  - **Desventajas:** (1) Git no puede restaurar el tema (`ADR-011:32`); (2) dependencia de copia externa (`ADR-011:32`); (3) requiere actualizar scripts si cambia el tema (`ADR-011:33`).
  - **Riesgos:** (1) publicar en tema equivocado (`ADR-011:9`); (2) mezclar backups de otra tienda (`ADR-011:27`); (3) perder el respaldo ignorado (`ADR-014:18`).
- **Alternativas descartadas:** tema de prueba, versionar tema completo en Git, restaurar desde historial Git y mezclar copias de TechStore (`docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md:24-27`).
- **Referencias:** `docs/adr/ADR-011-tema-horizon-y-respaldo-fuera-git.md`; `.gitignore:7-8`; `copia_seguridad_securehome_20261127_232405/VERIFICACION.txt:1-18`; `layout/theme.liquid:162`.

## 1.13 ADR-012 — Calcular en CLP entero; migrar textos del kit a `locales`

- **Status:** Aceptado para montos; migración de textos propuesta (`docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md:4`)
- **Context:** Precios como texto y aritmética en enteros con `// 100`; textos del banner y panel embebidos en Liquid/JS pese a existir `locales/` (`docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md:9-11`; `tema/locales/`).
- **Decision:** Aritmética en CLP entero, visualización con `toLocaleString('es-CL')` y propuesta de migración a `locales/es.json` y `en.default.schema.json` (`docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md:15-18`; `combo-carrito.js:24-25`; `imperativo.py:440-445`).
- **Justificación Técnica:** Evita coma flotante y preserva paridad byte-exacta (`docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md:9,22`; `poo.py:757-760`).
- **Trade-offs**
  - **Ventajas:** (1) montos deterministas (`ADR-012:28`); (2) formato local consistente (`combo-carrito.js:25`); (3) i18n factible sin cambiar reglas (`ADR-012:29`).
  - **Desventajas:** (1) textos aún embebidos (`ADR-012:11`); (2) migración no aplicada (`ADR-012:30`); (3) precios como texto (`ADR-012:9`).
  - **Riesgos:** (1) usar coma flotante rompe paridad (`ADR-012:22`); (2) alterar hashes al migrar (`ADR-012:29`); (3) no se puede ajustar mediante el editor de idiomas del tema (`ADR-012:11`).
- **Alternativas descartadas:** `round()` con float, precios decimales y textos embebidos permanentes (`docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md:22-24`).
- **Referencias:** `docs/adr/ADR-012-moneda-clp-y-alcance-i18n.md`; `carrito_evento_especial/imperativo.py:440-445`; `carrito_evento_especial/poo.py:757-760`; `combo-carrito.js:24-25`; `tema/locales/`.

## 1.14 ADR-013 — Verificar por pruebas, demo, hash y simulación; declarar límites

- **Status:** Aceptado (`docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md:4`)
- **Context:** No hay CI/CD ni acceso visual a la tienda por contraseña (`docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md:9`).
- **Decision:** Cadena de evidencia: 4 pruebas unitarias, ejecución de tres motores, hash canónico, hash del catálogo, hashes de assets, simulación con `fetch` interceptado y comparación byte a byte de 631 assets (`docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md:13-23`; `tests/test_carrito_kit.py:44-72`; `VERIFICACION.txt:6-17`). Se declara **no verificado** el E2E visual real (`ADR-013:24`).
- **Justificación Técnica:** No sobreestimar la evidencia disponible (`docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md:9,24`).
- **Trade-offs**
  - **Ventajas:** (1) evidencia lógica fuerte (`ADR-013:34`); (2) integración API verificada (`ADR-013:22`); (3) límites explícitos (`ADR-013:24`).
  - **Desventajas:** (1) UX real sin validar (`ADR-013:35`); (2) sin CI/CD (`ADR-013:9`); (3) dependencia de simulación (`ADR-013:21`).
  - **Riesgos:** (1) afirmar “probado en producción” sin evidencia (`ADR-013:35`); (2) regresiones visuales (`ADR-013:35`); (3) cambios de tema no detectados (`ADR-010:38`).
- **Alternativas descartadas:** afirmar validación visual sin evidencia, usar solo totales y depender solo de pruebas manuales (`docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md:28-30`).
- **Referencias:** `docs/adr/ADR-013-estrategia-verificacion-y-limites-evidencia.md`; `tests/test_carrito_kit.py`; `comparar_resultados.py:8`; `VERIFICACION.txt`.

## 1.15 ADR-014 — Gobernar documentación histórica y estado Git sin commit implícito

- **Status:** Propuesto — **no implementado** (`docs/adr/ADR-014-gobierno-documental-y-estado-git.md:3,32`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-014-gobierno-documental-y-estado-git.md:4`)
- **Context:** Documentación vigente e histórica conviven; `.gitignore` excluye secretos, logs y respaldos; parte del informe y la arquitectura aparecían como cambios sin confirmar (`docs/adr/ADR-014-gobierno-documental-y-estado-git.md:9-11`).
- **Decision (propuesta):** `docs/adr/` como fuente canónica; informe técnico como inventario/historia; `git status --short` explícito en cada entrega; sin commit salvo petición; artefactos ignorados gobernados por su manifiesto; ADR `Propuesto` no se presenta como implementado (`docs/adr/ADR-014-gobierno-documental-y-estado-git.md:15-19`).
- **Justificación Técnica:** Separar estado funcional de estado Git y conservar trazabilidad (`docs/adr/ADR-014-gobierno-documental-y-estado-git.md:30-31`).
- **Trade-offs**
  - **Ventajas:** (1) desarrollador nuevo sabe qué rige (`ADR-014:30`); (2) estado Git separable (`ADR-014:31`); (3) respaldos fuera del repo (`ADR-014:18`).
  - **Desventajas:** (1) decisión aún propuesta (`ADR-014:32`); (2) dependencia de disciplina manual (`ADR-014:17`); (3) informe de 1,4 MB sigue en raíz (`git status --short`).
  - **Riesgos:** (1) commit implícito viola el flujo (`ADR-014:24`); (2) versionar respaldo contradice ADR-011 (`ADR-014:25`); (3) perder trazabilidad histórica (`ADR-014:23`).
- **Alternativas descartadas:** borrar documentos históricos, commitear automáticamente, versionar el respaldo y mezclar decisiones en el informe (`docs/adr/ADR-014-gobierno-documental-y-estado-git.md:23-26`).
- **Referencias:** `docs/adr/ADR-014-gobierno-documental-y-estado-git.md`; `docs/adr/README.md:7-13,41-43`; `.gitignore:1-8`; `git status --short`.

## 1.16 ADR-015 — Eliminar el catálogo general obsoleto del repositorio activo

- **Status:** Aceptado (`docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:3`)
- **Fecha:** 2026-11-28 (`docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:4`)
- **Context:** El repo conservaba 34 SKU tecnológicos y el paquete `carrito/`, ajenos a SecureHome cuyo catálogo activo tiene 14 SKU (`docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:10`; `README.md:5`).
- **Decision:** El catálogo de 14 SKU es la única fuente activa; el general se archivó fuera de Git; se reescribieron `poblar_catalogo.py`, `tests/test_carrito_kit.py` y `README.md` (`docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:20-25`; `scripts/poblar_catalogo.py:24,27-33`; `tests/test_carrito_kit.py:44-50`).
- **Justificación Técnica:** Evitar recrear productos eliminados, confusión del desarrollador y pruebas de un dominio ajeno (`docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:12-17`).
- **Trade-offs**
  - **Ventajas:** (1) fuente única activa (`ADR-015:20`); (2) suite reducida y enfocada (`ADR-015:37`; `tests/test_carrito_kit.py`); (3) huella canónica intacta (`ADR-015:38`).
  - **Desventajas:** (1) evidencia histórica fuera de Git (`ADR-015:21`); (2) desaparición de `carrito/`, `datos/` y scripts auxiliares (`git status --short`); (3) informe histórico conservado sin alterar (`ADR-015:39`).
  - **Riesgos:** (1) restaurar desde fuente activa equivocada (`ADR-015:40`); (2) ejecutar scripts antiguos archivados (`ADR-015:14`); (3) perder irreversibilidad (`ADR-015:29`).
- **Alternativas descartadas:** borrado permanente, dejar ambos catálogos, adaptar el motor general y seguir poblando desde él (`docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md:29-32`).
- **Referencias:** `docs/adr/ADR-015-eliminar-catalogo-general-obsoleto.md`; `README.md:5,113-142`; `tests/test_carrito_kit.py:1-5,44-72`; `scripts/poblar_catalogo.py:24-33`.

## 1.17 ADR-016 a ADR-021 — Sin evidencia

Para cada uno de los números **016, 017, 018, 019, 020 y 021**:

- **Status:** Sin evidencia en el repo — a confirmar
- **Fecha:** Sin evidencia en el repo — a confirmar
- **Context:** Sin evidencia en el repo — a confirmar
- **Decision:** Sin evidencia en el repo — a confirmar
- **Justificación Técnica:** Sin evidencia en el repo — a confirmar
- **Trade-offs**
  - **Ventajas:** Sin evidencia en el repo — a confirmar
  - **Desventajas:** Sin evidencia en el repo — a confirmar
  - **Riesgos:** Sin evidencia en el repo — a confirmar
- **Alternativas descartadas:** Sin evidencia en el repo — a confirmar
- **Referencias:** Sin evidencia en el repo — a confirmar

> El índice canónico (`docs/adr/README.md:17-33`) termina en ADR-015. No hay archivos `ADR-016*` a `ADR-021*`, ni menciones verificables en el código o en los commits que permitan reconstruirlos sin inventar.

---

# PARTE 2 — EXPLICACIÓN DEL CÓDIGO

## 2.1 Advertencia sobre la arquitectura solicitada

La solicitud original pedía siete servicios (`catalog`, `identity`, `cart`, `inventory`, `order`, `notification`, `analytics`), un `storefront`, `packages/shared`, `packages/contracts`, Terraform, Docker y workflows de GitHub. **Nada de eso existe en este repositorio** (ver §0). La arquitectura real es:

- un **motor determinista** con tres implementaciones del mismo contrato;
- un **cliente único** de la Admin API de Shopify;
- **scripts** de población y publicación del tema;
- un **tema de Shopify** con JavaScript de carrito;
- **pruebas unitarias** y una **copia de seguridad externa** del tema.

No hay base de datos propia, cola de mensajes, servicio de identidad, pasarela KLAP, webhooks propios ni correo propio (`docs/adr/README.md:41-43`; `docs/adr/ADR-013:9`).

## 2.2 Los “servicios” solicitados y su equivalente real

| Servicio solicitado | Estado real | Responsabilidad que sí existe |
|---|---|---|
| `catalog` | Sin evidencia en el repo — a confirmar | `carrito_evento_especial/catalogo_shopify.json` (14 SKU) y `scripts/poblar_catalogo.py:27-33,168-176,337-391` |
| `identity` | Sin evidencia en el repo — a confirmar | Solo credenciales de app Shopify en `.env` (`.env.example:8-11`; `shopify_client.py:36-38`); no hay login propio |
| `cart` | No es un servicio; es el tema de Shopify | `combo-carrito.js:8-48,167-300` y `combo_oferta.liquid:8-106` |
| `inventory` | No es un servicio; es Shopify + motor | Stock en memoria del motor (`poo.py:230-255`) y GraphQL en `poblar_catalogo.py:188-224` |
| `order` | Sin evidencia en el repo — a confirmar | Checkout lo gestiona Shopify; `KIT10` es promoción real (`ARQUITECTURA_SESION.md:60`) |
| `notification` | Sin evidencia en el repo — a confirmar | No hay código de correo propio; Shopify gestiona la confirmación nativa |
| `analytics` | Sin evidencia en el repo — a confirmar | No hay telemetría propia (`docs/adr/README.md:41-43`) |

## 2.3 Estructura por capas (mapeo conceptual, no hexagonal declarado)

El repositorio **no declara** paquetes `domain/application/infrastructure/interface`. El mapeo siguiente es descriptivo y está basado en archivos reales:

| Capa conceptual | Archivos clave | Qué hace |
|---|---|---|
| Dominio (reglas puras) | `carrito_evento_especial/imperativo.py:102-132,437-466`; `poo.py:51-70,240-255,714-768`; `funcional.py:95-178,236-259,349-373` | Selección por etiquetas, reserva de stock, escala de descuento, regalo y totales |
| Aplicación (orquestación) | `scripts/poblar_catalogo.py:337-391`; `carrito_evento_especial/comparar_resultados.py:1-9`; `carrito_evento_especial/ARQUITECTURA_SESION.md:30-45` | Población idempotente, comparación de motores y flujo del carrito |
| Infraestructura | `shopify_client.py:106-208`; `scripts/actualizar_tema.py:36-67`; `scripts/estilizar_tema.py:120-142` | GraphQL/REST, token, backoff, assets del tema |
| Interfaz | `main.py:16-48`; `copia_seguridad_securehome_20261127_232405/tema/sections/combo_oferta.liquid`; `combo-carrito.js`; `tests/test_carrito_kit.py` | CLI de verificación, banner, drawer y pruebas |

## 2.4 Componentes reales: propósito y contexto delimitado

### 2.4.1 Motor determinista del kit
- **Propósito:** calcular el contenido del combo sin sesión ni red (`docs/adr/ADR-001:14`; `ARQUITECTURA_SESION.md:17`).
- **Bounded context:** reglas de negocio del “carrito evento especial” (`carrito_evento_especial/catalogo_shopify.json`).
- **Tres implementaciones:** imperativa (`imperativo.py:8`), orientada a objetos (`poo.py:44-70`) y funcional (`funcional.py:5-11`).
- **Contrato de salida:** tres JSON de 2.472 bytes con SHA-256 `0B99768E…DED26093` (`tests/test_carrito_kit.py:16,61-66`).
- **Eventos:** no emite ni consume eventos de dominio; la sincronización con la UI ocurre en el tema (`combo-carrito.js:186-197`).

### 2.4.2 Cliente Shopify
- **Propósito:** único punto de integración con GraphQL y REST (`docs/adr/ADR-003:14`; `shopify_client.py:106,168`).
- **Contexto delimitado:** Admin API de la tienda SecureHome.
- **Token:** `client_credentials` con `shpss_...`, cacheado (`shopify_client.py:131-165`); validación fail-closed (`shopify_client.py:66-78`).
- **Endpoints:** ver §2.5.

### 2.4.3 Scripts de operación
- `poblar_catalogo.py`: lee el catálogo activo (`scripts/poblar_catalogo.py:24,27-33`), consulta SKUs existentes (`:168-176`), crea producto/variante/imagen (`:188-247`), sincroniza precio, imagen y publicación (`:250-284`) y soporta `--dry-run` (`:337-383`).
- `actualizar_tema.py`: detecta el tema activo (`:36-43`), lee/escribe assets por REST (`:45-67`), aplica paginación (`:71`) y guarda respaldos en `backups/` (`:142-144`).
- `estilizar_tema.py`: inyecta CSS del tema (`:18-118`) y respalda `layout/theme.liquid` (`:156-171`). **Obsolescencia:** su cabecera dice que el tema es Dawn (`scripts/estilizar_tema.py:3`), pero el activo es Horizon (`docs/adr/ADR-011:9`).

### 2.4.4 Storefront (tema Horizon)
- **Propósito:** mostrar el banner, agregar las cuatro variantes reales al carrito de la sesión y aplicar/retirar `KIT10` sin recarga (`combo_oferta.liquid:4-11`; `combo-carrito.js:1-3`).
- **Propiedad del contexto:** `layout/theme.liquid:162` carga el motor con `defer`; `combo_oferta.liquid:34-41` declara las cantidades; `cart-drawer.liquid:14,53` provee el contenedor del drawer; `templates/index.json` renderiza la portada (`docs/adr/ADR-011:17`).
- **No hay `apps/storefront` ni build frontend** (`§0`).

### 2.4.5 Packages compartidos
- `packages/shared` y `packages/contracts`: **Sin evidencia en el repo — a confirmar**.
- El equivalente más cercano es el contrato de salida repetido en los tres motores y verificado en `carrito_evento_especial/comparar_resultados.py:8` y `tests/test_carrito_kit.py:52-66`.

## 2.5 Endpoints HTTP y eventos

### 2.5.1 Admin API (servidor → Shopify)

| Método | Ruta | Autenticación | Evidencia |
|---|---|---|---|
| POST | `/admin/oauth/access_token` | `client_id` + `client_secret` en el cuerpo | `shopify_client.py:138-148` |
| POST | `/admin/api/2026-01/graphql.json` | Header `X-Shopify-Access-Token` | `shopify_client.py:168-184` |
| GET / PUT | `/admin/api/2026-01/themes/<id>/assets.json` | Header `X-Shopify-Access-Token` | `shopify_client.py:106-128`; `scripts/actualizar_tema.py:45-67` |
| GET | `/admin/api/2026-01/themes.json` | Header `X-Shopify-Access-Token` | `scripts/actualizar_tema.py:36-43` |

### 2.5.2 Storefront (navegador → Shopify)

| Método | Ruta | Autenticación | Evidencia |
|---|---|---|---|
| POST | `/cart/add.js` | Cookie de sesión `cart`; `credentials: 'same-origin'` en el JS | `combo_oferta.liquid:73-84`; `ARQUITECTURA_SESION.md:7`; `combo-carrito.js:202` |
| GET | `/cart.js` | Cookie de sesión | `combo-carrito.js:237` |
| POST | `/cart/update.js` | Cookie de sesión; cuerpo `{discount, sections}` | `combo-carrito.js:200-208` |
| GET | `/discount/KIT10?redirect=/cart` | Pública (fallback sin JS) | `combo_oferta.liquid:59,106` |

Históricamente existió una API HTTP propia con `/health`, `/eventos`, `/segmentos` y `POST /carrito` (`docs/adr/ADR-005:17`), pero el archivo fue archivado (`docs/adr/ADR-005:9`) y **no está activo**. Autenticación de esa API: **Sin evidencia en el repo — a confirmar**; el ADR declara explícitamente que no tenía autenticación (`docs/adr/ADR-005:28`).

### 2.5.3 Eventos

| Dirección | Evento | Evidencia |
|---|---|---|
| Emitido | `shopify:cart:discount-update` con promesa resuelta por `/cart/update.js` | `combo-carrito.js:186-197` |
| Consumido | `shopify:section:load`, `shopify:section:reload`, `cart:update`, `theme:cart-updated`, `cart-section:restored`, `shopify:cart:lines-update`, `theme-drawer:open` | `combo-carrito.js:277-288` |
| Consumido | `MutationObserver` sobre `document.documentElement` | `combo-carrito.js:290-300` |
| No existe | Cola Kafka/RabbitMQ, webhooks propios, eventos de dominio | `docs/adr/README.md:41-43`; `docs/adr/ADR-013:9` |

## 2.6 Reglas de negocio importantes

1. **Composición exacta del combo:** 6 sensores (`68330993090924`), 2 alarmas (`68329720250732`), 3 cámaras (`68329691709804`) y 1 regalo (`68330868113772`); total 12 unidades y cuatro líneas sin ítems extra (`combo-carrito.js:10-16,40-48`; `combo_oferta.liquid:8-11,34-41`; `ARQUITECTURA_SESION.md:47`).
2. **Aplicación/retiro de `KIT10`:** solo si `esComboExacto(cart) !== codigoAplicado(cart)`; se conservan otros códigos (`combo-carrito.js:167-181`, `combo-carrito.js:50-58`).
3. **Descuento canónico:** escala por cámaras `0.20` si ≥4, `0.10` si ≥2 y `0` en otro caso (`poo.py:721-735`); en el caso de 3 cámaras se aplica 10 % sobre el tramo de cámaras (`imperativo.py:440-450`), dando `$216.593` (`ADR-009:9`).
4. **Descuento en vivo:** 10 % sobre el combo completo por `KIT10`, con `$200.601` sobre `$222.890` y ahorro `$22.289` (`ARQUITECTURA_SESION.md:60-62`; `combo-carrito.js:17`).
5. **Reserva sin sobreventa (memoria):** `Producto.reservar()` lanza `StockInsuficienteError` si la cantidad supera el stock (`poo.py:240-255`); en el motor imperativo las validaciones `raise ValueError` antes de descontar (`imperativo.py:115-132,426-432`).
6. **Publicación real:** `status: ACTIVE` no basta; sin `publishedAt` el producto no aparece en Online Store (`scripts/poblar_catalogo.py:278-282`).
7. **Idempotencia por SKU:** solo se crean los SKU ausentes (`scripts/poblar_catalogo.py:354-357`) y se sincronizan precio, imagen y publicación (`scripts/poblar_catalogo.py:250-284`).
8. **Webhook KLAP con HMAC:** **Sin evidencia en el repo — a confirmar**. No hay integración KLAP ni validación HMAC en código; el flujo de pago lo gestiona Shopify (`docs/adr/README.md:41-43`; `combo_oferta.liquid:56-61`).

## 2.7 Seguridad aplicada

| Control | Estado y evidencia |
|---|---|
| Secretos fail-closed | `validar_configuracion()` lanza `RuntimeError` si faltan `SHOPIFY_SHOP`, `SHOPIFY_CLIENT_ID` o `SHOPIFY_CLIENT_SECRET` (`shopify_client.py:66-78`). No hay token hardcodeado; se solicita por OAuth (`shopify_client.py:138-165`). |
| Exclusión de secretos | `.env` está en `.gitignore:1`; la plantilla advierte nunca subirlo (`.env.example:1-2`). La copia de seguridad declara “No se almaceno ningun token de API” (`VERIFICACION.txt:18`). |
| Logs fuera del repo | `logs/` ignorado (`.gitignore:5`) y configurado en `shopify_client.py:23-31`. |
| Rate limiting / backoff | Reintentos ante HTTP 429 (`shopify_client.py:81-103`) y errores `THROTTLED` de GraphQL (`shopify_client.py:194-202`). |
| Same-origin en carrito | `credentials: 'same-origin'` en `/cart/update.js` y `/cart.js` (`combo-carrito.js:202,237`). |
| CSRF | No hay endpoints propios activos; el tema usa rutas de Shopify con cookie de sesión (`ARQUITECTURA_SESION.md:7`; `combo-carrito.js:202`). **Sin evidencia de control CSRF propio — a confirmar.** |
| IDOR | No hay API propia con identificadores de recurso. **Sin evidencia en el repo — a confirmar** (`docs/adr/ADR-005:9,28`). |
| Cifrado en reposo | **Sin evidencia en el repo — a confirmar.** La copia de seguridad es texto/binario sin cifrar, con hashes de integridad (`VERIFICACION.txt:6,15`). |
| Autenticación en API HTTP | No aplica: la API mínima fue archivada (`docs/adr/ADR-005:9`) y no tenía autenticación (`docs/adr/ADR-005:28`). |

## 2.8 Cómo se prueba

- **Suite activa:** `tests/test_carrito_kit.py` contiene cuatro pruebas: catálogo activo único y hash (`tests/test_carrito_kit.py:44-50`), igualdad semántica de los tres motores (`:52-59`), huella byte-exacta de 2.472 bytes (`:61-66`) y ausencia de identificadores obsoletos (`:68-72`). Los motores se ejecutan en `setUpClass` (`:30-42`).
- **Comparador histórico:** `carrito_evento_especial/comparar_resultados.py:1-9` valida `imp == poo == fun`.
- **Demo y ejecución manual:** `README.md:49-58` describe los tres motores y el comparador; `README.md:70-76` describe la suite.
- **Verificación de integración:** hashes de cinco assets publicados y comparación byte a byte de 631 assets (`VERIFICACION.txt:9-15`; `docs/adr/ADR-013:20-23`).
- **Simulación en navegador:** `fetch` interceptado, combo exacto aplica `KIT10`, cambio de cantidad lo retira, recomposición lo reaplica y otros códigos se conservan (`docs/adr/ADR-013:21`; `ARQUITECTURA_SESION.md:80`).
- **Límite:** no hay validación visual E2E en la tienda real por contraseña (`docs/adr/ADR-013:24`; `ARQUITECTURA_SESION.md:81`).
- **Inconsistencia de conteo:** `ARQUITECTURA_SESION.md:79` menciona “11 OK”, pero la suite activa tiene cuatro pruebas (`tests/test_carrito_kit.py:44,52,61,68`) y ADR-013 también declara cuatro (`docs/adr/ADR-013:15`).

## 2.9 Flujo end-to-end real, paso a paso

La secuencia solicitada incluye pasos que **no existen** en este proyecto. Se explica el flujo real y se marca cada brecha.

1. **Búsqueda.** El tema Horizon incluye componentes `predictive-search-*` en `tema/sections/` y `tema/snippets/`; no hay servicio de búsqueda propio. Sin evidencia de índice propio — a confirmar.
2. **Carrito.** El comprador pulsa el banner (`combo_oferta.liquid:29-41`); el JS construye `items` con cuatro variantes y hace `POST /cart/add.js` (`combo_oferta.liquid:73-84`). Tras cada mutación se llama `GET /cart.js` (`combo-carrito.js:236-245`) y se valida la composición exacta (`combo-carrito.js:40-48`).
3. **Checkout.** Si la composición es exacta, se envía `POST /cart/update.js` con `discount: 'KIT10'` y `sections: ['cart-drawer-section','cart-section']` (`combo-carrito.js:200-208`); el evento `shopify:cart:discount-update` sincroniza la UI del tema (`combo-carrito.js:186-197`). El total en vivo es `$200.601` (`ARQUITECTURA_SESION.md:62`).
4. **Reserva.** Shopify gestiona el stock real; los scripts de población asignan inventario por ubicación (`scripts/poblar_catalogo.py:205-216`). El motor Python simula la reserva en memoria y falla si no hay stock (`poo.py:240-255`; `imperativo.py:426-432`). No hay servicio `inventory` ni reserva en base de datos propia.
5. **Pago KLAP.** **Sin evidencia en el repo — a confirmar.** El pago se realiza en el checkout de Shopify; no hay integración KLAP (`docs/adr/README.md:41-43`).
6. **Webhook.** **Sin evidencia en el repo — a confirmar.** No hay endpoint de webhook ni verificación HMAC.
7. **Confirmación.** La gestiona Shopify de forma nativa; no hay código propio de confirmación de pedido.
8. **Correo.** **Sin evidencia en el repo — a confirmar.** No hay servicio `notification` ni plantillas de correo propias.
9. **Retiro del descuento.** Si el comprador cambia una cantidad, agrega otro producto o elimina una línea, `esComboExacto()` devuelve `false` y se envía `discount` sin `KIT10`, conservando otros códigos (`combo-carrito.js:167-181`); fallback sin JS: `/discount/KIT10?redirect=/cart` (`combo_oferta.liquid:56-61,106`).

## 2.10 Diagramas

### Arquitectura real

```mermaid
flowchart LR
  Dev[Desarrollador / CLI] -->|python -m| Scripts[scripts/poblar_catalogo.py<br/>actualizar_tema.py<br/>estilizar_tema.py]
  Scripts --> Cliente[shopify_client.py<br/>token + backoff + logs]
  Cliente -->|GraphQL / REST| Shopify[(Shopify Admin API<br/>2026-01)]
  Catalogo[(carrito_evento_especial/<br/>catalogo_shopify.json)] --> Scripts
  Catalogo --> Motores[imperativo.py / poo.py / funcional.py]
  Motores --> Json[resultado_*.json<br/>2.472 bytes]
  Json --> Tests[tests/test_carrito_kit.py<br/>comparar_resultados.py]
  Tema[Horizon 195083731308<br/>combo_oferta.liquid + combo-carrito.js] -->|/cart/*.js| Storefront[Carrito de sesión]
  Shopify --> Tema
  Backup[copia_seguridad_securehome_20261127_232405<br/>631 assets + MANIFEST] -. verificación .-> Tema
```

### Flujo de compra

```mermaid
sequenceDiagram
  actor U as Comprador
  participant B as Banner (combo_oferta.liquid)
  participant J as combo-carrito.js
  participant C as Carrito Shopify (/cart/*.js)
  participant K as KIT10 (Shopify)
  U->>B: Clic en oferta
  B->>C: POST /cart/add.js (4 variantes reales)
  C-->>J: Respuesta de mutación
  J->>C: GET /cart.js
  J->>J: esComboExacto() (12 unidades, 4 líneas)
  alt Composición exacta
    J->>C: POST /cart/update.js {discount:'KIT10', sections:[...]}
    J-->>B: shopify:cart:discount-update
    C-->>U: Subtotal $200.601 / ahorro $22.289
  else Composición rota
    J->>C: POST /cart/update.js {discount: otros códigos}
    C-->>U: Sin KIT10
  end
  U->>C: Checkout nativo de Shopify
  Note over C,K: No hay KLAP, webhooks ni correo propios en el repo
```

## 2.11 Cómo correrlo en local

Requiere Python 3.10 o superior (`README.md:11`).

```powershell
py -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
Copy-Item .env.example .env
```

Configurar `SHOPIFY_SHOP`, `SHOPIFY_CLIENT_ID` y `SHOPIFY_CLIENT_SECRET` en `.env` (`README.md:19-28`; `.env.example:6-11`). **No subir `.env`** (`.gitignore:1`; `.env.example:2`).

```powershell
.\.venv\Scripts\python.exe main.py --info
.\.venv\Scripts\python.exe carrito_evento_especial\imperativo.py
.\.venv\Scripts\python.exe carrito_evento_especial\poo.py
.\.venv\Scripts\python.exe carrito_evento_especial\funcional.py
.\.venv\Scripts\python.exe carrito_evento_especial\comparar_resultados.py
.\.venv\Scripts\python.exe -m unittest discover -s tests -v
```

Verificación y publicación (preceder con `--dry-run` para simular):

```powershell
.\.venv\Scripts\python.exe -m scripts.poblar_catalogo --dry-run
.\.venv\Scripts\python.exe -m scripts.poblar_catalogo
.\.venv\Scripts\python.exe -m scripts.actualizar_tema --dry-run
.\.venv\Scripts\python.exe -m scripts.actualizar_tema
```

Salida esperada de conexión: `Conectado exitosamente a: SecureHome Seguridad (games4you-k5xbi4h0.myshopify.com)` y `API version: 2026-01` (`README.md:42-45`; `main.py:18-21,39-40`). Salida esperada del comparador: `OK: Los 3 paradigmas producen exactamente la misma salida.` (`comparar_resultados.py:9`).

**No ejecutar** `scripts/estilizar_tema.py` sin revisión: su cabecera asume tema Dawn (`scripts/estilizar_tema.py:3`) y el tema activo es Horizon (`docs/adr/ADR-011:9`).

---

## 2.12 Inconsistencias encontradas entre documentos y código

1. **ADR solicitados 001–021; solo existen 001–015.** `docs/adr/README.md:17-33` termina en 015; no hay `ADR-016*` a `ADR-021*`. La solicitud mencionaba además que 001–008 estaban en `EAD.md` y que 009/010/011/020/021 tenían archivo propio; **no hay `EAD.md` ni esos archivos para 020/021**.
2. **Fuentes de arquitectura inexistentes.** No hay `CLAUDE.md`, `docs/ROADMAP.md`, `docs/HANDOFF.md`, `ARB-review-fase1.md`, `canal-whatsapp.md` ni `ADR-template.md` (§0).
3. **Servicios, packages e infra inexistentes.** No hay `services/*`, `apps/storefront`, `packages/shared`, `packages/contracts`, `infra/terraform`, `docker-compose.yml`, `Dockerfile` ni `.github/workflows` (§0).
4. **Versión de API divergente.** `shopify_client.py:39` fija `2026-01`; `.env.example:17` y `carrito_evento_especial/catalogo_shopify.json` declaran `2026-10`. ADR-007 está **Propuesto**, no aplicado (`docs/adr/ADR-007:31`).
5. **Conteo de pruebas divergente.** `ARQUITECTURA_SESION.md:79` afirma “11 OK”; la suite activa tiene cuatro pruebas (`tests/test_carrito_kit.py:44,52,61,68`) y ADR-013 También declara cuatro (`docs/adr/ADR-013:15`).
6. **Tema incorrecto en script histórico.** `scripts/estilizar_tema.py:3,40` menciona Dawn; el tema activo es Horizon (`docs/adr/ADR-011:9`). Los CSS `techstore-*` (`scripts/actualizar_tema.py:164`; `scripts/estilizar_tema.py:18`) conservan nomenclatura de la fase anterior.
7. **Scopes documentados y uso real.** `README.md:30` enumera products, inventory, locations, themes y discount codes; `CONTINUAR.md` histórico afirmaba que no había `read_locations`, mientras `scripts/poblar_catalogo.py:179-185` consulta `locations`. La evidencia vigente es el código; el documento histórico está archivado (`docs/adr/ADR-015:22`).
8. **Dos totales vigentes.** `$216.593` canónico (`ADR-009:9`; `tests/test_carrito_kit.py:16`) frente a `$200.601` en vivo (`ARQUITECTURA_SESION.md:62`). Está aceptado por ADR-009, pero debe explicarse al soporte (`ADR-009:28`).
9. **Respaldo fuera de Git.** `.gitignore:7-8` excluye `carrito_evento_especial/versiones/` y `copia_seguridad_securehome_*/`; Git no puede restaurar el tema (`docs/adr/ADR-011:32`).
10. **ADR-014 sigue propuesto.** El propio ADR exige no hacer commit salvo petición explícita (`docs/adr/ADR-014:17`); este documento se commitea porque el usuario lo pidió expresamente.
11. **Estado del árbol de trabajo.** Al escribir este documento, `git status --short` muestra numerosas bajas (catálogo general, paquete `carrito/`, scripts auxiliares) y archivos sin seguimiento (`INFORME_TECNICO_Y_NEGOCIO.md`, `carrito_evento_especial/SOLUCION_CARRITO_Y_PROMOCION_BANNER.md`, `docs/adr/`, `tests/test_carrito_kit.py`). Esos cambios no se incluyeron en este commit salvo el documento y `.gitignore`.

---

**Fin del documento.**
