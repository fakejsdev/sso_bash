#!/bin/bash

if [[ $EUID -ne 0 ]]; then
    echo "Musisz uruchomić ten skrypt jako root!"
    exit 1
fi

if ! command -v docker &> /dev/null; then
    echo "Instalowanie Docker'a..."
    sudo apt-get update && sudo apt-get install -y docker.io
else
    echo "Docker jest już zainstalowany!"
fi

echo "Sprawdzanie Docker Compose..."
if ! command -v docker-compose &> /dev/null; then
    echo "Instalowanie Docker Compose..."
    sudo apt-get update && sudo apt-get install -y docker-compose
else
    echo "Docker Compose jest już zainstalowany!"
fi

echo "Resetowanie powłoki..."
sudo -u $USER bash -c 'source ~/.bashrc'

echo "Walidacja Docker Compose..."
if ! docker-compose --version &> /dev/null; then
    echo "Docker Compose nie został poprawnie zainstalowany"
    exit 1
else
    echo "Jest OK!"
fi

echo "Uruchamianie Testów..."
docker-compose up --build --exit-code-from http-server-test http-server-test

if [ $? -eq 0 ]; then
    echo "Testy zostały wykonane pomyślnie!"
else
    echo "Testy nie zostały wykonane pomyślnie!"
    exit 1
fi

echo ""
echo "Czyszczenie kontenerów testowych..."
docker-compose down > /dev/null 2>&1

echo "Uruchamianie serwera w tle..."
docker-compose up -d http-server > /dev/null 2>&1

if [ $? -eq 0 ]; then
    sleep 2
    echo ""
    echo "  ✅ Test i deploy zostały wykonane pomyślnie!"
    echo "  🚀 Serwer na http://localhost:8080"
    echo "  🚀 API na http://localhost:8080/api/status"
    echo ""
    echo "Przydatne komendy:"
    echo "  docker-compose logs -f http-server  # Zobacz logi"
    echo "  docker-compose down                 # Zatrzymaj"
else
    echo "❌ Serwer nie został uruchomiony!"
    exit 1
fi
