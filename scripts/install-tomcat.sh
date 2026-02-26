#!/bin/bash
# Script d'installation de Tomcat 9 sur Ubuntu
# TP2 DEVOPS - M2 GL

set -euo pipefail

echo "=========================================="
echo "Installation de Tomcat 9"
echo "=========================================="

TOMCAT_DIR="/opt/tomcat"

sudo apt-get update
sudo apt-get install -y tomcat9 tomcat9-admin

# Compatibilité avec les scripts qui utilisent /opt/tomcat
sudo ln -sfn /var/lib/tomcat9 ${TOMCAT_DIR}

sudo systemctl enable tomcat9
sudo systemctl start tomcat9

echo "=========================================="
echo "Tomcat 9 installé!"
echo "Accès: http://192.168.56.20:8080"
echo "=========================================="
