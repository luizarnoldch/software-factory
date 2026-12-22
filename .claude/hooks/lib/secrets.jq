# Detección de credenciales por formato. Solo patrones con prefijo reconocible:
# los genéricos ("password=...") dan demasiados falsos positivos.
def secret_regex:
  [ "AKIA[0-9A-Z]{16}",
    "gh[pousr]_[A-Za-z0-9]{36,}",
    "github_pat_[A-Za-z0-9_]{50,}",
    "glpat-[A-Za-z0-9_-]{20,}",
    "sk-[A-Za-z0-9_-]{32,}",
    "(?:sk|rk)_live_[A-Za-z0-9]{20,}",
    "xox[abeprs]-[A-Za-z0-9-]{10,}",
    "AIza[0-9A-Za-z_-]{35}",
    "eyJ[A-Za-z0-9_-]{10,}\\.eyJ[A-Za-z0-9_-]{10,}\\.[A-Za-z0-9_-]{10,}",
    "-----BEGIN [A-Z ]*PRIVATE KEY-----"
  ] | join("|");

def has_secret: [.. | strings | select(test(secret_regex))] | length > 0;

def redact: walk(if type == "string" then gsub(secret_regex; "[REDACTADO]") else . end);
