
#!/bin/bash
# ============================================================
#  ANON505 OSINT SUITE — 50 MENU (Single-file)
#  Tema: Dark Hacker (Ungu / Magenta / Cyan)
#  Legal & Aman: monitoring, lookup, validators, API-ready helpers
#  Simpan sebagai: ANON505_OSINT_50.sh
# ============================================================

set -u
APP="ANON505 OSINT SUITE"
VER="2025.1 - Dark Hacker"

# ---------- WARNA (Dark Hacker Theme: Magenta / Cyan / White) ----------
MAG="\033[1;35m"
CYN="\033[1;36m"
WHT="\033[1;97m"
GRN="\033[1;32m"
YEL="\033[1;33m"
RST="\033[0m"
ERR="\033[1;31m"

# ---------- BANNER NEON FUTURISTIC (MAGENTA) ----------
echo -e "${MAG}"
cat <<'EOF'
╔══════════════════════════════════════════════════════════════╗
║    ███╗   ██╗███████╗ ██████╗ ███╗   ███╗ ██████╗  ██████╗   ║
║    ████╗  ██║██╔════╝██╔═══██╗████╗ ████║██╔═══██╗██╔═══██╗  ║
║    ██╔██╗ ██║█████╗  ██║   ██║██╔████╔██║██║   ██║██║   ██║  ║
║    ██║╚██╗██║██╔══╝  ██║   ██║██║╚██╔╝██║██║   ██║██║   ██║  ║
║    ██║ ╚████║███████╗╚██████╔╝██║ ╚═╝ ██║╚██████╔╝╚██████╔╝  ║
║    ╚═╝  ╚═══╝╚══════╝ ╚═════╝ ╚═╝     ╚═╝ ╚═════╝  ╚═════╝   ║
╠══════════════════════════════════════════════════════════════╣
║                    ANON505 • OSINT SUITE 2025                ║
╚══════════════════════════════════════════════════════════════╝
EOF
echo -e "${RST}"
echo -e "${CYN}Versi: ${VER} — Tema: Dark Hacker (Magenta/Cyan)${RST}"
echo

# ---------- REQUIREMENTS CHECK (informative only) ----------
_require(){
  local miss=0
  for cmd in "$@"; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
      echo -e "${YEL}[!] Perintah '$cmd' tidak ditemukan. Anda bisa pasang: pkg install $cmd${RST}"
      miss=1
    fi
  done
  return $miss
}
_require curl jq dig whois exiftool openssl traceroute nmap zbarimg 2>/dev/null || true

# ---------- UTIL ----------
loading(){ local msg="${1:-Tunggu}"; echo -ne "${CYN}${msg}${RST}"; for i in {1..8}; do echo -n "."; sleep 0.08; done; echo; }
pause(){ read -rp $'\nTekan Enter untuk kembali ke menu...' _; }
sep(){ echo -e "${MAG}────────────────────────────────────────────────────${RST}"; }
safe_resolve(){
  target="$1"
  ip=$(getent hosts "$target" 2>/dev/null | awk '{print $1}' | head -n1)
  if [ -z "$ip" ]; then ip=$(dig +short "$target" | head -n1 2>/dev/null); fi
  echo "$ip"
}

# ---------- MENU FUNCTIONS (1..50) ----------
# 1) IP Lookup
m1_ip_lookup(){
  clear; echo -e "${MAG}== IP Lookup ==${RST}"
  read -rp "Masukkan host atau IP: " t
  loading "Mencari"
  ip=$(safe_resolve "$t")
  echo
  echo -e "${CYN}Hasil IP Lookup:${RST}"
  echo "Target     : $t"
  echo "IP         : ${ip:-(tidak ditemukan)}"
  if [ -n "$ip" ]; then
    echo
    echo "Geo (ipapi.co):"
    curl -s "https://ipapi.co/${ip}/json/" | jq -r '.ip, .city, .region, .country_name, .org' 2>/dev/null \
      | awk 'NR==1{print "  IP: "$0} NR==2{print "  Kota: "$0} NR==3{print "  Provinsi: "$0} NR==4{print "  Negara: "$0} NR==5{print "  Org: "$0}'
  fi
  sep; pause
}

# 2) Username OSINT (quick footprint)
m2_username_osint(){
  clear; echo -e "${MAG}== Username OSINT ==${RST}"
  read -rp "Masukkan username (tanpa @): " u
  loading "Menyusun tautan"
  echo
  echo -e "${CYN}Tautan cepat (cek manual):${RST}"
  printf "  - Instagram: https://instagram.com/%s\n  - X/Twitter: https://x.com/%s\n  - TikTok: https://tiktok.com/@%s\n  - GitHub: https://github.com/%s\n  - Reddit: https://reddit.com/user/%s\n" "$u" "$u" "$u" "$u" "$u"
  sep; pause
}

# 3) Email OSINT (reference)
m3_email_osint(){
  clear; echo -e "${MAG}== Email OSINT ==${RST}"
  read -rp "Masukkan email: " e
  loading "Referensi"
  echo
  echo -e "${CYN}Cek manual di layanan:${RST}"
  echo " - HaveIBeenPwned : https://haveibeenpwned.com/account/${e}"
  echo " - DeHashed / Intelligence services (butuh akun)"
  sep; pause
}

# 4) Phone Check (format, basic)
m4_phone_check(){
  clear; echo -e "${MAG}== Phone Check ==${RST}"
  read -rp "Masukkan nomor telepon (contoh 628...): " p
  loading "Validasi"
  clean=$(echo "$p" | sed 's/[^0-9]//g')
  echo
  echo -e "${CYN}Hasil:${RST}"
  echo "Nomor (bersih): $clean"
  echo "Panjang       : ${#clean}"
  echo "Referensi API : numverify.com (butuh API key)"
  sep; pause
}

# 5) NIK Check (validator legal)
m5_nik_check(){
  clear; echo -e "${MAG}== NIK Check (Legal) ==${RST}"
  read -rp "Masukkan NIK (16 digit): " nik
  loading "Memeriksa"
  if [[ ! "$nik" =~ ^[0-9]{16}$ ]]; then echo -e "${ERR}[!] NIK tidak valid${RST}"; sep; pause; return; fi
  kode=${nik:0:6}; dd=${nik:6:2}; mm=${nik:8:2}; yy=${nik:10:2}; seq=${nik:12:4}
  if ((10#$dd > 40)); then gender="Perempuan"; d=$((10#$dd - 40)); else gender="Laki-laki"; d=$((10#$dd)); fi
  if ((10#$yy <= 25)); then year="20${yy}"; else year="19${yy}"; fi
  tgl=$(printf "%02d-%02d-%s" "$d" "$mm" "$year")
  echo -e "${CYN}Hasil NIK:${RST}"
  echo " NIK         : $nik"
  echo " Kode Wilayah: $kode (mapping harus DB resmi)"
  echo " Jenis Kelamin: $gender"
  echo " Tanggal Lahir: $tgl"
  echo " Nomor Urut   : $seq"
  sep; pause
}

# 6) Subdomain Finder (crt.sh)
m6_subdomain(){
  clear; echo -e "${MAG}== Subdomain Finder (crt.sh) ==${RST}"
  read -rp "Masukkan domain (contoh: example.com): " d
  loading "Mencari subdomain via crt.sh"
  echo
  curl -s "https://crt.sh/?q=%25.${d}&output=json" 2>/dev/null | jq -r '.[].name_value' | sed 's/\*\.//g' | sort -u | sed 's/^/  - /'
  sep; pause
}

# 7) Metadata Extractor (exiftool)
m7_metadata(){
  clear; echo -e "${MAG}== Metadata Extractor ==${RST}"
  read -rp "Masukkan path file (gambar/pdf): " f
  loading "Extract"
  if command -v exiftool >/dev/null 2>&1; then
    exiftool "$f" 2>/dev/null || echo -e "${YEL}[!] Gagal membaca file${RST}"
  else
    echo -e "${YEL}[!] exiftool tidak terpasang. pkg install exiftool${RST}"
  fi
  sep; pause
}

# 8) DNS Lookup (dig)
m8_dns(){
  clear; echo -e "${MAG}== DNS Lookup ==${RST}"
  read -rp "Masukkan domain: " dom
  loading "Lookup"
  echo
  dig "$dom" ANY +noall +answer | sed 's/^/  /'
  sep; pause
}

# 9) DDoS SAFE Checker (light monitoring only)
m9_ddos_safe(){
  clear; echo -e "${MAG}== DDoS SAFE Checker (Light) ==${RST}"
  echo -e "${YEL}PERINGATAN: HANYA pemeriksaan ringan. JANGAN gunakan untuk menyerang pihak lain.${RST}"
  read -rp "Masukkan URL (harus milik Anda, sertakan https://): " url
  read -rp "Jumlah sampel request (default 5): " samp; samp=${samp:-5}
  loading "Memeriksa"
  host=$(echo "$url" | awk -F/ '{print $3}')
  echo; echo "[Ping 4x ke host]"; ping -c 4 "$host" 2>/dev/null | sed 's/^/  /'
  echo; echo "[Header HTTP]"; curl -I --max-time 8 -s "$url" | sed 's/^/  /'
  echo; echo "[${samp} request berurutan]"; succ=0; fail=0; total=0
  for i in $(seq 1 "$samp"); do
    out=$(curl -s -o /dev/null -w "%{http_code} %{time_total}" --max-time 8 "$url")
    code=$(echo "$out" | awk '{print $1}'); tt=$(echo "$out" | awk '{print $2}')
    total=$(awk -v a="$total" -v b="$tt" 'BEGIN{printf "%.3f", a+b}')
    if [[ "$code" =~ ^(2|3) ]]; then succ=$((succ+1)); echo "  #$i OK ($code) ${tt}s"; else fail=$((fail+1)); echo "  #$i GAGAL ($code) ${tt}s"; fi
  done
  avg=$(awk -v a="$total" -v n="$samp" 'BEGIN{if(n>0) printf "%.3f", a/n; else print "0"}')
  echo; echo "Ringkasan: sukses=$succ, gagal=$fail, rata2=${avg}s"
  sep; pause
}

# 10) Port Scanner (nmap) — meminta konfirmasi
m10_portscan(){
  clear; echo -e "${MAG}== Port Scanner (nmap) ==${RST}"
  read -rp "Masukkan host/IP target: " tgt
  echo -e "${YEL}Perhatian: Port scanning tanpa izin dapat ilegal. Pastikan Anda memiliki izin.${RST}"
  read -rp "Lanjutkan scan top ports dengan nmap? (y/N): " ok
  if [[ ! "$ok" =~ ^[Yy]$ ]]; then echo "Dibatalkan."; sep; pause; return; fi
  if ! command -v nmap >/dev/null 2>&1; then echo -e "${YEL}nmap tidak terpasang. pkg install nmap${RST}"; sep; pause; return; fi
  loading "Menjalankan nmap (top ports)"
  nmap -Pn --top-ports 100 "$tgt"
  sep; pause
}

# 11) About / Update
m11_about(){
  clear; echo -e "${MAG}== About / Update ==${RST}"
  echo -e "${CYN}${APP}${RST} — versi ${VER}"
  echo "File tunggal berisi 50 menu OSINT (legal)."
  echo "Auto-update tidak aktif. Untuk aktifkan, ubah variabel REPO_URL di script ini."
  sep; pause
}

# 12) Reverse DNS Lookup
m12_rev_dns(){
  clear; echo -e "${MAG}== Reverse DNS Lookup ==${RST}"
  read -rp "Masukkan IP: " ip
  loading "Reverse DNS"
  host "$ip" 2>/dev/null || echo "  (tidak ditemukan)"
  sep; pause
}

# 13) Reverse IP Lookup (shared hosting)
m13_rev_ip(){
  clear; echo -e "${MAG}== Reverse IP Lookup ==${RST}"
  read -rp "Masukkan IP atau domain: " t
  loading "Reverse IP"
  echo "Hasil (via api.hackertarget.com):"
  curl -s "https://api.hackertarget.com/reverseiplookup/?q=${t}" | sed 's/^/  /'
  sep; pause
}

# 14) SSL Certificate Info (openssl)
m14_ssl_info(){
  clear; echo -e "${MAG}== SSL Certificate Info ==${RST}"
  read -rp "Masukkan host (domain[:port]): " h
  loading "Ambil sertifikat"
  echo | openssl s_client -servername "$(echo "$h" | cut -d: -f1)" -connect "$h" 2>/dev/null | openssl x509 -noout -text | sed -n '1,120p'
  sep; pause
}

# 15) HTTP Header Analyzer
m15_http_header(){
  clear; echo -e "${MAG}== HTTP Header Analyzer ==${RST}"
  read -rp "Masukkan URL: " u
  loading "Ambil header"
  curl -I -s "$u" | sed 's/^/  /'
  sep; pause
}

# 16) Website Technology Detector (simple)
m16_tech_detect(){
  clear; echo -e "${MAG}== Website Technology Detector ==${RST}"
  read -rp "Masukkan URL (domain): " u
  loading "Deteksi teknologi (heuristik)"
  echo "Deteksi sederhana via header & fingerprint:"
  curl -s -I "$u" | sed -n '1,30p' | sed 's/^/  /'
  echo
  echo "Untuk hasil lebih lengkap, gunakan layanan builtwith.com atau whatwapp (manual)."
  sep; pause
}

# 17) Robots.txt & Sitemap Checker
m17_robots_sitemap(){
  clear; echo -e "${MAG}== Robots.txt & Sitemap Checker ==${RST}"
  read -rp "Masukkan domain (contoh example.com): " d
  loading "Ambil robots & sitemap"
  echo "robots.txt:"
  curl -s "https://${d}/robots.txt" | sed 's/^/  /'
  echo
  echo "Sitemap (jika ada):"
  curl -s "https://${d}/sitemap.xml" | sed 's/^/  /'
  sep; pause
}

# 18) Website Screenshot (API-ready)
m18_screenshot(){
  clear; echo -e "${MAG}== Website Screenshot (API-ready) ==${RST}"
  echo "Fitur screenshot memerlukan layanan pihak ketiga (API)."
  echo "Contoh layanan: screenshotapi.net, urlbox.io"
  read -rp "Masukkan URL: " u
  echo "Contoh: curl -o shot.png 'https://api.screenshotapi.net/screenshot?token=APIKEY&url=${u}'"
  sep; pause
}

# 19) URL Safety Check (Google Safe Browsing - API-ready)
m19_url_safety(){
  clear; echo -e "${MAG}== URL Safety Check (API-ready) ==${RST}"
  echo "Fitur memerlukan Google Safe Browsing API key."
  read -rp "Masukkan URL untuk cek (manual): " u
  echo "Contoh endpoint (butuh API key): https://safebrowsing.googleapis.com/v4/threatMatches:find?key=APIKEY"
  sep; pause
}

# 20) Redirect Tracer
m20_redirect_tracer(){
  clear; echo -e "${MAG}== Redirect Tracer ==${RST}"
  read -rp "Masukkan URL: " u
  loading "Melacak redirect"
  curl -s -I -L -w "%{url_effective}\n" -o /dev/null "$u"
  echo "Detail header (tautan):"
  curl -s -I -L "$u" | sed 's/^/  /'
  sep; pause
}

# 21) Traceroute Visualizer (text)
m21_traceroute(){
  clear; echo -e "${MAG}== Traceroute Visualizer ==${RST}"
  read -rp "Masukkan host/domain: " h
  loading "Traceroute"
  if command -v traceroute >/dev/null 2>&1; then traceroute -m 30 "$h" | sed 's/^/  /'; else echo -e "${YEL}traceroute tidak terpasang${RST}"; fi
  sep; pause
}

# 22) ASN Lookup
m22_asn(){
  clear; echo -e "${MAG}== ASN Lookup ==${RST}"
  read -rp "Masukkan IP: " ip
  loading "ASN lookup"
  curl -s "https://ipinfo.io/${ip}/json" | jq -r '.org, .asn, .region, .country' 2>/dev/null || curl -s "https://ipapi.co/${ip}/json/" | jq -r '.org, .asn' 2>/dev/null
  sep; pause
}

# 23) Cloudflare Detector (simple)
m23_cloudflare(){
  clear; echo -e "${MAG}== Cloudflare Detector ==${RST}"
  read -rp "Masukkan domain: " d
  loading "Deteksi Cloudflare"
  curl -s -I "https://${d}" | grep -i server || echo "  (tidak terdeteksi via header)"
  echo "Cek nameserver:"
  dig +short NS "$d" | sed 's/^/  /'
  sep; pause
}

# 24) WAF Detector (heuristik)
m24_waf(){
  clear; echo -e "${MAG}== WAF Detector (Heuristik) ==${RST}"
  read -rp "Masukkan URL: " u
  loading "Cek WAF (heuristik)"
  curl -s -I "$u" | sed -n '1,30p' | sed 's/^/  /'
  echo "Catatan: WAF detection akurat memerlukan tool khusus (wafw00f) dan izin."
  sep; pause
}

# 25) Open Redirect Tester (safe)
m25_open_redirect(){
  clear; echo -e "${MAG}== Open Redirect Tester ==${RST}"
  read -rp "Masukkan URL dasar (mis. https://example.com): " d
  read -rp "Masukkan path redirect (mis. /go?url=): " path
  read -rp "Masukkan payload untuk test (default https://example.com): " payload
  payload=${payload:-https://example.com}
  loading "Testing"
  testurl="${d}${path}${payload}"
  echo "Test URL: $testurl"
  curl -s -I "$testurl" | sed 's/^/  /'
  sep; pause
}

# 26) CORS Misconfig Scanner (safe)
m26_cors(){
  clear; echo -e "${MAG}== CORS Checker ==${RST}"
  read -rp "Masukkan URL (domain root): " u
  loading "CORS check"
  curl -s -I -H "Origin: https://evil.example" "$u" | sed -n '1,60p' | sed 's/^/  /'
  echo "Periksa header Access-Control-Allow-Origin."
  sep; pause
}

# 27) HTTP Method Scanner (safe)
m27_http_methods(){
  clear; echo -e "${MAG}== HTTP Method Scanner ==${RST}"
  read -rp "Masukkan URL (host): " u
  loading "Cek method"
  curl -s -I -X OPTIONS "$u" | sed -n '1,60p' | sed 's/^/  /'
  sep; pause
}

# 28) DNS Zone Diagnostics (safe)
m28_dns_zone(){
  clear; echo -e "${MAG}== DNS Zone Diagnostics ==${RST}"
  read -rp "Masukkan domain: " d
  loading "DNS diagnostics"
  echo "SOA:"
  dig SOA "$d" +short | sed 's/^/  /'
  echo "NS:"
  dig NS "$d" +short | sed 's/^/  /'
  sep; pause
}

# 29) Shodan Query (API-ready)
m29_shodan(){
  clear; echo -e "${MAG}== Shodan (API-ready) ==${RST}"
  echo "Shodan memerlukan API key. Jika punya, export SHODAN_APIKEY dan gunakan contoh endpoint."
  echo "Contoh: curl -s 'https://api.shodan.io/shodan/host/8.8.8.8?key=APIKEY' | jq"
  sep; pause
}

# 30) Search Engine Dork Generator (helper)
m30_dork(){
  clear; echo -e "${MAG}== Dork Generator ==${RST}"
  read -rp "Masukkan kata kunci / domain: " k
  loading "Membuat dork"
  echo "Contoh dork Google:"
  echo "  site:${k} \"index of\""
  echo "  site:${k} \"login\""
  echo "  site:${k} filetype:pdf"
  sep; pause
}

# 31) Email Format Generator
m31_email_format(){
  clear; echo -e "${MAG}== Email Format Generator ==${RST}"
  read -rp "Masukkan nama depan: " fn
  read -rp "Masukkan nama belakang: " ln
  read -rp "Masukkan domain: " d
  loading "Membuat kemungkinan"
  fnl=$(echo "$fn" | tr '[:upper:]' '[:lower:]'); lnl=$(echo "$ln" | tr '[:upper:]' '[:lower:]'); dom=$(echo "$d" | tr '[:upper:]' '[:lower:]')
  echo "Kemungkinan:"
  echo "  $fnl.$lnl@$dom"
  echo "  $fnl$lnl@$dom"
  echo "  ${fnl:0:1}$lnl@$dom"
  sep; pause
}

# 32) Social Media Finder (mass links)
m32_social_find(){
  clear; echo -e "${MAG}== Social Media Finder ==${RST}"
  read -rp "Masukkan nama/username: " q
  loading "Menyusun tautan"
  echo "Mass search links (cek manual):"
  echo "  - https://facebook.com/search/top?q=${q}"
  echo "  - https://www.instagram.com/${q}"
  echo "  - https://x.com/${q}"
  echo "  - https://linkedin.com/search/results/all/?keywords=${q}"
  sep; pause
}

# 33) Gravatar Email Checker
m33_gravatar(){
  clear; echo -e "${MAG}== Gravatar Checker ==${RST}"
  read -rp "Masukkan email: " e
  loading "Check Gravatar"
  md5sum=$(printf "%s" "$(echo -n "$e" | tr '[:upper:]' '[:lower:]')" | md5sum | awk '{print $1}')
  echo "Gravatar URL: https://www.gravatar.com/avatar/${md5sum}"
  sep; pause
}

# 34) Fake Profile Detector (simple heuristics)
m34_fake_profile(){
  clear; echo -e "${MAG}== Fake Profile Detector ==${RST}"
  read -rp "Masukkan profile URL atau username: " p
  loading "Analisa (heuristik)"
  echo "Heuristik singkat: foto default, sedikit posting, akun baru = indikator. Cek manual."
  sep; pause
}

# 35) Username Pattern Analyzer
m35_username_pattern(){
  clear; echo -e "${MAG}== Username Pattern Analyzer ==${RST}"
  read -rp "Masukkan username: " u
  loading "Analisa pola"
  len=${#u}
  echo "Panjang: $len"
  echo "Memiliki angka? $(echo "$u" | grep -q '[0-9]' && echo ya || echo tidak)"
  echo "Memiliki underscore? $(echo "$u" | grep -q '_' && echo ya || echo tidak)"
  sep; pause
}

# 36) Reverse Image Search (API-ready)
m36_rev_image(){
  clear; echo -e "${MAG}== Reverse Image Search ==${RST}"
  echo "Reverse image search memerlukan layanan pihak ketiga (Google, Bing, TinEye)."
  read -rp "Masukkan URL gambar (opsional): " u
  echo "Saran: buka https://tineye.com/search?url=${u}"
  sep; pause
}

# 37) QR Code Decoder (CLI)
m37_qr(){
  clear; echo -e "${MAG}== QR Code Decoder ==${RST}"
  read -rp "Masukkan path file gambar QR: " f
  if command -v zbarimg >/dev/null 2>&1; then
    loading "Membaca QR"
    zbarimg "$f"
  else
    echo -e "${YEL}zbarimg tidak terpasang. pkg install zbar${RST}"
  fi
  sep; pause
}

# 38) Barcode Scanner (CLI)
m38_barcode(){
  clear; echo -e "${MAG}== Barcode Scanner ==${RST}"
  read -rp "Masukkan path file gambar barcode: " f
  echo "Saran: gunakan zbarimg atau layanan OCR/Barcode online."
  sep; pause
}

# 39) PDF Intelligence Extractor
m39_pdf(){
  clear; echo -e "${MAG}== PDF Intelligence Extractor ==${RST}"
  read -rp "Masukkan path file PDF: " f
  loading "Extract metadata"
  if command -v exiftool >/dev/null 2>&1; then exiftool "$f" 2>/dev/null; else echo -e "${YEL}exiftool tidak terpasang${RST}"; fi
  sep; pause
}

# 40) Filename OSINT Analyzer
m40_filename(){
  clear; echo -e "${MAG}== Filename Analyzer ==${RST}"
  read -rp "Masukkan nama file: " fn
  loading "Analisa"
  echo "Nama file: $fn"
  echo "Pisahkan bagian: tanggal, tag, ekstensi (manual analisa)."
  sep; pause
}

# 41) User-Agent Analyzer
m41_ua(){
  clear; echo -e "${MAG}== User-Agent Analyzer ==${RST}"
  read -rp "Masukkan User-Agent string: " ua
  loading "Analisa UA"
  echo "Basic tokens:"
  echo "$ua" | sed 's/^/  /'
  sep; pause
}

# 42) APK Metadata Extractor (safe)
m42_apk(){
  clear; echo -e "${MAG}== APK Metadata Extractor ==${RST}"
  read -rp "Masukkan path APK: " apk
  echo "Untuk ekstraksi gunakan apktool/aapt (tidak disertakan)."
  echo "Contoh: aapt dump badging file.apk"
  sep; pause
}

# 43) Port Knock Tester (safe simulation)
m43_portknock(){
  clear; echo -e "${MAG}== Port Knock Tester (Simulasi) ==${RST}"
  echo "Port knock asli mengirim paket ke port urut — butuh izin. Script ini HANYA simulasi."
  read -rp "Ingin lihat langkah simulasi? (y/N): " ok
  if [[ "$ok" =~ ^[Yy]$ ]]; then
    echo "Simulasi: 1) Kirim paket ke port A; 2) Kirim paket ke port B; 3) Kirim paket ke port C"
  else
    echo "Dibatalkan."
  fi
  sep; pause
}

# 44) SSL/TLS Cipher Scanner (openssl)
m44_cipher(){
  clear; echo -e "${MAG}== SSL/TLS Cipher Scanner ==${RST}"
  read -rp "Masukkan host:port (contoh domain:443): " hp
  loading "Cek cipher"
  echo | openssl s_client -connect "$hp" -servername "$(echo "$hp" | cut -d: -f1)" 2>/dev/null | sed -n '1,80p'
  sep; pause
}

# 45) CDN Detection (basic)
m45_cdn(){
  clear; echo -e "${MAG}== CDN Detection ==${RST}"
  read -rp "Masukkan domain: " d
  loading "Deteksi CDN"
  dig +short CNAME "$d" | sed 's/^/  CNAME: /'
  dig +short NS "$d" | sed 's/^/  NS: /'
  echo "Jika nameserver mengandung cloudflare/akamai/fastly => kemungkinan CDN."
  sep; pause
}

# 46) Wayback Snapshot Finder
m46_wayback(){
  clear; echo -e "${MAG}== Wayback Snapshot Finder ==${RST}"
  read -rp "Masukkan URL atau domain: " u
  loading "Mencari Wayback"
  echo "Wayback: https://web.archive.org/web/*/${u}"
  sep; pause
}

# 47) WHOIS Deep Analyzer
m47_whois(){
  clear; echo -e "${MAG}== WHOIS Deep Analyzer ==${RST}"
  read -rp "Masukkan domain: " d
  loading "WHOIS"
  whois "$d" 2>/dev/null | sed 's/^/  /' | sed -n '1,200p'
  sep; pause
}

# 48) IP Reputation Checker (API-ready)
m48_iprep(){
  clear; echo -e "${MAG}== IP Reputation Checker ==${RST}"
  read -rp "Masukkan IP: " ip
  loading "Cek reputasi (API)"
  echo "Contoh layanan: VirusTotal, AbuseIPDB, ipinfo — butuh API key."
  sep; pause
}

# 49) Public Exposure Finder (references)
m49_public_exposure(){
  clear; echo -e "${MAG}== Public Exposure Finder ==${RST}"
  read -rp "Masukkan kata kunci / domain: " q
  loading "Mencari"
  echo "Gunakan search engines, dorking manual, layanan intel (with permission)."
  sep; pause
}

# 50) Hosting Provider & Route Info
m50_hosting(){
  clear; echo -e "${MAG}== Hosting Provider & Route Info ==${RST}"
  read -rp "Masukkan domain/IP: " t
  loading "Mengumpulkan info hosting"
  ip=$(safe_resolve "$t")
  echo "IP: ${ip:-(tidak ditemukan)}"
  if [ -n "$ip" ]; then
    echo "Provider / ASN / Hostname:"
    curl -s "https://ipinfo.io/${ip}/json" | jq -r '.org, .hostname, .city, .country' 2>/dev/null
    echo "Traceroute (maks 8 hop):"
    if command -v traceroute >/dev/null 2>&1; then traceroute -m 8 "$ip" | sed 's/^/  /'; fi
  fi
  sep; pause
}

# ---------- MENU DISPATCH ----------
  menu(){
clear
echo -e "${MAG}
╔══════════════════════════════════════════════════════════╗
║                ANON505 • OSINT SUITE 2025                ║
║                    50 MODE OSINT TOOLS                   ║
╚══════════════════════════════════════════════════════════╝
${RST}"

echo -e "${CYN}╔═══════════════[  MAIN MENU  ]═══════════════╗${RST}"

echo -e "${CYN}║ 01${RST}) IP Lookup               ${CYN}║ 26${RST}) CORS Checker"
echo -e "${CYN}║ 02${RST}) Username OSINT          ${CYN}║ 27${RST}) HTTP Method Scanner"
echo -e "${CYN}║ 03${RST}) Email OSINT             ${CYN}║ 28${RST}) DNS Zone Diagnostics"
echo -e "${CYN}║ 04${RST}) Phone Check             ${CYN}║ 29${RST}) Shodan (API)"
echo -e "${CYN}║ 05${RST}) NIK Check               ${CYN}║ 30${RST}) Dork Generator"
echo -e "${CYN}║ 06${RST}) Subdomain Finder        ${CYN}║ 31${RST}) Email Format Generator"
echo -e "${CYN}║ 07${RST}) Metadata Extractor      ${CYN}║ 32${RST}) Social Media Finder"
echo -e "${CYN}║ 08${RST}) DNS Lookup              ${CYN}║ 33${RST}) Gravatar Checker"
echo -e "${CYN}║ 09${RST}) DDoS SAFE Check         ${CYN}║ 34${RST}) Fake Profile Detector"
echo -e "${CYN}║ 10${RST}) Port Scanner            ${CYN}║ 35${RST}) Username Pattern"
echo -e "${CYN}║ 11${RST}) About / Update          ${CYN}║ 36${RST}) Reverse Image (API)"
echo -e "${CYN}║ 12${RST}) Reverse DNS Lookup      ${CYN}║ 37${RST}) QR Code Decoder"
echo -e "${CYN}║ 13${RST}) Reverse IP Lookup       ${CYN}║ 38${RST}) Barcode Scanner"
echo -e "${CYN}║ 14${RST}) SSL Cert Info           ${CYN}║ 39${RST}) PDF Extractor"
echo -e "${CYN}║ 15${RST}) HTTP Header Analyzer    ${CYN}║ 40${RST}) Filename Analyzer"
echo -e "${CYN}║ 16${RST}) Tech Detector           ${CYN}║ 41${RST}) User-Agent Analyzer"
echo -e "${CYN}║ 17${RST}) Robots & Sitemap        ${CYN}║ 42${RST}) APK Metadata Extractor"
echo -e "${CYN}║ 18${RST}) Website Screenshot      ${CYN}║ 43${RST}) Port Knock (Sim)"
echo -e "${CYN}║ 19${RST}) URL Safety Checker      ${CYN}║ 44${RST}) SSL/TLS Cipher Scan"
echo -e "${CYN}║ 20${RST}) Redirect Tracer         ${CYN}║ 45${RST}) CDN Detector"
echo -e "${CYN}║ 21${RST}) Traceroute (Visual)     ${CYN}║ 46${RST}) Wayback Finder"
echo -e "${CYN}║ 22${RST}) ASN Lookup              ${CYN}║ 47${RST}) WHOIS Deep Analyzer"
echo -e "${CYN}║ 23${RST}) Cloudflare Detector     ${CYN}║ 48${RST}) IP Reputation (API)"
echo -e "${CYN}║ 24${RST}) WAF Detector            ${CYN}║ 49${RST}) Public Exposure Finder"
echo -e "${CYN}║ 25${RST}) Open Redirect Tester    ${CYN}║ 50${RST}) Hosting & Route Info"

echo -e "${CYN}╚═════════════════════════════════════════════╝${RST}"
echo

read -rp "Pilih menu (1–50) | 0 untuk keluar: " m

case "$m" in
  1) m1_ip_lookup ;;
  2) m2_username_osint ;;
  3) m3_email_osint ;;
  4) m4_phone_check ;;
  5) m5_nik_check ;;
  6) m6_subdomain ;;
  7) m7_metadata ;;
  8) m8_dns ;;
  9) m9_ddos_safe ;;
  10) m10_portscan ;;
  11) m11_about ;;
  12) m12_rev_dns ;;
  13) m13_rev_ip ;;
  14) m14_ssl_info ;;
  15) m15_http_header ;;
  16) m16_tech_detect ;;
  17) m17_robots_sitemap ;;
  18) m18_screenshot ;;
  19) m19_url_safety ;;
  20) m20_redirect_tracer ;;
  21) m21_traceroute ;;
  22) m22_asn ;;
  23) m23_cloudflare ;;
  24) m24_waf ;;
  25) m25_open_redirect ;;
  26) m26_cors ;;
  27) m27_http_methods ;;
  28) m28_dns_zone ;;
  29) m29_shodan ;;
  30) m30_dork ;;
  31) m31_email_format ;;
  32) m32_social_find ;;
  33) m33_gravatar ;;
  34) m34_fake_profile ;;
  35) m35_username_pattern ;;
  36) m36_rev_image ;;
  37) m37_qr ;;
  38) m38_barcode ;;
  39) m39_pdf ;;
  40) m40_filename ;;
  41) m41_ua ;;
  42) m42_apk ;;
  43) m43_portknock ;;
  44) m44_cipher ;;
  45) m45_cdn ;;
  46) m46_wayback ;;
  47) m47_whois ;;
  48) m48_iprep ;;
  49) m49_public_exposure ;;
  50) m50_fullscan ;;
  0) exit 0 ;;
  *) echo -e "${ERR}Pilihan tidak valid.${RST}"; sleep 1 ;;
esac
}

# Start
menu