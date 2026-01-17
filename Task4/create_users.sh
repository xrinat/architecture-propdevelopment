#!/bin/bash
export MSYS_NO_PATHCONV=1
# Создаем ключи и запросы (CSR) для разработчика Ивана
openssl genrsa -out ivan.key 2048
openssl req -new -key ivan.key -out ivan.csr -subj "/CN=ivan/O=developers"

# Создаем ключи и запросы (CSR) для аналитика Петра
openssl genrsa -out petr.key 2048
openssl req -new -key petr.key -out petr.csr -subj "/CN=petr/O=analysts"




