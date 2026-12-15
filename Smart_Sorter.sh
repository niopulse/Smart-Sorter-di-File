#!/bin/bash
# Smart Sorter: organizza i file di una cartella in sottocartelle
# in base alla loro estensione (es. foto.jpg -> jpg/foto.jpg).
#
# Uso:
#   ./Smart_Sorter.sh [cartella]           anteprima, non sposta nulla
#   ./Smart_Sorter.sh --apply [cartella]   sposta davvero i file
#
# Senza argomenti lavora sulla cartella corrente, in anteprima.

set -u
shopt -s nullglob

apply=0
cartella="."

for arg in "$@"; do
    case "$arg" in
        --apply) apply=1 ;;
        -h|--help)
            echo "Uso: $0 [--apply] [cartella]"
            echo "Senza --apply mostra solo l'anteprima degli spostamenti."
            exit 0
            ;;
        *) cartella="$arg" ;;
    esac
done

if [ ! -d "$cartella" ]; then
    echo "[Errore] Cartella non trovata: $cartella" >&2
    exit 1
fi

spostati=0

for file in "$cartella"/*; do
    # Salta cartelle e file senza estensione.
    [ -f "$file" ] || continue
    nome="$(basename "$file")"
    case "$nome" in
        *.*) estensione="${nome##*.}" ;;
        *) continue ;;
    esac
    # Estensione in minuscolo, così JPG e jpg finiscono insieme.
    estensione="$(printf '%s' "$estensione" | tr '[:upper:]' '[:lower:]')"

    destinazione="$cartella/$estensione/$nome"
    # Se esiste già un file con lo stesso nome, aggiunge un suffisso.
    if [ -e "$destinazione" ]; then
        destinazione="$cartella/$estensione/${nome%.*}_$(date +%s).$estensione"
    fi

    if [ "$apply" -eq 1 ]; then
        mkdir -p "$cartella/$estensione"
        mv -- "$file" "$destinazione"
        echo "Spostato: $nome -> $estensione/"
    else
        echo "[Anteprima] $nome -> $estensione/"
    fi
    spostati=$((spostati + 1))
done

if [ "$spostati" -eq 0 ]; then
    echo "Nessun file da organizzare in: $cartella"
elif [ "$apply" -eq 0 ]; then
    echo ""
    echo "Anteprima di $spostati file: nessuno spostamento effettuato."
    echo "Per applicare: $0 --apply \"$cartella\""
else
    echo ""
    echo "Fatto: $spostati file organizzati."
fi
