#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

# Rutas comunes de JDK en Ubuntu/Linux. JAVA25_HOME tiene prioridad si viene definida.
find_default_java_home() {
  local candidate
  local candidates=(
    "$HOME/.jdk/jdk-25"
    "$HOME/.jdk/jdk-25.0.3"
    "$HOME/.jdk/jdk-25.0.2"
    "/usr/lib/jvm/java-25-openjdk-amd64"
    "/usr/lib/jvm/jdk-25"
    "/usr/lib/jvm/default-java"
  )

  for candidate in "${candidates[@]}"; do
    if [[ -x "$candidate/bin/javac" && -x "$candidate/bin/java" ]]; then
      echo "$candidate"
      return
    fi
  done
}

JAVA25_HOME="${JAVA25_HOME:-$(find_default_java_home)}"

JAVAC_CMD="${JAVA25_HOME:+$JAVA25_HOME/bin/javac}"
JAVA_CMD="${JAVA25_HOME:+$JAVA25_HOME/bin/java}"
JAVAC_FLAGS=(--enable-preview --source 25)
JAVA_FLAGS=(--enable-preview)

if [[ -n "$JAVA25_HOME" && -x "$JAVAC_CMD" && -x "$JAVA_CMD" ]]; then
  echo "Usando JDK 25 local: $JAVA25_HOME"
else
  JAVAC_CMD="$(command -v javac || true)"
  JAVA_CMD="$(command -v java || true)"

  if [[ -n "$JAVAC_CMD" && -n "$JAVA_CMD" ]]; then
    if "$JAVAC_CMD" -version 2>&1 | grep -Eq '^javac[[:space:]]+25(\.|$)'; then
      echo "Usando JDK 25 desde PATH: $(dirname "$(dirname "$JAVAC_CMD")")"
    else
      echo "Aviso: no se encontro JDK 25 en rutas locales; se usaran java/javac del PATH"
    fi
  else
    echo "Error: no se encontraron java/javac ni en JAVA25_HOME ni en PATH"
    exit 1
  fi
fi

DEFAULT_SRC_DIR="cap03"
SRC_DIR="$DEFAULT_SRC_DIR"
MAIN_CLASS=""
MAIN_SOURCE_FILE=""
RUN_ALL_MAINS="false"

if [[ -n "${1:-}" ]]; then
  if [[ "$1" == *.java && -f "$1" ]]; then
    MAIN_SOURCE_FILE="$1"
    SRC_DIR="$(dirname "$1")"
  elif [[ -d "$1" ]]; then
    SRC_DIR="$1"
    RUN_ALL_MAINS="true"
    if [[ -n "${2:-}" ]]; then
      RUN_ALL_MAINS="false"
      if [[ "$2" == *.java ]]; then
        if [[ -f "$SRC_DIR/$2" ]]; then
          MAIN_SOURCE_FILE="$SRC_DIR/$2"
        elif [[ -f "$2" ]]; then
          MAIN_SOURCE_FILE="$2"
        else
          MAIN_SOURCE_FILE="$SRC_DIR/$2"
        fi
      else
        MAIN_CLASS="$2"
      fi
    fi
  else
    MAIN_CLASS="$1"
  fi
fi

if [[ -n "$MAIN_SOURCE_FILE" ]]; then
  MAIN_CLASS="$(basename "$MAIN_SOURCE_FILE" .java)"
fi

resolve_main_class_case() {
  local search_dir="$1"
  local requested_class="$2"
  local java_file
  local class_name

  if [[ "$requested_class" == *.* ]]; then
    echo "$requested_class"
    return
  fi

  if [[ -f "$search_dir/$requested_class.java" ]]; then
    echo "$requested_class"
    return
  fi

  for java_file in "$search_dir"/*.java; do
    [[ -e "$java_file" ]] || continue
    class_name="$(basename "$java_file" .java)"
    if [[ "${class_name,,}" == "${requested_class,,}" ]]; then
      echo "$class_name"
      return
    fi
  done

  echo "$requested_class"
}

if [[ -n "$MAIN_CLASS" && -d "$SRC_DIR" ]]; then
  MAIN_CLASS="$(resolve_main_class_case "$SRC_DIR" "$MAIN_CLASS")"
fi

if ! compgen -G "$SRC_DIR/*.java" > /dev/null; then
  echo "No se encontraron archivos .java en $SRC_DIR"
  echo "Uso: ./compile-run.sh [carpeta-fuentes] [NombreClaseConMain|Archivo.java]"
  exit 1
fi

SOURCE_DIRS=()
for dir in */; do
  dir="${dir%/}"
  [[ "$dir" == "bin" || "$dir" == "capitulos" ]] && continue
  if ! compgen -G "$dir/*.java" > /dev/null; then
    continue
  fi

  SOURCE_DIRS+=("$dir")
done

if [[ ${#SOURCE_DIRS[@]} -eq 0 ]]; then
  echo "No se encontraron carpetas fuente con archivos .java"
  exit 1
fi

COMPILE_DIRS=()

add_compile_dir() {
  local dir="$1"
  local current

  for current in "${COMPILE_DIRS[@]-}"; do
    if [[ "$current" == "$dir" ]]; then
      return
    fi
  done

  if compgen -G "$dir/*.java" > /dev/null; then
    local dep
    while IFS= read -r dep; do
      if [[ -n "$dep" && -d "$dep" ]] && compgen -G "$dep/*.java" > /dev/null; then
        add_compile_dir "$dep"
      fi
    done < <(sed -n 's/^import[[:space:]]\+\([[:alnum:]_][[:alnum:]_]*\)\..*/\1/p' "$dir"/*.java | sort -u)
  fi

  COMPILE_DIRS+=("$dir")
}

add_compile_dir "$SRC_DIR"

BIN_ROOT="$PWD/bin"
mkdir -p "$BIN_ROOT"

echo "Compilando proyecto completo..."
for dir in "${COMPILE_DIRS[@]}"; do
  out_dir="$BIN_ROOT/$dir"
  mkdir -p "$out_dir"
  "$JAVAC_CMD" "${JAVAC_FLAGS[@]}" -d "$out_dir" "$dir"/*.java
done

echo "Compilacion exitosa."

BIN_CP=""
for dir in "${COMPILE_DIRS[@]}"; do
  d="$BIN_ROOT/$dir"
  [[ -d "$d" ]] || continue
  if [[ -n "$BIN_CP" ]]; then
    BIN_CP="$BIN_CP:$d"
  else
    BIN_CP="$d"
  fi
done

if [[ -z "$BIN_CP" ]]; then
  echo "No se pudo construir el classpath desde $BIN_ROOT"
  exit 1
fi

to_run_class() {
  local java_file="$1"
  local class_name
  class_name="$(basename "$java_file" .java)"

  local pkg
  pkg="$(sed -n 's/^package[[:space:]][[:space:]]*\(.*\);/\1/p' "$java_file" | head -n 1)"

  if [[ -n "$pkg" ]]; then
    echo "$pkg.$class_name"
  else
    echo "$class_name"
  fi
}

has_main_method() {
  local java_file="$1"
  grep -Eq '(^|[[:space:]])void[[:space:]]+main[[:space:]]*\(' "$java_file"
}

run_compiled_class() {
  local run_class="$1"
  echo "Ejecutando $run_class..."
  "$JAVA_CMD" "${JAVA_FLAGS[@]}" -cp "$BIN_CP" "$run_class"
}

if [[ "$RUN_ALL_MAINS" == "true" ]]; then
  run_count=0
  run_failures=0

  for f in "$SRC_DIR"/*.java; do
    if ! has_main_method "$f"; then
      continue
    fi

    run_class="$(to_run_class "$f")"
    if ! run_compiled_class "$run_class"; then
      echo "Aviso: fallo al ejecutar $run_class"
      run_failures=$((run_failures + 1))
    fi

    run_count=$((run_count + 1))
  done

  if [[ "$run_count" -eq 0 ]]; then
    echo "No se encontraron clases ejecutables con main en $SRC_DIR"
    exit 0
  fi

  echo "Se ejecutaron $run_count clase(s) con main en $SRC_DIR"
  if [[ "$run_failures" -gt 0 ]]; then
    echo "Finalizado con $run_failures error(es) de ejecucion"
    exit 1
  fi

  exit 0
fi

if [[ -z "$MAIN_CLASS" ]]; then
  for f in "$SRC_DIR"/*.java; do
    if has_main_method "$f"; then
      MAIN_CLASS="$(basename "$f" .java)"
      MAIN_SOURCE_FILE="$f"
      break
    fi
  done
fi

if [[ -z "$MAIN_CLASS" ]]; then
  echo "No se encontro clase con metodo main en $SRC_DIR"
  exit 0
fi

RUN_CLASS="$MAIN_CLASS"
if [[ "$MAIN_CLASS" != *.* ]] && [[ -f "$SRC_DIR/$MAIN_CLASS.java" ]]; then
  MAIN_SOURCE_FILE="${MAIN_SOURCE_FILE:-$SRC_DIR/$MAIN_CLASS.java}"

  if ! has_main_method "$SRC_DIR/$MAIN_CLASS.java"; then
    if [[ -n "$MAIN_SOURCE_FILE" ]]; then
      echo "La fuente $MAIN_SOURCE_FILE no tiene main tradicional; intentando ejecutar en modo fuente Java 25..."
      "$JAVA_CMD" "${JAVA_FLAGS[@]}" --source 25 "$MAIN_SOURCE_FILE"
      exit 0
    fi

    echo "La clase $MAIN_CLASS se ha compilado, pero no tiene metodo main."
    exit 0
  fi

  RUN_CLASS="$(to_run_class "$SRC_DIR/$MAIN_CLASS.java")"
fi

run_compiled_class "$RUN_CLASS"
