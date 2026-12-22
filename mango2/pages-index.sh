#!/bin/sh
# Writes index.html of the package feed on GitHub Pages (branch gh-pages): the start page of
# https://aimutant.github.io/openwrt-mango2/. The branch has .nojekyll, so a Markdown page would
# not be turned into HTML and the address would answer 404.
# usage: mango2/pages-index.sh DIR   (a checkout of gh-pages)
set -eu
d=${1:?usage: pages-index.sh DIR}
rm -f "$d/index.md"
{
	cat <<'H'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>openwrt-mango2 package feed</title>
<style>body{font-family:system-ui,sans-serif;max-width:46rem;margin:2rem auto;padding:0 1rem;line-height:1.5}code{background:#f2f2f2;padding:.1rem .3rem}</style>
</head>
<body>
<h1>openwrt-mango2 package feed</h1>
<p>The packages of <a href="https://github.com/AIMutant/openwrt-mango2">openwrt-mango2</a>, OpenWrt for the GL.iNet GL-MG1300 (Mango 2), and its patched WLAN drivers, one feed per release. Kernel modules come from OpenWrt's own feed (up to v25.12.6-mango2.1-rc2 they were here too). The images are in the <a href="https://github.com/AIMutant/openwrt-mango2/releases">releases</a>.</p>
<h2>Feeds</h2>
<ul>
H
	for f in "$d"/v*/packages.adb; do
		[ -f "$f" ] || continue
		t=${f%/packages.adb}; echo "${t##*/}"
	done | sed "s/-rc/~rc/" | sort -rV | sed "s/~rc/-rc/" | while read -r t; do
		printf '<li><a href="%s/packages.adb"><code>%s</code></a></li>\n' "$t" "$t"
	done
	cat <<'H'
</ul>
<p>Signing key: <a href="openwrt-mango2-apk.pem"><code>openwrt-mango2-apk.pem</code></a></p>
</body>
</html>
H
} > "$d/index.html"
