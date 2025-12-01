#!/bin/bash

KEY_DIR="key_pair"

# Создание папки в текущей директории
mkdir -p "$KEY_DIR"

# Генерация ключей ed25519
ssh-keygen -t rsa -b 2048 -m PEM -f "$KEY_DIR"/my_key -N "" && \
ssh-keygen -f "$KEY_DIR"/my_key.pub -e -m pem > "$KEY_DIR"/my_key.pem && \
rm -f "$KEY_DIR"/my_key.pub

echo "Ключи успешно созданы в "$KEY_DIR""
