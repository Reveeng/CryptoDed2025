#!/bin/bash

# Спасибо Руслан!
# Имена файлов
MESSAGE_FILE="message.txt"
PUBLIC_KEY_FILE="ded_open_key"
OUTPUT_FILE="encrypted_message.txt"
TEMP_OUTPUT_FILE="encrypted_message.bin"

# Проверка наличия файла с сообщением
if [ ! -f "$MESSAGE_FILE" ]; then
    echo "Файл $MESSAGE_FILE не найден!"
    exit 1
fi

if [ ! -f "$PUBLIC_KEY_FILE" ]; then
    echo "Файл $PUBLIC_KEY_FILE не найден!"
    exit 1
fi

# Удаление файла encrypted_message.txt, если он существует
if [ -f "$OUTPUT_FILE" ]; then
    rm "$OUTPUT_FILE"
    echo "Файл $OUTPUT_FILE уже существовал и был удален."
fi

# Генерация симметричного ключа
SYMMETRIC_KEY_FILE="symmetric_key.bin"
openssl rand -out "$SYMMETRIC_KEY_FILE" 32

# Шифрование сообщения с использованием симметричного ключа
openssl enc -aes-256-cbc -salt -in "$MESSAGE_FILE" -out "${MESSAGE_FILE}.enc" -pass file:"$SYMMETRIC_KEY_FILE" -pbkdf2

# Шифрование симметричного ключа с использованием публичного ключа
openssl pkeyutl -encrypt -pubin -in "$SYMMETRIC_KEY_FILE" -out "${SYMMETRIC_KEY_FILE}.enc" -inkey "$PUBLIC_KEY_FILE"

# Объединение зашифрованного сообщения и зашифрованного ключа в один файл. Сначала записываем размер зашифрованного ключа
KEY_SIZE=$(stat -c %s "${SYMMETRIC_KEY_FILE}.enc")
echo "$KEY_SIZE" > "$TEMP_OUTPUT_FILE"
cat "${SYMMETRIC_KEY_FILE}.enc" >> "$TEMP_OUTPUT_FILE"
cat "${MESSAGE_FILE}.enc" >> "$TEMP_OUTPUT_FILE"

# Переведем в base64 для легкого копирования вне файла
base64 "$TEMP_OUTPUT_FILE" > "$OUTPUT_FILE"

# Удаление временных файлов
rm "${MESSAGE_FILE}.enc" "${SYMMETRIC_KEY_FILE}.enc" "$SYMMETRIC_KEY_FILE" "$TEMP_OUTPUT_FILE"

echo "Сообщение успешно зашифровано и сохранено в $OUTPUT_FILE"
