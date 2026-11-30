# Source this file before running Flutter directly on Linux:
#   source tool/local-env.sh
# No persistent shell files are modified. An explicit OCR root takes priority.
manticora_ocr_prefix="${MANTICORA_OCR_ROOT:-$HOME/.local/manticora-ocr}"
if [ -x "$manticora_ocr_prefix/usr/bin/tesseract" ] &&
   { [ -n "${MANTICORA_OCR_ROOT:-}" ] || ! command -v tesseract >/dev/null 2>&1; }; then
  case ":$PATH:" in
    *":$manticora_ocr_prefix/usr/bin:"*) ;;
    *) export PATH="$manticora_ocr_prefix/usr/bin:$PATH" ;;
  esac
  case ":${LD_LIBRARY_PATH:-}:" in
    *":$manticora_ocr_prefix/usr/lib:"*) ;;
    *) export LD_LIBRARY_PATH="$manticora_ocr_prefix/usr/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
  esac
  export TESSDATA_PREFIX="$manticora_ocr_prefix/usr/share/tessdata"
fi
unset manticora_ocr_prefix
