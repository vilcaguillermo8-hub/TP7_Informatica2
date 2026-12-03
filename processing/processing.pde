import processing.serial.*;

Serial puerto_serie;
String buffer_lectura = "";

// Estados desde Arduino
boolean entrada_1_activa = false;
boolean entrada_2_activa = false;
boolean salida_1_activa = false;
boolean salida_2_activa = false;

// Posiciones y tamaños de las cajas de entrada y circulos de salida
float pos_x_e1 = 270, pos_y_e1 = 120, ancho_entrada = 120, alto_entrada = 80;
float pos_x_e2 = 440, pos_y_e2 = 120;

float pos_x_l1 = 330, pos_y_l1 = 330, diametro_salida = 90;
float pos_x_l2 = 500, pos_y_l2 = 330;

void setup() {
  size(650, 450);
  smooth(4);
  textAlign(CENTER, CENTER);

  String[] puertos = Serial.list();
  if (puertos.length > 0) {
    puerto_serie = new Serial(this, puertos[0], 9600);
    puerto_serie.clear();
    puerto_serie.write("PEDIR\n");
  }
}

void draw() {
  background(245);
  leer_datos_serie();

  dibujar_etiqueta_seccion("Entradas", 70, 120, 150, 80, color(143, 170, 220));
  dibujar_casillero_entrada("E1", pos_x_e1, pos_y_e1, ancho_entrada, alto_entrada, entrada_1_activa);
  dibujar_casillero_entrada("E2", pos_x_e2, pos_y_e2, ancho_entrada, alto_entrada, entrada_2_activa);

  dibujar_etiqueta_seccion("Salidas", 70, 290, 150, 80, color(248, 203, 173));
  dibujar_circulo_salida("L1", pos_x_l1, pos_y_l1, diametro_salida, salida_1_activa);
  dibujar_circulo_salida("L2", pos_x_l2, pos_y_l2, diametro_salida, salida_2_activa);

  dibujar_pie_estado();
}

void dibujar_etiqueta_seccion(String texto_etiqueta, float x, float y, float ancho, float alto, color color_fondo) {
  stroke(120);
  strokeWeight(1.5);
  fill(color_fondo);
  rect(x, y, ancho, alto);

  fill(25);
  textSize(24);
  text(texto_etiqueta, x + ancho / 2, y + alto / 2);
}

void dibujar_casillero_entrada(String etiqueta, float x, float y, float ancho, float alto, boolean esta_activa) {
  stroke(20);
  strokeWeight(3);

  // Verde cuando la entrada esta en estado alto, blanco cuando esta en bajo
  fill(esta_activa ? color(76, 175, 80) : color(255));
  rect(x, y, ancho, alto);

  fill(esta_activa ? color(255) : color(20));
  textSize(26);
  text(etiqueta, x + ancho / 2, y + alto / 2);
}

void dibujar_circulo_salida(String etiqueta, float cx, float cy, float diametro, boolean esta_activa) {
  boolean cursor_encima = dist(mouseX, mouseY, cx, cy) <= diametro / 2.0;

  stroke(cursor_encima ? color(30, 90, 180) : color(20));
  strokeWeight(cursor_encima ? 4 : 3);

  // Amarillo cuando el LED esta encendido, blanco cuando esta apagado
  fill(esta_activa ? color(255, 214, 10) : color(255));
  ellipse(cx, cy, diametro, diametro);

  fill(20);
  textSize(26);
  text(etiqueta, cx, cy);
}

void dibujar_pie_estado() {
  fill(80);
  textSize(13);
  textAlign(LEFT, CENTER);
  String mensaje_estado = (puerto_serie != null)
    ? "Puerto serie conectado (9600 bps)  |  Clic en L1 o L2 para cambiar salida"
    : "Sin conexion serie";
  text(mensaje_estado, 70, 420);
  textAlign(CENTER, CENTER);
}

// Detecta clics sobre las salidas L1 y L2 para enviar la orden a Arduino
void mousePressed() {
  if (dist(mouseX, mouseY, pos_x_l1, pos_y_l1) <= diametro_salida / 2.0) {
    if (puerto_serie != null) {
      puerto_serie.write("T1\n");
    } else {
      salida_1_activa = !salida_1_activa;
    }
  } else if (dist(mouseX, mouseY, pos_x_l2, pos_y_l2) <= diametro_salida / 2.0) {
    if (puerto_serie != null) {
      puerto_serie.write("T2\n");
    } else {
      salida_2_activa = !salida_2_activa;
    }
  }
}

void leer_datos_serie() {
  if (puerto_serie == null) return;

  while (puerto_serie.available() > 0) {
    char caracter = puerto_serie.readChar();
    if (caracter == '\n') {
      interpretar_trama(trim(buffer_lectura));
      buffer_lectura = "";
    } else if (caracter != '\r') {
      buffer_lectura += caracter;
    }
  }
}

// Interpreta datos con formato S:e1,e2,l1,l2 enviados por Arduino
void interpretar_trama(String trama) {
  if (!trama.startsWith("S:")) return;
  String[] campos = split(trama.substring(2), ',');
  if (campos.length == 4) {
    entrada_1_activa = int(trim(campos[0])) == 1;
    entrada_2_activa = int(trim(campos[1])) == 1;
    salida_1_activa = int(trim(campos[2])) == 1;
    salida_2_activa = int(trim(campos[3])) == 1;
  }
}