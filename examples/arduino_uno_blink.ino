// Standard Arduino / ESP32 / RP2040 bridge example (compiled via arduino-cli)
// Run with: ./punkmcu flash uno examples/arduino_uno_blink.ino
void setup() {
  pinMode(LED_BUILTIN, OUTPUT);
  Serial.begin(115200);
  Serial.println("[punkMCU] Arduino bridge ready!");
}

void loop() {
  digitalWrite(LED_BUILTIN, HIGH);
  delay(250);
  digitalWrite(LED_BUILTIN, LOW);
  delay(250);
}
