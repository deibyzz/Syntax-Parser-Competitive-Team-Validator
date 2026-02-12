#!/bin/bash

echo "--- Iniciando configuración automática del entorno ---"

# 1. Crear entorno virtual si no existe
if [ ! -d "venv" ]; then
    echo "Creando entorno virtual (venv)..."
    python3 -m venv venv
fi

# 2. Activar entorno
source venv/bin/activate

# 3. Instalar dependencias
echo "Instalando dependencias..."
pip install -r requirements.txt

# 4. Compilar
echo "Compilando con Flex y G++..."
make