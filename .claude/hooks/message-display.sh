#!/usr/bin/env bash
# MessageDisplay · por cada bloque de texto que se pinta en pantalla.
# Tapa credenciales al mostrarlas (útil al compartir pantalla). No cambia el transcript.
# Se ejecuta mientras el texto aparece: un solo jq, sin cargar common.sh ni registrar.
exec jq -c -L "${BASH_SOURCE[0]%/*}/lib" 'include "secrets";
  (.delta // "") as $text | ($text | redact) as $safe
  | if $safe == $text then empty
    else {hookSpecificOutput: {hookEventName: "MessageDisplay", displayContent: $safe}} end'
