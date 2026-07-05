#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

DEFAULT_JAVA_HOME="/Users/albertosanmartin/java25/jdk-25.0.3.jdk/Contents/Home"
JAVA25_HOME="${JAVA25_HOME:-$DEFAULT_JAVA_HOME}"

JAVAC_CMD="$JAVA25_HOME/bin/javac"
JAVA_CMD="$JAVA25_HOME/bin/java"
JAVAC_FLAGS=(--release 25)

if [[ ! -x "$JAVAC_CMD" || ! -x "$JAVA_CMD" ]]; then
  echo "Aviso: no se encontro JDK 25 en $JAVA25_HOME"
  echo "Se usaran java/javac disponibles en PATH"
  JAVAC_CMD="javac"
  JAVA_CMD="java"
else
  echo "Usando JDK 25 local: $JAVA25_HOME"
fi

DEFAULT_SRC_DIR="cap03"
SRC_DIR="${1:-$DEFAULT_SRC_DIR}"
MAIN_CLASS="${2:-}"

if [[ ! -d "$SRC_DIR" ]]; then
  MAIN_CLASS="$SRC_DIR"
  SRC_DIR="$DEFAULT_SRC_DIR"
fi

if ! compgen -G "$SRC_DIR/*.java" > /dev/null; then
  echo "No se encontraron archivos .java en $SRC_DIR"
  echo "Uso: ./compile-run.sh [carpeta-fuentes] [NombreClaseConMain]"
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
  grep -Eq '(^|[[:space:]])(public[[:space:]]+static[[:space:]]+)?void[[:space:]]+main[[:space:]]*\(' "$java_file"
}

if [[ -z "$MAIN_CLASS" ]]; then
  for f in "$SRC_DIR"/*.java; do
    if has_main_method "$f"; then
      MAIN_CLASS="$(basename "$f" .java)"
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
  if ! has_main_method "$SRC_DIR/$MAIN_CLASS.java"; then
    echo "La clase $MAIN_CLASS se ha compilado, pero no tiene metodo main."
    exit 0
  fi

  RUN_CLASS="$(to_run_class "$SRC_DIR/$MAIN_CLASS.java")"
fi

echo "Ejecutando $RUN_CLASS..."
"$JAVA_CMD" -cp "$BIN_CP" "$RUN_CLASS"
