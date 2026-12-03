// Pines digitales a las entradas E1 y E2
const int PIN_ENTRADA_1 = 2;
const int PIN_ENTRADA_2 = 3;

// Pines digitales a las salidas L1 y L2
const int PIN_SALIDA_1 = 8;
const int PIN_SALIDA_2 = 9;

// Estados actuales de las entradas
bool estado_entrada_1 = false;
bool estado_entrada_2 = false;

// Ultima lectura para el antirrebote
bool ultima_lectura_1 = false;
bool ultima_lectura_2 = false;

// Estados actuales de las salidas
bool estado_salida_1 = false;
bool estado_salida_2 = false;

// Tiempos de control para antirrebote y envio periodico
unsigned long ultimo_rebote_1 = 0;
unsigned long ultimo_rebote_2 = 0;
unsigned long ultimo_envio = 0;
const unsigned long TIEMPO_REBOTE_MS = 35;
const unsigned long INTERVALO_ENVIO_MS = 100;

// Buffer para los comandos recibidos desde Processing
String buffer_serie = "";

// Envia por serie el estado de E1, E2, L1 y L2 en formato S:e1,e2,l1,l2
void enviar_estado() {
  Serial.print("S:");
  Serial.print(estado_entrada_1 ? 1 : 0);
  Serial.print(",");
  Serial.print(estado_entrada_2 ? 1 : 0);
  Serial.print(",");
  Serial.print(estado_salida_1 ? 1 : 0);
  Serial.print(",");
  Serial.println(estado_salida_2 ? 1 : 0);
}

void actualizar_salidas() {
  digitalWrite(PIN_SALIDA_1, estado_salida_1 ? HIGH : LOW);
  digitalWrite(PIN_SALIDA_2, estado_salida_2 ? HIGH : LOW);
}

// Procesa ordenes enviadas desde la interfaz en Processing
void procesar_comando(String comando) {
  comando.trim();
  if (comando == "T1") {
    // Cambia la salida L1 cuando el usuario hace clic en la interfaz
    estado_salida_1 = !estado_salida_1;
    actualizar_salidas();
    enviar_estado();
  } else if (comando == "T2") {
    // Cambia la salida L2 cuando el usuario hace clic en la interfaz
    estado_salida_2 = !estado_salida_2;
    actualizar_salidas();
    enviar_estado();
  } else if (comando == "PEDIR") {
    enviar_estado();
  }
}

// Lee pulsadores o llaves con antirrebote y vincula cada entrada a su salida
void leer_entradas() {
  unsigned long tiempo_actual = millis();

  bool lectura_1 = digitalRead(PIN_ENTRADA_1) == HIGH;
  if (lectura_1 != ultima_lectura_1) {
    ultimo_rebote_1 = tiempo_actual;
    ultima_lectura_1 = lectura_1;
  }
  if ((tiempo_actual - ultimo_rebote_1) > TIEMPO_REBOTE_MS && estado_entrada_1 != lectura_1) {
    bool entrada_1_anterior = estado_entrada_1;
    estado_entrada_1 = lectura_1;

    // Activa la salida L1 al pulsar o cambiar la entrada E1
    if (!entrada_1_anterior && estado_entrada_1) {
      estado_salida_1 = !estado_salida_1;
      actualizar_salidas();
    }
    enviar_estado();
  }

  bool lectura_2 = digitalRead(PIN_ENTRADA_2) == HIGH;
  if (lectura_2 != ultima_lectura_2) {
    ultimo_rebote_2 = tiempo_actual;
    ultima_lectura_2 = lectura_2;
  }
  if ((tiempo_actual - ultimo_rebote_2) > TIEMPO_REBOTE_MS && estado_entrada_2 != lectura_2) {
    bool entrada_2_anterior = estado_entrada_2;
    estado_entrada_2 = lectura_2;

    // Activa la salida L2 al pulsar o cambiar la entrada E2
    if (!entrada_2_anterior && estado_entrada_2) {
      estado_salida_2 = !estado_salida_2;
      actualizar_salidas();
    }
    enviar_estado();
  }
}

// Lee caracteres entrantes por puerto serie hasta encontrar salto de linea
void leer_puerto_serie() {
  while (Serial.available() > 0) {
    char caracter = (char)Serial.read();
    if (caracter == '\n') {
      procesar_comando(buffer_serie);
      buffer_serie = "";
    } else if (caracter != '\r') {
      buffer_serie += caracter;
    }
  }
}

void setup() {
  pinMode(PIN_ENTRADA_1, INPUT);
  pinMode(PIN_ENTRADA_2, INPUT);
  pinMode(PIN_SALIDA_1, OUTPUT);
  pinMode(PIN_SALIDA_2, OUTPUT);

  actualizar_salidas();

  Serial.begin(9600);
  delay(200);
  enviar_estado();
}

void loop() {
  leer_entradas();
  leer_puerto_serie();

  // Renueva el estado para Processing de forma periodica
  if (millis() - ultimo_envio >= INTERVALO_ENVIO_MS) {
    ultimo_envio = millis();
    enviar_estado();
  }
}