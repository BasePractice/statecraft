#!/usr/bin/env bash
# Сборка практических работ. OUT_DIR задаёт каталог для PDF.
work_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
OUT_DIR="${OUT_DIR:-$work_dir/out}"
. "$work_dir/../lectures/scripts/lib.sh"

command -v "$TYPST_BIN" >/dev/null 2>&1 || die "typst не найден"
typst_args "$work_dir/.."

if [ "$#" -eq 0 ]; then
  set -- "$work_dir"/[0-9][0-9]-*/main.typ
else
  work="$work_dir/$1/main.typ"
  [ "$#" -eq 1 ] && [ -f "$work" ] || die "Укажите каталог одной работы, например 01-simintech"
  set -- "$work"
fi

mkdir -p "$OUT_DIR"
for source in "$@"; do
  work="$(basename -- "$(dirname -- "$source")")"
  "$TYPST_BIN" compile "${TYPST_ARGS[@]}" "$source" "$OUT_DIR/$work.pdf"
  ok "$work.pdf"
done
