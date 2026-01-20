#!/bin/bash

BACKUP_SOURCE="/home"                    
BACKUP_DEST="/backup"                   
RET_DAILY=7                       
RET_WEEK=4                       
RET_MONTH=12                     


if [[ $EUID -ne 0 ]]; then
    echo "Ten skrypt musi być uruchomiony jako root!"
    exit 1
fi

mkdir -p "$BACKUP_DEST/daily"
mkdir -p "$BACKUP_DEST/weekly"
mkdir -p "$BACKUP_DEST/monthly"


DATE=$(date +%Y-%m-%d) # wiadomo
DAY_OF_WEEK=$(date +%u) # 1=Poniedziałek, 7=Niedziela
DAY_OF_MONTH=$(date +%d) # 01-31
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE="/var/log/backup.log"

log() {
    # data format y-m-d h:m:s pipe (przekazanie to pliku), tee to zapisz&wyswietl do pliku -a append xd
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}


create_backup() {
    local BACKUP_TYPE=$1
    local BACKUP_DIR="$BACKUP_DEST/$BACKUP_TYPE"
    local BACKUP_FILE="$BACKUP_DIR/backup_${BACKUP_TYPE}_${TIMESTAMP}.tar.gz"
    
    log "Tworzenie backupu $BACKUP_TYPE..."
    
    # tar + gzip
    tar -czf "$BACKUP_FILE" "$BACKUP_SOURCE" 2>/dev/null
    
    if [ $? -eq 0 ]; then
        local SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
        log "Backup $BACKUP_TYPE utworzony: $BACKUP_FILE ($SIZE)"
        return 0
    else
        log "BŁĄD: Nie udało się utworzyć backupu $BACKUP_TYPE!"
        return 1
    fi
}


rotate_backups() {
    local BACKUP_TYPE=$1
    local RETENTION=$2
    local BACKUP_DIR="$BACKUP_DEST/$BACKUP_TYPE"
    
    log "Rotacja backupów $BACKUP_TYPE (zachowaj ostatnie $RETENTION)..."
    
    # ile jest backupuw wiadomo xd
    local COUNT=$(ls -1 "$BACKUP_DIR"/*.tar.gz 2>/dev/null | wc -l)
    
    if [ "$COUNT" -gt "$RETENTION" ]; then
        # usun najstarsze to gpt napisal bo nie ogarniam co tutaj sie wlasnie zadzailo
        local TO_DELETE=$((COUNT - RETENTION))
        ls -1t "$BACKUP_DIR"/*.tar.gz | tail -n "$TO_DELETE" | while read FILE; do
            log "Usuwa stary backup $(basename $FILE)"
            rm -f "$FILE"
        done
    fi
}


log "Start backupu..."
log "Źródło $BACKUP_SOURCE"
log "Do $BACKUP_DEST"
log "Dzień tygodnia: $DAY_OF_WEEK, Dzień miesiąca: $DAY_OF_MONTH"


# dzienny bakup
log ""
log "[syn] Tworzenie backupu dziennego..."
create_backup "daily"
rotate_backups "daily" "$RET_DAILY"

# tygodniowy backup
if [ "$DAY_OF_WEEK" -eq 7 ]; then
    log ""
    log "[ojciec] Niedziela - tworzenie backupu tygodniowego..."
    create_backup "weekly"
    rotate_backups "weekly" "$RET_WEEK"
else
    log "[ojciec] Nie niedziela - pomijam backup tygodniowy"
fi

# miesieczny
if [ "$DAY_OF_MONTH" -eq "01" ]; then
    log ""
    log "[dziadek] 1. dzień miesiąca - tworzenie backupu miesięcznego..."
    create_backup "monthly"
    rotate_backups "monthly" "$RET_MONTH"
else
    log "[dziadek] Nie 1. dzień miesiąca - pomijam backup miesięczny"
fi


echo "Struktura backupów:"
echo ""
echo "dziadek (miesięczne) - zachowaj $RET_MONTH:"
ls -lh "$BACKUP_DEST/monthly"/*.tar.gz 2>/dev/null || echo "  (brak)"
echo ""
echo "ojciec (tygodniowe) - zachowaj $RET_WEEK:"
ls -lh "$BACKUP_DEST/weekly"/*.tar.gz 2>/dev/null || echo "  (brak)"
echo ""
echo "syn (dzienne) - zachowaj $RET_DAILY:"
ls -lh "$BACKUP_DEST/daily"/*.tar.gz 2>/dev/null || echo "  (brak)"
echo ""

# Pokaż całkowity rozmiar backupów
TOTAL_SIZE=$(du -sh "$BACKUP_DEST" 2>/dev/null | cut -f1)
log "Całkowity rozmiar backupów: $TOTAL_SIZE"

echo "Log zapisany do: $LOG_FILE"