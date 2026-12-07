# KapTure_Pro

Capturador de pantalla rápido, intuitivo y visual para **Linux** (probado en **Zorin OS** / Ubuntu), desarrollado por **EDUPLAY / Licenciado Carlos A. Bolaños Lapinski**.

Diseñado especialmente para quienes están iniciando en Linux, docentes y creadores de manuales o videotutoriales que necesitan capturas ágiles sin complicaciones de terminal.

## Características principales

* **Toda la Pantalla:** captura el escritorio completo o todos los monitores.
* **Captura la Pantalla Activa:** captura únicamente la ventana enfocada.
* **Seleccionar con el Mouse:** permite arrastrar y recortar cualquier área rectangular.
* **Capturas Circulares:** selecciona un área y la recorta automáticamente en círculo con fondo transparente (`.png`), ideal para avatares, miniaturas y guías visuales.
* **Opciones rápidas:** retraso configurable (0, 2, 3, 5 y 10 segundos) y opción para ocultar la ventana durante la captura.

## Instalación fácil en Zorin OS / Ubuntu (doble clic)

1. Descarga el archivo **`kapture-pro_1.0.0_amd64.deb`** desde la sección **Releases** de este repositorio.
2. Haz **doble clic** sobre el archivo descargado para abrirlo con el instalador gráfico de software.
3. Pulsa **Instalar**, ingresa tu contraseña y listo: encontrarás **KapTure_Pro** en el menú de aplicaciones.

## Carpeta de guardado

Todas las capturas se guardan automáticamente en formato PNG dentro de:
`~/Imágenes/KapTure_Pro` (o `~/Pictures/KapTure_Pro`).

## Licencia y uso

**KapTure_Pro** se distribuye como **software de código abierto y uso gratuito para el público en general** bajo licencia **GNU General Public License v3.0 (GPL-3.0)**.

* **Autor:** Licenciado Carlos A. Bolaños Lapinski — **EDUPLAY**
* **Componentes utilizados:** Flutter SDK (BSD License), paquete Dart `image` (MIT License), y utilidades del sistema Linux (`gnome-screenshot`, `xdotool`, `imagemagick`).
* El logotipo **EDUPLAY** identifica el proyecto original.