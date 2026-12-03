# TP Nº 7 Entorno Grafico Arduino y Processing

**Catedra:** Informatica II  
**Carrera:** Ingenieria Electronica  
**Alumno:** Guillermo Vilca
## Introduccion
Este proyecto corresponde al Trabajo Practico N.º 7 de Informatica II. Consiste en una interfaz grafica en Processing que se comunica de forma bidireccional por puerto serie con una placa Arduino para visualizar y controlar entradas y salidas digitales

## Funcionamiento
- **Entradas (`E1` y `E2`):** Se muestran con colores en la interfaz segun su estado alto o bajo leido desde los pulsadores o llaves conectados al Arduino. Al activarse una entrada fisica, tambien se activa la salida correspondiente
- **Salidas (`L1` y `L2`):** Se representan como dos circulos en la pantalla y reflejan el estado de los LEDs. Al hacer clic con el mouse sobre `L1` o `L2` en Processing, se envia una orden por serie para alternar la salida en el Arduino
- **Comunicacion bidireccional:** El Arduino envia el estado actual de entradas y salidas por USB hacia la PC y recibe las ordenes de control generadas desde la interfaz grafica

## Contenido del repositorio
- Codigo fuente de Arduino (`.ino`) con lectura antirebote de entradas, control de salidas y manejo del puerto serie
- Codigo fuente de Processing (`.pde`) con el entorno grafico y la comunicacion serie
- Esquemático del circuito utilizado para las conexiones.
- Este archivo `README.md` con la introduccion al proyecto


TP7_informatica2/
├── README.md
├── arduino/
│   └── tp7_io_arduino/
│       └── tp7_io_arduino.ino
│       └── esquematico_tp7.png
├── processing/
│   └── tp7_io_processing/
│       └── tp7_io_processing.pde
