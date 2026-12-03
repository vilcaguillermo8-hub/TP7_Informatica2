# Codigo de Arduino Control de Entrad/Salida

Este programa se ejecuta en la placa Arduino y gestiona la lectura de dos entradas digitales con antirrebote, el accionamiento de dos salidas (LEDs) y el intercambio bidireccional de datos por puerto serie USB con Processing[cite: 2, 3].

## Asignacion de pines
- **`PIN_ENTRADA_1` (Pin 2)**: Pulsador o llave `E1` con resistencia a GND.
- **`PIN_ENTRADA_2` (Pin 3)**: Pulsador o llave `E2` con resistencia a GND.
- **`PIN_SALIDA_1` (Pin 8)**: LED `L1` con resistencia limitadora a GND.
- **`PIN_SALIDA_2` (Pin 9)**: LED `L2` con resistencia limitadora a GND.

## Estructura y funciones principales
- **`setup()`**: Define los pines de entrada (`INPUT`) y salida (`OUTPUT`), inicializa las salidas en estado bajo, abre la comunicacion serie a `9600 bps` y envia el estado inicial a la PC
- **`loop()`**: Ejecuta la lectura de entradas (`leer_entradas()`), la lectura de comandos entrantes (`leer_puerto_serie()`) y un envio periodico cada `100 ms` para mantener sincronizada la interfaz.
- **`leer_entradas()`**: Usa un filtro antirrebote por software (`TIEMPO_REBOTE_MS = 35 ms`) usando `millis()`. Cuando detecta un flanco ascendente en `E1` o `E2`, cambia el estado de la salida (`L1` o `L2`), actualiza los pines fisicos y notifica el cambio por serie
- **`leer_puerto_serie()` y `procesar_comando()`**: Leen caracteres hasta encontrar `\n` e interpretan los comandos enviados por Processing:
  - `T1`: Alterna el estado logico y fisico de `L1`.
  - `T2`: Alterna el estado logico y fisico de `L2`.
  - `PEDIR`: Envia de inmediato el estado actual de todas las E/S.
- **`enviar_estado()`**: Transmite por USB la trama `S:e1,e2,l1,l2` con valores `1` o `0` segun el estado actual de cada canal

![Esquematico del circuito](arduino/Esquema.png)
![Esquematico del circuito](arduino/Esquematico.png)