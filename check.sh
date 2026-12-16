#!/bin/sh
# hackmyip check: is my IP clean? Network type, blocklists and a CGNAT hint for your own connection.
#
#   Run it:        curl -fsSL https://hackmyip.com/check | sh
#   Read it first: curl -fsSL https://hackmyip.com/check.sh   (or open https://hackmyip.com/check)
#   Source (MIT):  https://github.com/0xvibly/hackmyip-check
#
# What it does: one HTTPS request to hackmyip.com/api/purity (your public IP is the only thing it learns),
# a 4-hop traceroute when traceroute is installed (CGNAT hint), then it prints a box and a report link.
# No root, nothing installed, nothing written to disk. The report keeps a masked IP for 30 days.
BASE="https://hackmyip.com"

if ! command -v curl >/dev/null 2>&1; then
  echo "hackmyip check needs curl." >&2
  exit 1
fi

DATA=$(curl -fsS --proto '=https' --tlsv1.2 --max-time 25 -A "hackmyip-check/1.0" "$BASE/api/purity?format=sh&report=1") || {
  echo "Could not reach $BASE over HTTPS (offline, or a proxy blocks it)." >&2
  exit 1
}

val() { printf '%s\n' "$DATA" | sed -n "s/^$1=//p" | head -n 1; }
IP=$(val ip)
ASN=$(val asn)
ASNAME=$(val as_name)
NET=$(val network_type)
PURITY=$(val purity)
BLOCK=$(val blacklist)
CGNAT=$(val cgnat)
REPORT=$(val report)

# CGNAT hint: a hop in 100.64.0.0/10 (shared address space, RFC 6598) right after your router.
case "$IP" in
  *:*) ;;
  *)
    if command -v traceroute >/dev/null 2>&1; then
      HOP=$(traceroute -n -q 1 -w 1 -m 4 1.1.1.1 2>/dev/null | awk 'NR > 1 && $2 ~ /^100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\./ { print $2; exit }')
      if [ -n "$HOP" ]; then CGNAT="Yes: hop $HOP is in 100.64.0.0/10 (shared address)"; fi
    fi
    ;;
esac

border() { echo "+---------------------------------------------------------+"; }
# One row per 43 characters: long values wrap onto the next line (fold is POSIX).
row() {
  label="$1"
  printf '%s\n' "$2" | fold -s -w 43 | while IFS= read -r part; do
    printf '| %-11s %-43.43s |\n' "$label" "$part"
    label=""
  done
}

border
printf '| %-55s |\n' "hackmyip.com check"
border
row "IP" "$IP"
row "ASN" "$ASN $ASNAME"
row "Network" "$NET"
row "Purity" "$PURITY"
row "Blocklists" "$BLOCK"
row "CGNAT" "$CGNAT"
border
if [ -n "$REPORT" ]; then
  echo "Report (30 days): https://hackmyip.com/r/$REPORT"
fi
echo "How each line is made: https://hackmyip.com/ip-purity#how"
