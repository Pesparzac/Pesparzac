#!/usr/bin/env bash
# Deja listo el barrido automático del perfil WordPress (references/ins-perfil-wp.md).
# 1. Instala PHP con apt si falta (solo repositorios de Ubuntu).
# 2. Comprueba la versión mínima de PHP y las extensiones que necesita phpcs.
# 3. Verifica assets/phpcs/herramientas.tar.gz contra assets/phpcs/SHA256SUMS,
#    lo descomprime en una carpeta temporal y verifica cada archivo extraído:
#    el código que se ejecuta es el que se validó.
# 4. Comprueba que phpcs ve los estándares y escribe las versiones para el anexo D.
# Las herramientas van en un solo archivo porque la subida de skills limita el
# número de ficheros. No escribe en la skill. La carpeta temporal se puede fijar
# con AUTOVAL_TMP; scripts/barrido_wp.py la encuentra por el mismo cálculo.
# Salida 0: listo. Distinta de 0: el barrido no se puede hacer; el dossier lo dice
# en el anexo D y Seguridad no pasa de ⚠️.
set -u

PHP_MINIMO="7.4"
EXTENSIONES="tokenizer xmlwriter simplexml xmlreader libxml filter"

SKILL="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSETS="$SKILL/assets/phpcs"
PAQUETE="$ASSETS/herramientas.tar.gz"

fallo() { echo "NO LISTO: $*" >&2; exit 1; }

# 1. PHP
if ! command -v php >/dev/null 2>&1; then
    echo "PHP no está instalado; instalando php-cli, php-xml y php-mbstring con apt…"
    SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
    export DEBIAN_FRONTEND=noninteractive
    $SUDO apt-get update -qq >/dev/null 2>&1 || fallo "apt-get update ha fallado"
    $SUDO apt-get install -y -qq php-cli php-xml php-mbstring >/dev/null 2>&1 \
        || fallo "apt-get install php-cli ha fallado"
    command -v php >/dev/null 2>&1 || fallo "php sigue sin estar disponible tras apt"
fi

# 2. Versión y extensiones
VERSION_PHP="$(php -r 'echo PHP_VERSION;')"
php -r "exit(version_compare(PHP_VERSION, '$PHP_MINIMO', '>=') ? 0 : 1);" \
    || fallo "PHP $VERSION_PHP; hace falta $PHP_MINIMO o superior"
FALTAN=""
for e in $EXTENSIONES; do
    php -r "exit(extension_loaded('$e') ? 0 : 1);" || FALTAN="$FALTAN $e"
done
[ -z "$FALTAN" ] || fallo "faltan extensiones de PHP:$FALTAN (paquete php-xml)"

# 3. Integridad del paquete, extracción y verificación de lo extraído
[ -f "$PAQUETE" ] || fallo "no existe $PAQUETE"
(cd "$ASSETS" && sha256sum --quiet --strict -c SHA256SUMS >/dev/null 2>&1) \
    || fallo "herramientas.tar.gz no coincide con assets/phpcs/SHA256SUMS"
HASH="$(cut -c1-12 "$ASSETS/SHA256SUMS")"
HERR="${AUTOVAL_TMP:-${TMPDIR:-/tmp}}/autoval-phpcs-$HASH"

verificar_extraido() {
    [ -f "$HERR/SHA256SUMS" ] || return 1
    (cd "$HERR" && sha256sum --quiet --strict -c SHA256SUMS >/dev/null 2>&1) || return 1
    local esperados presentes
    esperados="$(wc -l < "$HERR/SHA256SUMS")"
    presentes="$(cd "$HERR" && find . -type f ! -name SHA256SUMS ! -name .verificado | wc -l)"
    [ "$esperados" -eq "$presentes" ]
}

if ! { [ -f "$HERR/.verificado" ] && verificar_extraido; }; then
    rm -rf -- "$HERR"
    mkdir -p -- "$HERR" || fallo "no se puede crear $HERR"
    tar -xzf "$PAQUETE" -C "$HERR" || fallo "no se puede descomprimir herramientas.tar.gz"
    verificar_extraido || fallo "lo extraído en $HERR no coincide con su SHA256SUMS"
    : > "$HERR/.verificado"
fi

# 4. phpcs y estándares
RUTAS="$(find "$HERR/standards" -mindepth 1 -maxdepth 1 -type d | LC_ALL=C sort | paste -sd, -)"
VERSION_PHPCS="$(php "$HERR/phpcs.phar" --version 2>/dev/null | sed -n 's/^PHP_CodeSniffer version \([^ ]*\).*/\1/p')"
[ -n "$VERSION_PHPCS" ] || fallo "phpcs.phar no arranca con PHP $VERSION_PHP"
INSTALADOS="$(php "$HERR/phpcs.phar" --runtime-set installed_paths "$RUTAS" -i 2>/dev/null)"
for s in WordPress PHPCompatibilityWP PHPCSUtils; do
    echo "$INSTALADOS" | grep -qw "$s" || fallo "phpcs no encuentra el estándar $s"
done

version_de() {  # versión declarada en VERSIONES.md para una herramienta
    sed -n "s/^| $1 [^|]*| \([^ |]*\) .*/\1/p" "$ASSETS/VERSIONES.md" | head -1
}
echo "LISTO"
echo "PHP $VERSION_PHP · PHP_CodeSniffer $VERSION_PHPCS · WPCS $(version_de 'WordPress Coding Standards') · PHPCSUtils $(version_de PHPCSUtils) · PHPCSExtra $(version_de PHPCSExtra) · PHPCompatibility $(version_de PHPCompatibility) · PHPCompatibilityWP $(version_de PHPCompatibilityWP) · PHPCompatibilityParagonie $(version_de PHPCompatibilityParagonie)"
