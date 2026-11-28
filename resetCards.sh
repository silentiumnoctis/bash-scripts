#!/bin/bash
# ============================================================
#   AirStrike Reset — Managed Mode Restore
#   Developed by Muhammad Shahzad
#   wlan0 (Intel) + wlan1 (Alfa) → back to managed mode
# ============================================================

RED='\033[0;31m'; BRED='\033[1;31m'; BGREEN='\033[1;32m'
YELLOW='\033[1;33m'; CYAN='\033[0;36m'; WHITE='\033[1;37m'
DIM='\033[2m'; NC='\033[0m'

ok()  { echo -e "  ${BGREEN}[✔]${NC} $1"; }
err() { echo -e "  ${BRED}[✗]${NC} $1"; }
inf() { echo -e "  ${CYAN}[*]${NC} $1"; }
div() { echo -e "${RED}  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; }

[[ $EUID -ne 0 ]] && err "Root chahiye! sudo ./resetCards.sh" && exit 1

clear
echo -e "${BRED}"
echo "    ██████╗ ███████╗███████╗███████╗████████╗"
echo "    ██╔══██╗██╔════╝██╔════╝██╔════╝╚══██╔══╝"
echo "    ██████╔╝█████╗  ███████╗█████╗     ██║   "
echo "    ██╔══██╗██╔══╝  ╚════██║██╔══╝     ██║   "
echo "    ██║  ██║███████╗███████║███████╗   ██║   "
echo "    ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝   ╚═╝   "
echo -e "${NC}"
echo -e "${RED}  ╔══════════════════════════════════════════════╗${NC}"
echo -e "${RED}  ║${YELLOW}      AirStrike — Cards Reset Utility        ${RED}║${NC}"
echo -e "${RED}  ║${WHITE}        wlan0 + wlan1 → Managed Mode         ${RED}║${NC}"
echo -e "${RED}  ║${DIM}       Developed by Muhammad Shahzad          ${RED}║${NC}"
echo -e "${RED}  ╚══════════════════════════════════════════════╝${NC}"
echo ""
div

# ── Step 1: Sab related processes kill ───────────────────────
inf "AirStrike processes band kar raha hoon..."
pkill -f "server.py"    2>/dev/null
pkill -f "as_server.py" 2>/dev/null
killall aireplay-ng mdk4 hostapd dnsmasq 2>/dev/null
fuser -k 80/tcp 443/tcp 2>/dev/null
sleep 0.5
ok "Processes cleared"

# ── Step 2: iptables + ip_forward reset ──────────────────────
inf "iptables flush + IP forward off..."
iptables -t nat -F 2>/dev/null
iptables -t nat -X 2>/dev/null
iptables -F FORWARD   2>/dev/null
iptables -P FORWARD ACCEPT 2>/dev/null
echo 0 > /proc/sys/net/ipv4/ip_forward
ok "iptables clean, ip_forward=0"

# ── Step 3: Monitor interfaces stop ──────────────────────────
inf "Monitor mode interfaces detect + stop kar raha hoon..."
for mon in wlan0mon wlan1mon wlan2mon; do
    if iw dev "$mon" info &>/dev/null; then
        airmon-ng stop "$mon" &>/dev/null
        sleep 1
        ok "$mon → stopped"
    fi
done

# ── Step 4: wlan0 reset to managed ───────────────────────────
inf "wlan0 (Intel) → managed mode..."
ip link set wlan0 down    2>/dev/null
ip addr flush dev wlan0   2>/dev/null
iw dev wlan0 set type managed 2>/dev/null
ip link set wlan0 up      2>/dev/null
sleep 0.5
if iw dev wlan0 info &>/dev/null; then
    MODE0=$(iw dev wlan0 info | awk '/type/{print $2}')
    ok "wlan0 → ${MODE0}"
else
    err "wlan0 nahi mila — USB/driver check karo"
fi

# ── Step 5: wlan1 reset to managed ───────────────────────────
inf "wlan1 (Alfa) → managed mode..."
ip link set wlan1 down    2>/dev/null
ip addr flush dev wlan1   2>/dev/null
iw dev wlan1 set type managed 2>/dev/null
ip link set wlan1 up      2>/dev/null
sleep 0.5
if iw dev wlan1 info &>/dev/null; then
    MODE1=$(iw dev wlan1 info | awk '/type/{print $2}')
    ok "wlan1 → ${MODE1}"
else
    err "wlan1 nahi mila — USB lagao"
fi

# ── Step 6: Temp files clean ─────────────────────────────────
inf "Temp files remove kar raha hoon..."
rm -rf /tmp/airstrike_portal /tmp/as_*.conf /tmp/as_scan* /tmp/as_portal.log 2>/dev/null
ok "Temp files removed"

# ── Step 7: NetworkManager restart ───────────────────────────
inf "NetworkManager restart kar raha hoon..."
systemctl start NetworkManager 2>/dev/null
sleep 2
if systemctl is-active NetworkManager &>/dev/null; then
    ok "NetworkManager → active"
else
    err "NetworkManager start nahi hua — manually check karo"
fi

# ── Final Status ──────────────────────────────────────────────
div
echo ""
echo -e "  ${BGREEN}╔══════════════════════════════════════════════╗${NC}"
echo -e "  ${BGREEN}║            RESET COMPLETE ✔                 ║${NC}"
echo -e "  ${BGREEN}╠══════════════════════════════════════════════╣${NC}"

MODE0=$(iw dev wlan0 info 2>/dev/null | awk '/type/{print $2}')
MODE1=$(iw dev wlan1 info 2>/dev/null | awk '/type/{print $2}')
[[ -z "$MODE0" ]] && MODE0="NOT FOUND"
[[ -z "$MODE1" ]] && MODE1="NOT FOUND"

printf "  ${BGREEN}║${NC}  wlan0 (Intel AX200) : ${YELLOW}%-22s${BGREEN}║${NC}\n" "$MODE0"
printf "  ${BGREEN}║${NC}  wlan1 (Alfa RT3070)  : ${YELLOW}%-22s${BGREEN}║${NC}\n" "$MODE1"
echo -e "  ${BGREEN}╠══════════════════════════════════════════════╣${NC}"
printf "  ${BGREEN}║${NC}  NetworkManager       : ${YELLOW}%-22s${BGREEN}║${NC}\n" "$(systemctl is-active NetworkManager)"
echo -e "  ${BGREEN}╚══════════════════════════════════════════════╝${NC}"
echo ""
