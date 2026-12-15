# Herramientas de análisis incluidas

Descargadas el 03/10/2026 desde GitHub (clon de la etiqueta o asset de la versión publicada). De cada estándar se guardan solo las carpetas de sniffs, `LICENSE` y `composer.json`, sin pruebas.

Todo va en un solo archivo, `herramientas.tar.gz`, porque la subida de skills limita el número de ficheros (sueltas eran 573). Dentro lleva `phpcs.phar`, `LICENSE-phpcs.txt`, `standards/` y su propio `SHA256SUMS` de cada archivo. El `SHA256SUMS` de esta carpeta cubre el `.tar.gz`. `scripts/preparar_wp.sh` verifica los dos: el del paquete antes de descomprimir y el interno después. El `.tar.gz` es reproducible: con los mismos archivos da el mismo hash.

| Herramienta | Versión | Origen | Commit o SHA-256 | Licencia |
|---|---|---|---|---|
| PHP_CodeSniffer (`phpcs.phar`) | 3.13.6 | github.com/PHPCSStandards/PHP_CodeSniffer, asset de la versión | `aed4148cee26285a73e694a98d4675b84f81ef86b2581f811d3c402c0d3d7d23` | BSD-3 (`LICENSE-phpcs.txt`) |
| WordPress Coding Standards | 3.4.1 | github.com/WordPress/WordPress-Coding-Standards | `ec2ff942335f33683a5957a85d138753876a05cf` | MIT |
| PHPCSUtils | 1.2.3 | github.com/PHPCSStandards/PHPCSUtils | `5f35d9408c54d7b529501f3c688b6eae562aea1f` | LGPL-3.0 |
| PHPCSExtra | 1.5.1 | github.com/PHPCSStandards/PHPCSExtra | `39467533fdb742446d68c1d10ac33d625ee0311c` | LGPL-3.0 |
| PHPCompatibility | 10.0.0-alpha2 | github.com/PHPCompatibility/PHPCompatibility | `e0f0e5a3dc819a4a0f8d679a0f2453d941976e18` | LGPL-3.0 |
| PHPCompatibilityWP | 3.0.0-alpha2 | github.com/PHPCompatibility/PHPCompatibilityWP | `bd53f24e7528422ac51d64dc8d53e8d4c4a877b3` | LGPL-3.0 |
| PHPCompatibilityParagonie | 2.0.0-alpha2 | github.com/PHPCompatibility/PHPCompatibilityParagonie | `7a979711c87d8202b52f56c56bd719d09d8ed7f5` | LGPL-3.0 |

## Por qué phpcs 3 y PHPCompatibility 10 alpha

- **phpcs 3.13.6, no 4.x:** WPCS 3.4.1 exige `^3.13.5`.
- **PHPCompatibility 10.0.0-alpha2, no 9.3.5:** la 9.3.5 (2019) no conoce PHP 8. Con `testVersion` 7.4 no detecta `match`, los tipos unión ni `assert()` con cadena, que rompen un plugin en PHP 7.4 o en PHP 8. La 10 alpha2 sí los detecta. En un plugin de referencia encuentra además `fputcsv()` sin `$escape`, obsoleto desde PHP 8.4. Es una versión previa: cuando salga la 10.0.0 estable, se cambia por el procedimiento de actualización.

## Actualización

Solo a propósito: versión nueva publicada, phpcs que falla con una versión nueva de PHP o cambio del `testVersion`.

1. Descomprimir `herramientas.tar.gz` en una carpeta de trabajo y sustituir allí las versiones nuevas, con la misma poda.
2. En esa carpeta, regenerar el `SHA256SUMS` interno y volver a empaquetar:
   ```bash
   find . -type f ! -name SHA256SUMS -printf '%P\n' | LC_ALL=C sort | xargs -d '\n' sha256sum > SHA256SUMS
   tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - phpcs.phar LICENSE-phpcs.txt standards SHA256SUMS | gzip -n -9 > <skill>/assets/phpcs/herramientas.tar.gz
   cd <skill>/assets/phpcs && sha256sum herramientas.tar.gz > SHA256SUMS
   ```
3. Repetir el barrido sobre la línea base de referencia y comparar.
4. Actualizar esta tabla y publicar una versión nueva de la skill.
