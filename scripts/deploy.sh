#!/bin/bash
# Script de déploiement avec menu interactif
# TP2 DEVOPS - M2 GL

TOMCAT_DIR="/opt/tomcat"
WAR_FILE="/vagrant/app/webapp.war"

if systemctl list-unit-files | grep -q '^tomcat9\.service'; then
    TOMCAT_SERVICE="tomcat9"
    WEBAPPS_DIR="/var/lib/tomcat9/webapps"
    LOG_FILE="/var/log/tomcat9/catalina.out"
else
    TOMCAT_SERVICE="tomcat"
    WEBAPPS_DIR="${TOMCAT_DIR}/webapps"
    LOG_FILE="${TOMCAT_DIR}/logs/catalina.out"
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

afficher_menu() {
    clear
    echo "=========================================="
    echo "     MENU DE DÉPLOIEMENT - TP2"
    echo "=========================================="
    echo ""
    echo "  1) Démarrer Tomcat"
    echo "  2) Arrêter Tomcat"
    echo "  3) Redémarrer Tomcat"
    echo "  4) Statut de Tomcat"
    echo "  5) Construire l'application"
    echo "  6) Déployer l'application"
    echo "  7) Tester la connexion MySQL"
    echo "  8) Voir les logs"
    echo "  9) Quitter"
    echo ""
    echo "=========================================="
}

tester_mysql() {
    echo -e "${YELLOW}Test de connexion à MySQL (srv-db)...${NC}"
    
    # Réparer un état dpkg interrompu si nécessaire
    sudo dpkg --configure -a || true
    sudo apt-get -f install -y || true

    # Installation du client MySQL si nécessaire
    if ! command -v mysql >/dev/null 2>&1; then
        sudo apt-get update
        sudo apt-get install -y mysql-client
    fi

    if ! command -v mysql >/dev/null 2>&1; then
        echo -e "${RED}mysql-client non installé. Vérifiez apt/dpkg puis réessayez.${NC}"
        return 1
    fi
    
    # Test de connexion
    mysql -h 192.168.56.21 -u appuser -papppassword -e "SELECT 'Connexion OK!' AS status; USE appdb; SELECT * FROM messages;" 2>&1
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}Connexion MySQL réussie!${NC}"
    else
        echo -e "${RED}Échec de la connexion MySQL${NC}"
    fi
}

construire_app() {
    echo -e "${YELLOW}Construction de l'application...${NC}"
    bash /vagrant/app/build-app.sh
}

deployer_app() {
    echo -e "${YELLOW}Déploiement...${NC}"
    
    if [ ! -f "${WAR_FILE}" ]; then
        echo "WAR non trouvé, construction..."
        bash /vagrant/app/build-app.sh
    fi
    
    sudo systemctl stop ${TOMCAT_SERVICE}
    sudo rm -rf ${WEBAPPS_DIR}/webapp ${WEBAPPS_DIR}/webapp.war
    sudo cp ${WAR_FILE} ${WEBAPPS_DIR}/
    sudo chown tomcat:tomcat ${WEBAPPS_DIR}/webapp.war || true
    sudo systemctl start ${TOMCAT_SERVICE}
    
    echo -e "${GREEN}Application déployée!${NC}"
    echo "Accès: http://192.168.56.20:8080/webapp/"
}

while true; do
    afficher_menu
    read -p "Votre choix [1-9]: " choix
    
    case $choix in
        1) sudo systemctl start ${TOMCAT_SERVICE} && echo -e "${GREEN}Tomcat démarré${NC}" ;;
        2) sudo systemctl stop ${TOMCAT_SERVICE} && echo -e "${YELLOW}Tomcat arrêté${NC}" ;;
        3) sudo systemctl restart ${TOMCAT_SERVICE} && echo -e "${GREEN}Tomcat redémarré${NC}" ;;
        4) sudo systemctl status ${TOMCAT_SERVICE} --no-pager ;;
        5) construire_app ;;
        6) deployer_app ;;
        7) tester_mysql ;;
        8) sudo tail -50 ${LOG_FILE} ;;
        9) echo "Au revoir!"; exit 0 ;;
        *) echo -e "${RED}Choix invalide!${NC}" ;;
    esac
    
    echo ""
    read -p "Appuyez sur Entrée pour continuer..."
done
