# TP2 DEVOPS - Application Web Java + Base de données MySQL

## Objectif du TP

Créer une infrastructure à 2 machines virtuelles:
- **srv-app**: Serveur d'application (Tomcat + Java)
- **srv-db**: Serveur de base de données (MySQL)

L'application web se connecte à MySQL pour afficher des données.

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     Réseau privé: 192.168.56.0/24               │
│                                                                 │
│  ┌─────────────────────┐         ┌─────────────────────┐       │
│  │      srv-app        │         │       srv-db        │       │
│  │   192.168.56.20     │  ───►   │    192.168.56.21    │       │
│  │                     │  MySQL  │                     │       │
│  │  • Ubuntu 22.04     │  :3306  │  • Ubuntu 22.04     │       │
│  │  • JDK 8, 11, 17    │         │  • MySQL Server     │       │
│  │  • Tomcat 9 (:8080) │         │  • Base: appdb      │       │
│  │  • Application Web  │         │  • User: appuser    │       │
│  └─────────────────────┘         └─────────────────────┘       │
│           │                                                     │
│           ▼                                                     │
│    Port 8080 → Host                                             │
└─────────────────────────────────────────────────────────────────┘
```

## Structure du projet

```
TP2-srv-app-db/
├── Vagrantfile              # Configuration des 2 VMs
├── README.md                # Ce fichier
├── scripts/
│   ├── install-java.sh      # Installation JDK (srv-app)
│   ├── install-tomcat.sh    # Installation Tomcat (srv-app)
│   ├── install-mysql.sh     # Installation MySQL (srv-db)
│   └── deploy.sh            # Script de déploiement avec menu
└── app/
    └── build-app.sh         # Création de l'application WAR
```

## Comment lancer le TP

### Étape 1: Lancer les 2 VMs
```bash
cd TP2-srv-app-db
vagrant up
```
> Cela crée les 2 VMs et installe tout automatiquement

### Étape 2: Se connecter à srv-app
```bash
vagrant ssh srv-app
```

### Étape 3: Construire et déployer l'application
```bash
bash /vagrant/scripts/deploy.sh
```
Choisir:
- Option 5: Construire l'application
- Option 6: Déployer l'application

### Étape 4: Tester
- Navigateur: http://localhost:8080/webapp/
- L'application affiche les données de MySQL

## Commandes utiles

### Gestion des VMs
```bash
vagrant up              # Démarrer les 2 VMs
vagrant up srv-app      # Démarrer seulement srv-app
vagrant up srv-db       # Démarrer seulement srv-db
vagrant ssh srv-app     # Se connecter à srv-app
vagrant ssh srv-db      # Se connecter à srv-db
vagrant halt            # Arrêter les 2 VMs
vagrant destroy -f      # Supprimer les 2 VMs
```

### Dans srv-db (MySQL)
```bash
# Se connecter à MySQL en local
sudo mysql

# Voir les bases de données
SHOW DATABASES;

# Voir les données de test
USE appdb;
SELECT * FROM messages;

# Ajouter des données
INSERT INTO messages (message) VALUES ('Nouveau message');
```

### Dans srv-app (Tomcat)
```bash
# Gérer Tomcat
sudo systemctl start/stop/restart tomcat

# Tester la connexion MySQL depuis srv-app
mysql -h 192.168.56.21 -u appuser -papppassword -e "SELECT * FROM appdb.messages;"
```

## Configuration de la base de données

| Paramètre | Valeur |
|-----------|--------|
| Hôte | 192.168.56.21 |
| Port | 3306 |
| Base | appdb |
| Utilisateur | appuser |
| Mot de passe | apppassword |

## Explications techniques

### Communication entre les VMs
- Les 2 VMs sont sur le même réseau privé `192.168.56.0/24`
- srv-app (192.168.56.20) peut joindre srv-db (192.168.56.21) sur le port 3306
- MySQL est configuré pour accepter les connexions depuis srv-app

### L'application JSP
- Utilise JDBC pour se connecter à MySQL
- Le driver MySQL (`mysql-connector-java`) est dans `/opt/tomcat/lib`
- Exécute une requête SELECT et affiche les résultats dans un tableau HTML

### Sécurité (simplifié pour le TP)
- En production, ne jamais mettre les mots de passe en dur dans le code
- Utiliser des variables d'environnement ou un fichier de configuration externe

## Points de vérification

- [ ] 2 VMs démarrées (`vagrant status`)
- [ ] srv-db: MySQL actif (`sudo systemctl status mysql`)
- [ ] srv-db: Base `appdb` créée (`sudo mysql -e "SHOW DATABASES;"`)
- [ ] srv-app: Tomcat actif (`sudo systemctl status tomcat`)
- [ ] srv-app: Peut ping srv-db (`ping 192.168.56.21`)
- [ ] Application accessible sur http://localhost:8080/webapp/
- [ ] Données MySQL affichées dans l'application

## Dépannage

### Erreur de connexion MySQL
1. Vérifier que srv-db est démarré
2. Vérifier que MySQL écoute sur 0.0.0.0:
   ```bash
   vagrant ssh srv-db
   sudo netstat -tlnp | grep 3306
   ```
3. Vérifier les droits utilisateur:
   ```bash
   sudo mysql -e "SELECT user, host FROM mysql.user WHERE user='appuser';"
   ```

### Application ne se déploie pas
1. Vérifier les logs Tomcat:
   ```bash
   sudo tail -100 /opt/tomcat/logs/catalina.out
   ```
2. Vérifier que le WAR existe dans `/opt/tomcat/webapps/`

## Captures

### Build
![Build](captures/build.png)

### Build application
![Build application](captures/build-app.png)

### Démarrer Tomcat
![Démarrer Tomcat](captures/demarrer-tomcat.png)

### Déploiement application
![Déploiement application](captures/deploiement-app.png)

### Test connexion MySQL
![Test connexion MySQL](captures/test-connection-mysql.png)

### Statut Tomcat
![Statut Tomcat](captures/statut-tomcat.png)

### Résultat final
![Résultat](captures/resultat.png)

## Auteur

Étudiant M2 Génie Logiciel - Cours DevOps
