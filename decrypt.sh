#!/bin/bash

# Имена файлов
PRIVATE_KEY_FILE="./key_pair/my_key"
ENCRYPTED_FILE="input_encrypted_message.txt"
TEMP_ENCRYPTED_FILE="encrypted_message.bin"
DECRYPTED_FILE="decrypted_message.txt"
ENCRYPTED_KEY_FILE="extracted_key.enc"
ENCRYPTED_MESSAGE_FILE="extracted_message.enc"

# Проверка наличия файла с зашифрованным сообщением
if [ ! -f "$ENCRYPTED_FILE" ]; then
    echo "Файл $ENCRYPTED_FILE не найден!"
    exit 1
fi

# Удаление файла decrypted_message.txt, если он существует
if [ -f "$DECRYPTED_FILE" ]; then
    rm "$DECRYPTED_FILE"
    echo "Файл $DECRYPTED_FILE уже существовал и был удален."
fi

# получаем из base64 сообщение
base64 -d "$ENCRYPTED_FILE" > "$TEMP_ENCRYPTED_FILE"

# Чтение размера зашифрованного ключа
read -r KEY_SIZE < "$TEMP_ENCRYPTED_FILE"

# Извлекаем зашифрованный ключ
dd if="$TEMP_ENCRYPTED_FILE" bs=1 skip=$((${#KEY_SIZE} + 1)) count="$KEY_SIZE" of="$ENCRYPTED_KEY_FILE"

# Извлекаем зашифрованное сообщение
dd if="$TEMP_ENCRYPTED_FILE" bs=1 skip=$((${#KEY_SIZE} + 1 + KEY_SIZE)) of="$ENCRYPTED_MESSAGE_FILE"

# Проверка на пустоту зашифрованного ключа
if [ ! -s "$ENCRYPTED_KEY_FILE" ]; then
    echo "Ошибка: зашифрованный ключ пуст!"
    exit 1
fi

# Расшифровка симметричного ключа с использованием приватного ключа
openssl pkeyutl -decrypt -in "$ENCRYPTED_KEY_FILE" -out "symmetric_key.bin" -inkey "$PRIVATE_KEY_FILE"

# Расшифровка сообщения с использованием симметричного ключа
openssl enc -d -aes-256-cbc -in "$ENCRYPTED_MESSAGE_FILE" -out "$DECRYPTED_FILE" -pass file:"symmetric_key.bin" -pbkdf2

# Удаление временных файлов
rm "$ENCRYPTED_MESSAGE_FILE" "$ENCRYPTED_KEY_FILE" "$TEMP_ENCRYPTED_FILE" "symmetric_key.bin"

echo "Сообщение успешно расшифровано и сохранено в $DECRYPTED_FILE"
