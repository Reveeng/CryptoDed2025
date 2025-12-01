#!/bin/bash

ENCRYPTED_FILE="input_encrypted_message"
PRIVATE_KEY_FILE="./key_pair/my_key"
OUTPUT_FILE="decrypted_message.txt"

# Раскодируем файл
base64 -d "$ENCRYPTED_FILE".txt > "$ENCRYPTED_FILE".bin
# Потом расшифровываем
openssl pkeyutl -decrypt -inkey "$PRIVATE_KEY_FILE" -in "$ENCRYPTED_FILE".bin -out decrypted_message.txt && rm -f "$ENCRYPTED_FILE".bin 

if [ $? -eq 0 ]; then
  echo "Сообщение успешно расшифровано в файл $OUTPUT_FILE"
else
  echo "Ошибка при расшифровке"
  exit 2
fi
