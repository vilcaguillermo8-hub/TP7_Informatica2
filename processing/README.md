# Codigo de Processing Interfaz Grafica

Este sketch implementa el entorno grafico en la PC para monitorear en tiempo real las entradas digitales (`E1`, `E2`) y controlar las salidas (`L1`, `L2`) conectadas al Arduino mediante comunicacion serie por USB a `9600 bps`[cite: 2, 3].

## Estructura y funciones principales
- **`setup()`**: Configura el tamaño de la ventana (`650x450`), la alineacion de textos, detecta el puerto serie disponible, inicializa la conexion a `9600 bps` y envia el comando `PEDIR\n` para sincronizar el estado inicial con la placa.
- **`draw()`**: Bucle principal de renderizado que consulta continuamente el puerto serie mediante `leer_datos_serie()` y redibuja los sectores de **Entradas** (`E1`, `E2`) y **Salidas** (`L1`, `L2`) junto con la barra de estado inferior
- **`dibujar_casillero_entrada()` y `dibujar_circulo_salida()`**: Actualiza cada indicador cambiando su color de relleno segun el estado logico recibido desde Arduino (verde para entradas en alto, amarillo para salidas encendidas y blanco en estado bajo), ademas de resaltar el borde al pasar el cursor sobre las salidas
- **`mousePressed()`**: Detecta si el usuario hizo clic dentro del area circular de `L1` o `L2` y envia la orden `T1\n` o `T2\n` por puerto serie para conmutar el LED fisico correspondiente
- **`leer_datos_serie()` e `interpretar_trama()`**: Acumulan los caracteres recibidos hasta detectar un salto de linea (`\n`) y separan los campos de la trama `S:e1,e2,l1,l2` para actualizar las variables booleanas de la interfaz.

## Requisitos y ejecucion
1. Tener instalado **Processing 4** (con la libreria nativa `processing.serial.*`).
2. Asegurarse de que el **Monitor Serie** del IDE de Arduino este cerrado para no bloquear el puerto COM.
3. Conectar el Arduino por USB y ejecutar el archivo `.pde`.