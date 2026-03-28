#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>
#include <string>

// ===============================
// BLE UUIDs (must match Flutter)
// ===============================
#define SERVICE_UUID        "12345678-1234-1234-1234-1234567890ab"
#define CHARACTERISTIC_UUID "abcd1234-5678-1234-5678-abcdef123456"

// ===============================
// Send exact serial command to host computer
// ===============================
void sendSerialCommand(const char* cmdWord)
{
  Serial.print(cmdWord);   // exact text sent over USB serial
}

// ===============================
// BLE callback
// ===============================
class CommandCallbacks : public BLECharacteristicCallbacks
{
  void onWrite(BLECharacteristic *pCharacteristic)
  {
    String value = pCharacteristic->getValue();

    if (!value.isEmpty())
    {
      char cmd = value[0];

      switch (cmd)
      {
        case 'M':
          sendSerialCommand("mm on\n");
          break;

        case 'N':
          sendSerialCommand("mm off\n");
          break;

        case 'F':
          sendSerialCommand("forward\n");
          break;

        case 'B':
          sendSerialCommand("backward\n");
          break;

        case 'L':
          sendSerialCommand("left\n");
          break;

        case 'R':
          sendSerialCommand("right\n");
          break;

        case 'S':
          sendSerialCommand("stop\n");
          break;

        case 'O':
          sendSerialCommand("follow on\n");
          break;

        case 'P':
          sendSerialCommand("follow off\n");
          break;

        default:
          sendSerialCommand("invalid\n");
          break;
      }
    }
  }
};

void setup()
{
  Serial.begin(9600);
  delay(1000);

  BLEDevice::init("WagonESP32");
  BLEServer *pServer = BLEDevice::createServer();

  BLEService *pService = pServer->createService(SERVICE_UUID);

  BLECharacteristic *pCharacteristic = pService->createCharacteristic(
    CHARACTERISTIC_UUID,
    BLECharacteristic::PROPERTY_WRITE
  );

  pCharacteristic->setCallbacks(new CommandCallbacks());
  pCharacteristic->addDescriptor(new BLE2902());

  pService->start();

  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID(SERVICE_UUID);
  pAdvertising->start();

  Serial.println("BLE WagonESP32 is ready and advertising...");
}

void loop()
{
  // nothing needed here
}