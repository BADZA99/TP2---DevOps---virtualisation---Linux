#!/bin/bash
# Script d'installation de MySQL sur Ubuntu
# TP2 DEVOPS - M2 GL

echo "=========================================="
echo "Installation de MySQL Server"
echo "=========================================="

# Installation de MySQL
sudo apt-get update
sudo apt-get install -y mysql-server

# Démarrage du service
sudo systemctl enable mysql
sudo systemctl start mysql

# Configuration: autoriser les connexions distantes
sudo sed -i 's/bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mysql.conf.d/mysqld.cnf

# Création de la base de données et de l'utilisateur pour l'application
sudo mysql <<EOF
-- Création de la base de données
CREATE DATABASE IF NOT EXISTS appdb;

-- Création de l'utilisateur (accessible depuis srv-app)
CREATE USER IF NOT EXISTS 'appuser'@'192.168.56.20' IDENTIFIED BY 'apppassword';
CREATE USER IF NOT EXISTS 'appuser'@'%' IDENTIFIED BY 'apppassword';

-- Attribution des droits
GRANT ALL PRIVILEGES ON appdb.* TO 'appuser'@'192.168.56.20';
GRANT ALL PRIVILEGES ON appdb.* TO 'appuser'@'%';

-- Création d'une table de test
USE appdb;
CREATE TABLE IF NOT EXISTS messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    message VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insertion de données de test
INSERT INTO messages (message) VALUES ('Hello depuis MySQL!');
INSERT INTO messages (message) VALUES ('TP2 DevOps fonctionne!');

FLUSH PRIVILEGES;
EOF

# Redémarrage pour appliquer la config
sudo systemctl restart mysql

echo "=========================================="
echo "MySQL installé et configuré!"
echo ""
echo "Base de données: appdb"
echo "Utilisateur: appuser"
echo "Mot de passe: apppassword"
echo "IP du serveur: 192.168.56.21"
echo "=========================================="
