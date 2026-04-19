# ESP32 MQTT Topics Guide

Dokumen ini ditujukan untuk programmer ESP32 yang akan mengirim data sensor dan menerima command dari aplikasi Flutter Smart Greenhouse.

## Broker dan Client
- Broker MQTT: sesuaikan dengan IP laptop/PC yang menjalankan Mosquitto
- Port default: `1883`
- Protocol: MQTT tanpa TLS
- Payload: string plain text, bukan JSON

## Topic yang Harus Dipublish ESP32

### Sensor
| Topic | Payload | Contoh |
|---|---|---|
| `greenhouse/sensor/suhu` | angka suhu | `32.5` |
| `greenhouse/sensor/kelembaban` | angka kelembaban udara | `76.3` |
| `greenhouse/sensor/tanah` | angka kelembaban tanah | `41.8` |
| `greenhouse/sensor/cahaya` | angka intensitas cahaya | `512` |

### Status Aktuator
| Topic | Payload | Contoh |
|---|---|---|
| `greenhouse/aktuator/kipas/status` | `ON` / `OFF` | `ON` |
| `greenhouse/aktuator/pompa/status` | `ON` / `OFF` | `OFF` |
| `greenhouse/aktuator/lampu/status` | `ON` / `OFF` | `ON` |

## Topic yang Harus Di-subscribe ESP32

### Command Manual dari Aplikasi
| Topic | Payload | Keterangan |
|---|---|---|
| `greenhouse/aktuator/kipas/cmd` | `ON` / `OFF` | Nyalakan atau matikan kipas |
| `greenhouse/aktuator/pompa/cmd` | `ON` / `OFF` | Nyalakan atau matikan pompa |
| `greenhouse/aktuator/lampu/cmd` | `ON` / `OFF` | Nyalakan atau matikan lampu |

### Mode Kerja dari Aplikasi
| Topic | Payload | Keterangan |
|---|---|---|
| `greenhouse/mode/kipas` | `AUTO` / `MANUAL` | Mode kipas |
| `greenhouse/mode/pompa` | `AUTO` / `MANUAL` | Mode pompa |
| `greenhouse/mode/lampu` | `AUTO` / `MANUAL` | Mode lampu |

## Aturan Payload
- Semua payload sensor harus berupa string numerik.
- Jangan kirim satuan di payload.
- Contoh benar: `35.2`
- Contoh salah: `35.2 C`
- Status aktuator harus konsisten menggunakan `ON` dan `OFF`.
- Mode aktuator harus konsisten menggunakan `AUTO` dan `MANUAL`.

## Urutan Integrasi yang Disarankan
1. ESP32 connect ke Wi-Fi.
2. ESP32 connect ke broker MQTT.
3. Subscribe semua topic command dan mode.
4. Publish data sensor secara periodik.
5. Saat aktuator berubah, publish status terbaru ke topic status yang sesuai.

## Contoh Sketch Arduino Minimal

```cpp
#include <WiFi.h>
#include <PubSubClient.h>

const char* ssid = "NAMA_WIFI";
const char* password = "PASSWORD_WIFI";
const char* mqttServer = "192.168.1.100";
const int mqttPort = 1883;

WiFiClient espClient;
PubSubClient client(espClient);

void callback(char* topic, byte* payload, unsigned int length) {
  String message;
  for (unsigned int i = 0; i < length; i++) {
    message += (char)payload[i];
  }

  if (String(topic) == "greenhouse/aktuator/kipas/cmd") {
    digitalWrite(2, message == "ON" ? HIGH : LOW);
    client.publish("greenhouse/aktuator/kipas/status", message.c_str());
  }
}

void connectWiFi() {
  WiFi.begin(ssid, password);
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
  }
}

void connectMQTT() {
  while (!client.connected()) {
    if (client.connect("esp32_greenhouse")) {
      client.subscribe("greenhouse/aktuator/kipas/cmd");
      client.subscribe("greenhouse/aktuator/pompa/cmd");
      client.subscribe("greenhouse/aktuator/lampu/cmd");
      client.subscribe("greenhouse/mode/kipas");
      client.subscribe("greenhouse/mode/pompa");
      client.subscribe("greenhouse/mode/lampu");
    } else {
      delay(2000);
    }
  }
}

void setup() {
  pinMode(2, OUTPUT);
  Serial.begin(115200);
  connectWiFi();
  client.setServer(mqttServer, mqttPort);
  client.setCallback(callback);
}

unsigned long lastPublish = 0;

void loop() {
  if (!client.connected()) {
    connectMQTT();
  }

  client.loop();

  if (millis() - lastPublish > 5000) {
    lastPublish = millis();

    float suhu = 32.5;
    float kelembabanUdara = 76.3;
    float kelembabanTanah = 41.8;
    float cahaya = 512.0;

    client.publish("greenhouse/sensor/suhu", String(suhu, 1).c_str());
    client.publish(
      "greenhouse/sensor/kelembaban",
      String(kelembabanUdara, 1).c_str()
    );
    client.publish(
      "greenhouse/sensor/tanah",
      String(kelembabanTanah, 1).c_str()
    );
    client.publish("greenhouse/sensor/cahaya", String(cahaya, 1).c_str());
  }
}
```

## Checklist ESP32
- Broker IP sudah benar
- Semua topic sesuai dokumentasi
- Payload sensor berupa string numerik
- Status aktuator dipublish setelah berubah
- Subscribe topic mode dan command aktif
