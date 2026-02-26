# -*- mode: ruby -*-
# vi: set ft=ruby :

# TP2 DEVOPS - 2 VMs: srv-app (Tomcat) + srv-db (MySQL)
# Auteur: Etudiant M2 GL

Vagrant.configure("2") do |config|

  # ============================================
  # VM 1: srv-app (Serveur d'application Tomcat)
  # ============================================
  config.vm.define "srv-app" do |app|
    app.vm.box = "ubuntu/jammy64"
    app.vm.hostname = "srv-app"
    app.vm.box_check_update = false
    
    # Port Tomcat (host 8082 pour éviter conflit avec TP1)
    app.vm.network "forwarded_port", guest: 8080, host: 8082
    app.vm.network "forwarded_port", guest: 22, host: 2225, id: "ssh"
    
    # Réseau privé - les 2 VMs pourront communiquer
    app.vm.network "private_network", ip: "192.168.56.20"
    
    app.vm.provider "virtualbox" do |vb|
      vb.name = "srv-app"
      vb.memory = "2048"
      vb.cpus = 2
    end
    
    # Provisioning
    app.vm.provision "shell", path: "scripts/install-java.sh"
    app.vm.provision "shell", path: "scripts/install-tomcat.sh"
  end

  # ============================================
  # VM 2: srv-db (Serveur de base de données MySQL)
  # ============================================
  config.vm.define "srv-db" do |db|
    db.vm.box = "ubuntu/jammy64"
    db.vm.hostname = "srv-db"
    db.vm.box_check_update = false
    
    # Port MySQL (host 3310 pour éviter conflit local)
    db.vm.network "forwarded_port", guest: 3306, host: 3310
    db.vm.network "forwarded_port", guest: 22, host: 2226, id: "ssh"
    
    # Réseau privé - même réseau que srv-app
    db.vm.network "private_network", ip: "192.168.56.21"
    
    db.vm.provider "virtualbox" do |vb|
      vb.name = "srv-db"
      vb.memory = "1024"
      vb.cpus = 1
    end
    
    # Provisioning
    db.vm.provision "shell", path: "scripts/install-mysql.sh"
  end

end
