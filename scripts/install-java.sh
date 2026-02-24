#!/bin/bash
# Script d'installation de Java (JDK 8, 11, 17) sur Ubuntu
# TP2 DEVOPS - M2 GL

echo "=========================================="
echo "Installation des JDK 8, 11 et 17"
echo "=========================================="

sudo apt-get update

# Installation des 3 versions de JDK
sudo apt-get install -y openjdk-8-jdk openjdk-11-jdk openjdk-17-jdk

# Configuration de Java 11 par défaut
sudo update-alternatives --set java /usr/lib/jvm/java-11-openjdk-amd64/bin/java
sudo update-alternatives --set javac /usr/lib/jvm/java-11-openjdk-amd64/bin/javac

# Configuration de JAVA_HOME
echo 'JAVA_HOME="/usr/lib/jvm/java-11-openjdk-amd64"' | sudo tee -a /etc/environment
source /etc/environment

echo "=========================================="
echo "Java installé! Version:"
java -version
echo "=========================================="
