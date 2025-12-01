#!/bin/bash

MESSAGE_FILE="message.txt"
PUBLIC_KEY_FILE="ded_open_key.pem"
OUTPUT_FILE="encrypted_message.txt"

# Шифрование с использованием pkeyutl
openssl pkeyutl -encrypt -pubin -inkey "$PUBLIC_KEY_FILE" -in "$MESSAGE_FILE" | base64 > "$OUTPUT_FILE"

if [ $? -eq 0 ]; then
  echo "Сообщение успешно зашифровано в файл $OUTPUT_FILE"
else
  echo "Ошибка при шифровании"
  exit 2
fi
