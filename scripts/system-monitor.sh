#!/usr/bin/env bash


# ==========================================
# NOC Monitoring Scripts
# Script: system-monitor.sh
# Objetivo: Monitorar recursos básicos do Linux
# ==========================================

set -o nounset
set -o pipefail

# ==========================================
# Identificacao do sistema
# ==========================================

HOSTNAME=$(hostname)
DATA_HORA=$(date '+%Y-%m-%d %H:%M:%S')

# ==========================================
# Monitoramento de memoria RAM
# ==========================================

read -r MEMORIA_TOTAL MEMORIA_USADA MEMORIA_DISPONIVEL < <(free -m | awk  '/^Mem:/ {print $2, $3, $7}')

if [[ "$MEMORIA_TOTAL" -gt 0 ]]; then
    MEMORIA_PERCENTUAL=$((MEMORIA_USADA * 100 / MEMORIA_TOTAL))
else
    MEMORIA_PERCENTUAL=0
fi

# ==========================================
# Monitoramento de disco
# ==========================================

read -r DISCO_TOTAL DISCO_USADO DISCO_DISPONIVEL DISCO_PERCENTUAL < <(df -P -BM / | awk 'NR==2 {gsub("M", "", $2); gsub("M", "", $3); gsub("M", "", $4); gsub("%", "", $5); print $2, $3, $4, $5}')

# ==========================================
# Monitoramento de CPU
# ==========================================

CPU_ANTES=$(awk '/^cpu / {
    total = 0
    for (i = 2; i <= 9; i++) {
        total += $i
    }
    idle = $5 + $6
    print total, idle
}' /proc/stat)

sleep 1

CPU_DEPOIS=$(awk '/^cpu / {
    total = 0
    for (i = 2; i <= 9; i++) {
        total += $i
    }
    idle = $5 + $6
    print total, idle
}' /proc/stat)

TOTAL_ANTES=$(echo "$CPU_ANTES" | awk '{print $1}')
IDLE_ANTES=$(echo "$CPU_ANTES" | awk '{print $2}')

TOTAL_DEPOIS=$(echo "$CPU_DEPOIS" | awk '{print $1}')
IDLE_DEPOIS=$(echo "$CPU_DEPOIS" | awk '{print $2}')

DIF_TOTAL=$((TOTAL_DEPOIS - TOTAL_ANTES))
DIF_IDLE=$((IDLE_DEPOIS - IDLE_ANTES))

if [[ "$DIF_TOTAL" -gt 0 ]]; then
    CPU_PERCENTUAL=$(( (DIF_TOTAL - DIF_IDLE) * 100 / DIF_TOTAL ))
else
    CPU_PERCENTUAL=0
fi

# ==========================================
# Exibicao do relatorio
# ==========================================

echo ""
echo "=========================================="
echo "       NOC - SYSTEM MONITORING"
echo "=========================================="

echo "Hostname: $HOSTNAME"
echo "Data/Hora: $DATA_HORA"

echo ""
echo "---------- CPU ----------"
echo "Uso da CPU: ${CPU_PERCENTUAL}%"

echo ""
echo "---------- MEMORIA RAM ----------"
echo "Total: ${MEMORIA_TOTAL} MB"
echo "Usada: ${MEMORIA_USADA} MB"
echo "Disponivel: ${MEMORIA_DISPONIVEL} MB"
echo "Uso: ${MEMORIA_PERCENTUAL}%"

echo ""
echo "---------- DISCO RAIZ (/) ----------"
echo "Total: ${DISCO_TOTAL} MB"
echo "Usado: ${DISCO_USADO} MB"
echo "Disponivel: ${DISCO_DISPONIVEL} MB"
echo "Uso: ${DISCO_PERCENTUAL}%"

echo ""
echo "=========================================="
echo "       Monitoramento concluido"
echo "=========================================="
