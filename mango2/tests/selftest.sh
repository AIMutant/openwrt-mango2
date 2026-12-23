#!/bin/sh
# Tests for package/mango2/mango2-tools/files/usr/sbin/mg1300-selftest. The development machine is not a router,
# so the real checks fail; what is tested is that the script reports that cleanly.
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
S=$ROOT/package/mango2/mango2-tools/files/usr/sbin/mg1300-selftest
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
FAIL=0
ok()   { echo "ok   $1"; }
fail() { echo "FAIL $1"; FAIL=1; }

out=$(MG1300_SYSINFO=$T/none sh "$S" --offline 2>&1); rc=$?
[ $rc -eq 1 ] && ok "not a router: exit 1" || fail "not a router: exit $rc"
echo "$out" | grep -q '^FAIL  board is' && ok "wrong board is reported" || fail "wrong board is reported"
echo "$out" | grep -q '^summary: pass=[0-9]* warn=[0-9]* fail=[0-9]*$' && ok "summary line" || fail "summary line"
echo "$out" | grep -q 'uplink checks skipped' && ok "--offline skips uplink checks" || fail "--offline skips uplink checks"

echo glinet,gl-mg1300 > "$T/board"
out=$(MG1300_SYSINFO=$T/board sh "$S" --offline 2>&1)
echo "$out" | grep -q '^ok    board: glinet,gl-mg1300' && ok "right board is accepted" || fail "right board is accepted"

# every FAIL line counts: the number in the summary matches the number of FAIL lines
n=$(echo "$out" | grep -c '^FAIL')
echo "$out" | grep -q "fail=$n\$" && ok "summary counts failures" || fail "summary counts failures"

# a stub 'ping' that answers, offline off: the ping check passes
mkdir "$T/bin"; printf '#!/bin/sh\nexit 0\n' > "$T/bin/ping"; chmod +x "$T/bin/ping"
out=$(PATH=$T/bin:$PATH MG1300_SYSINFO=$T/board sh "$S" 2>&1)
echo "$out" | grep -q '^ok    ping ' && ok "ping check passes with a stub" || fail "ping check passes with a stub"

# checks of an image built on this one (selftest.d)
mkdir "$T/d"; printf 'ok "extra check ran"\nwarn "extra warning"\n' > "$T/d/50-extra.sh"
out=$(MG1300_SELFTEST_D=$T/d MG1300_SYSINFO=$T/board sh "$S" --offline 2>&1)
echo "$out" | grep -q '^ok    extra check ran' && ok "selftest.d: checks run" || fail "selftest.d: checks run"
echo "$out" | grep -q '^WARN  extra warning' && ok "selftest.d: warnings count" || fail "selftest.d: warnings count"

# free RAM: OpenWrt keeps 16 MB back for the Wi-Fi drivers, a full TravelWrt leaves about 25 MB
grep -q '"$mem_kb" -ge 16384' "$S" && ok "free RAM warns below 16 MB available" || fail "free RAM warns below 16 MB available"

# crash log: ready, with a log of an earlier crash, and missing
mkdir "$T/pstore"; echo ramoops > "$T/backend"; echo "(null)" > "$T/nobackend"; echo "pstore $T/pstore pstore rw 0 0" > "$T/mounts"
crash() { MG1300_PSTORE=$T/pstore MG1300_PSTORE_BACKEND=$1 MG1300_MOUNTS=$T/mounts MG1300_SYSINFO=$T/board sh "$S" --offline 2>&1; }
out=$(crash "$T/backend")
echo "$out" | grep -q '^ok    crash log ready' && ! echo "$out" | grep -q 'crashed before' && ok "crash log: ready, no crash" || fail "crash log: ready, no crash"
touch "$T/pstore/dmesg-ramoops-0"
crash "$T/backend" | grep -q '^info  the kernel crashed before: 1 log' && ok "crash log: earlier crash shown" || fail "crash log: earlier crash shown"
crash "$T/none" | grep -q '^WARN  no crash log' && ok "crash log: missing is a warning" || fail "crash log: missing is a warning"
crash "$T/nobackend" | grep -q '^WARN  no crash log' && ok "crash log: ramoops without memory is a warning" || fail "crash log: ramoops without memory is a warning"

# DHCP: a configuration with the LAN's range and a server on port 67, stubs for uci and netstat
mkdir "$T/conf" "$T/dhcp"
printf '#!/bin/sh\ncase $3 in dhcp.lan.ignore) echo "$LAN_IGNORE";; dhcp.lan.networkid) echo "$NETID";; dhcp.odhcpd.maindhcp) echo "$MAINDHCP";; esac\n' > "$T/dhcp/uci"
printf '#!/bin/sh\n[ -z "$NOPORT" ] && echo "udp 0 0 0.0.0.0:67 0.0.0.0:*"\n' > "$T/dhcp/netstat"
chmod +x "$T/dhcp/uci" "$T/dhcp/netstat"
echo 'dhcp-range=set:lan,192.0.2.100,192.0.2.249,255.255.255.0,12h' > "$T/conf/dnsmasq.conf.cfg01"
dhcp() { env PATH="$T/dhcp:$PATH" MG1300_DNSMASQ_CONF="$T/conf" MG1300_SYSINFO="$T/board" "$@" sh "$S" --offline 2>&1; }
dhcp | grep -q '^ok    DHCP server' && ok "DHCP: range and port" || fail "DHCP: range and port"
dhcp NOPORT=1 | grep -q '^FAIL  no DHCP' && ok "DHCP: nobody on port 67 fails" || fail "DHCP: nobody on port 67 fails"
dhcp LAN_IGNORE=1 | grep -q '^info  DHCP server on the LAN is switched off' && ok "DHCP: switched off is no failure" || fail "DHCP: switched off is no failure"
dhcp LAN_IGNORE=true | grep -q '^info  DHCP server on the LAN is switched off' && ok "DHCP: ignore=true is off too" || fail "DHCP: ignore=true is off too"
dhcp MAINDHCP=1 | grep -q '^ok    DHCP server' && ok "DHCP: odhcpd on port 67" || fail "DHCP: odhcpd on port 67"
dhcp MAINDHCP=1 NOPORT=1 | grep -q '^FAIL  no DHCP' && ok "DHCP: odhcpd without port 67 fails" || fail "DHCP: odhcpd without port 67 fails"
echo 'dhcp-range=tag:x,set:home,192.0.2.100,192.0.2.249,255.255.255.0,12h' > "$T/conf/dnsmasq.conf.cfg01"
dhcp NETID=home | grep -q '^ok    DHCP server' && ok "DHCP: tag and networkid" || fail "DHCP: tag and networkid"
echo 'dhcp-range=set:lan,::,constructor:br-lan,ra-only' > "$T/conf/dnsmasq.conf.cfg01"
dhcp | grep -q '^FAIL  no DHCP' && ok "DHCP: an IPv6 range alone fails" || fail "DHCP: an IPv6 range alone fails"
echo 'dhcp-range=set:guest,192.0.2.100,192.0.2.199,255.255.255.0,2h' > "$T/conf/dnsmasq.conf.cfg01"
dhcp | grep -q '^FAIL  no DHCP' && ok "DHCP: no range for the LAN fails" || fail "DHCP: no range for the LAN fails"

exit $FAIL
