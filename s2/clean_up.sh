#!/bin/bash

if [[ $EUID -ne 0 ]]; then
    echo "Ten skrypt musi być uruchomiony jako root!"
    exit 1
fi

echo "Clean skrypt!!!!!!"
echo ""

# df -h pokazuje wolne miejsce, pipe (|) output komendy do awk (parser tekstu) NR=2 (Number of Row), $4 to 4 kolumna
DISK_BEFORE=$(df -h / | awk 'NR==2 {print $4}')
echo "Wolne miejsce przed czyszczeniem: $DISK_BEFORE"
echo ""


echo "[1/5] Czyszczenie cache APT..."
apt-get clean -y > /dev/null 2>&1
apt-get autoclean -y > /dev/null 2>&1
apt-get autoremove -y > /dev/null 2>&1
echo "Cache APT wyczyszczony"


echo "[2/5] Czyszczenie starych logów..."
# starsze niz 7 dni typu file
find /var/log -type f -name "*.log" -mtime +7 -delete 2>/dev/null
find /var/log -type f -name "*.gz" -mtime +7 -delete 2>/dev/null
journalctl --vacuum-time=3d > /dev/null 2>&1
echo "Stare logi usunięte"


echo "[3/5] Czyszczenie plików tymczasowych..."
# starsze w /tmp starsze niż 7 dni
find /tmp -type f -mtime +7 -delete 2>/dev/null
find /var/tmp -type f -mtime +7 -delete 2>/dev/null
echo "Pliki tmp usunięte"


echo "[4/5] Czyszczenie Docker..."
if command -v docker &> /dev/null; then
    # zatrzymane
    docker container prune -f > /dev/null 2>&1
    # nieuzywane
    docker image prune -f > /dev/null 2>&1
    # wolumeny 
    docker volume prune -f > /dev/null 2>&1
    # network
    docker network prune -f > /dev/null 2>&1
    echo "Docker wyczyszczony"
else
    echo "Docker nie jest zainstalowany"
fi


echo "[5/5] Czyszczenie cache'u użytkowników..."
# Wyczyść cache pip (python3)
rm -rf /root/.cache/pip 2>/dev/null
# Wyczyść cache npm
rm -rf /root/.npm/_cacache 2>/dev/null
# Wyczyść smitnik
rm -rf /root/.local/share/Trash/* 2>/dev/null
echo "Cache użytkowników wyczyszczony"




echo ""
DISK_AFTER=$(df -h / | awk 'NR==2 {print $4}')
echo "Wolne miejsce przed: $DISK_BEFORE"
echo "Wolne miejsce po:    $DISK_AFTER"
echo ""
echo "Czyszczenie zakończone!"

# Zapisz log
LOG_FILE="/var/log/cleanup.log"
# data format y-m-d h:m:s
echo "$(date '+%Y-%m-%d %H:%M:%S') Cleanup! Before $DISK_BEFORE After $DISK_AFTER" >> $LOG_FILE
echo ""
echo "Log zapisany do: $LOG_FILE"
