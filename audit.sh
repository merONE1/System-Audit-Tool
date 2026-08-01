#!/bin/bash


# ==========================
# SYSTEM AUDIT TOOL v1
# ==========================

echo "system audit tool v1.0"
REPORT="audit_report.txt"

# Yeni rapor oluştur
echo "==========================" > $REPORT
echo " SYSTEM AUDIT TOOL v1" >> $REPORT
echo "==========================" >> $REPORT
date >> $REPORT
echo "" >> $REPORT


echo "System audit tool"
echo "================="


# ==========================
# SYSTEM INFORMATION
# ==========================

echo ""
echo "Kullanici:"
whoami | tee -a $REPORT

echo ""
echo "Bilgisayar adi:"
hostname | tee -a $REPORT

echo ""
echo "Kernel bilgisi"
uname -a | tee -a $REPORT



# ==========================
# DISK
# ==========================

echo ""
echo "Disk Kullanimi:"

disk_kullanimi=$(df -h / | tail -1 | awk '{print $5}' | tr -d '%')

echo "Ana disk kullanımı: $disk_kullanimi%" | tee -a $REPORT


if [ "$disk_kullanimi" -gt 80 ]; then
    echo "UYARI: Disk kullanımı %80 üzerinde"
else
    echo "Disk kullanımı normal"
fi



# ==========================
# RAM
# ==========================

echo ""
echo "RAM Kullanimi"

free -h | tee -a $REPORT


ram_kullanimi=$(free | awk 'NR==2 {print ($3/$2)*100}' | tr ',' '.')

echo "RAM kullanım yüzdesi: $ram_kullanimi%" | tee -a $REPORT


if awk "BEGIN {exit !($ram_kullanimi > 85)}"; then
    echo "UYARI: RAM kullanımı KRITIK!"
elif awk "BEGIN {exit !($ram_kullanimi > 70)}"; then
    echo "UYARI: RAM kullanımı yüksek"
else
    echo "RAM kullanımı normal"
fi



# ==========================
# CPU
# ==========================

echo ""
echo "CPU Bilgisi"


echo ""
echo "CPU Modeli"

LC_ALL=C lscpu | grep -i "model name" | tee -a $REPORT


echo "CPU Sayisi"

LC_ALL=C lscpu | grep "^CPU(s):" | tee -a $REPORT



# ==========================
# CPU SICAKLIK
# ==========================

echo ""
echo "CPU SICAKLIGI"


sicaklik=$(sensors | grep -i "package id 0" | awk '{print $4}' | tr -d '+°C')


echo "CPU sıcaklığı: $sicaklik°C" | tee -a $REPORT


if awk "BEGIN {exit !($sicaklik > 80)}"; then
    echo "UYARI: CPU SICAKLIGI KRITIK!"
elif awk "BEGIN {exit !($sicaklik > 60)}"; then
    echo "UYARI: CPU sicakligi yuksek"
else
    echo "CPU sicakligi normal"
fi



# ==========================
# NETWORK
# ==========================

echo ""
echo "Network bilgileri"


wifi_karti=$(ip route | grep default | awk '{print $5}')

echo "Ağ arayüzü: $wifi_karti" | tee -a $REPORT


ip_adres=$(ip route | grep default | awk '{print $9}')

echo "IP adresi: $ip_adres" | tee -a $REPORT


mac_adresi=$(ip link show $wifi_karti | grep link/ether | awk '{print $2}')

echo "MAC adresi: $mac_adresi" | tee -a $REPORT


if [[ $wifi_karti == wl* ]]; then
    baglanti_turu="WiFi"
elif [[ $wifi_karti == en* ]]; then
    baglanti_turu="Ethernet"
else
    baglanti_turu="Bilinmiyor"
fi


echo "Bağlantı türü: $baglanti_turu"



# ==========================
# SERVICES
# ==========================

echo ""
echo "Çalışan Servisler"
echo "================="


servis_sayisi=$(systemctl --type=service --state=running | grep ".service" | wc -l)


echo "Aktif servis sayısı: $servis_sayisi" | tee -a $REPORT


systemctl --type=service --state=running | awk 'NR>1 {print $1}' | tee -a $REPORT



# ==========================
# PORT ANALYSIS
# ==========================


echo ""
echo "Açık portlar:"
echo "-------------------------------------------------------"


open_ports=$(ss -tuln | grep LISTEN | wc -l)


echo "Açık port sayısı: $open_ports"


if [ $open_ports -eq 0 ]; then

    echo "Güvenli: Dinleyen TCP port bulunmadı"

else

    echo "Yerel TCP portlar mevcut"

if ss -tuln | grep LISTEN | grep -q "0.0.0.0"; then
    echo "UYARI: Dışarı açık port bulundu!"
else
    echo "[OK] Dışarı açık TCP port yok"
fi

    echo ""
    echo "AÇIK PORTLAR" >> $REPORT
    echo "-------------" >> $REPORT

    ss -tuln | grep LISTEN | tee -a $REPORT

fi



# ==========================
# CRITICAL PORT CHECK
# ==========================


echo ""
echo "KRİTİK PORT KONTROLÜ"


if ss -tuln | grep LISTEN | grep -q ":22"; then
    echo "[UYARI] SSH portu açık"
else
    echo "[OK] SSH kapalı"
fi


if ss -tuln | grep LISTEN | grep -q ":23"; then
    echo "[KRİTİK] Telnet açık"
else
    echo "[OK] Telnet kapalı"
fi


if ss -tuln | grep LISTEN | grep -q ":3306"; then
    echo "[UYARI] MySQL açık"
else
    echo "[OK] MySQL kapalı"
fi


echo ""
echo "Rapor oluşturuldu: $REPORT"

















