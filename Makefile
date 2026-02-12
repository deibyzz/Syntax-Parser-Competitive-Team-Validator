# --- Variables de compilación ---
CXX = g++
LEX = flex++
TARGET = pokeapp

# Capturamos la configuración de Pybind11 y Python una sola vez
PY_INCLUDES := $(shell python3 -m pybind11 --includes)
PY_LDFLAGS  := $(shell python3-config --ldflags --embed)

# Flags de compilación
CXXFLAGS = -std=c++11 -O3 $(PY_INCLUDES)

# --- Reglas ---

# Regla por defecto (lo que se ejecuta si solo escribes 'make')
all: $(TARGET)

# 2. Genera 'pokeapp' desde 'lex.yy.cc'
$(TARGET): lex.yy.cc
	$(CXX) lex.yy.cc $(CXXFLAGS) $(PY_LDFLAGS) -o $(TARGET)

# 1. Genera 'lex.yy.cc' desde 'analizador.l'
lex.yy.cc: analizador.l
	$(LEX) analizador.l

# Regla para limpiar archivos generados
clean:
	rm -f $(TARGET) lex.yy.cc