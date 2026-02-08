#!/bin/bash
set -e

# Bright + Bold Colors
RED='\033[0;91m'
GREEN='\033[0;92m'
YELLOW='\033[0;93m'
BLUE='\033[0;94m'
PURPLE='\033[0;95m'
CYAN='\033[0;96m'
WHITE='\033[0;97m'
NC='\033[0m'
BOLD='\033[1m'

# Combined for easy use
B_RED="${RED}${BOLD}"
B_GREEN="${GREEN}${BOLD}"
B_YELLOW="${YELLOW}${BOLD}"
B_BLUE="${BLUE}${BOLD}"
B_PURPLE="${PURPLE}${BOLD}"
B_CYAN="${CYAN}${BOLD}"
B_WHITE="${WHITE}${BOLD}"

# Cool borders
TOP="${B_BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
MID="${B_BLUE}╠══════════════════════════════════════════════════════════════╣${NC}"
BOT="${B_BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
LINE="${B_BLUE}║${NC}                                                              ${B_BLUE}║${NC}"

# Fancy header
print_header() {
    echo -e "$TOP"
    echo -e "$LINE"
    printf "${B_BLUE}║${NC}   ${B_PURPLE}${BOLD}%52s${NC}   ${B_BLUE}║${NC}\n" "$1"
    echo -e "$LINE"
    echo -e "$BOT\n"
}

# Status with cool icons
print_status() {
    echo -e "      ${B_YELLOW}⏳ ${BOLD}$1...${NC}"
}
print_success() {
    echo -e "      ${B_GREEN}✅ ${BOLD}$1${NC}"
}
print_error() {
    echo -e "      ${B_RED}❌ ${BOLD}$1${NC}"
}
print_info() {
    echo -e "      ${B_CYAN}ℹ️ ${BOLD}$1${NC}"
}

check_success() {
    if [ $? -eq 0 ]; then
        print_success "$1"
    else
        print_error "$2"
        return 1
    fi
}

# Ultimate welcome banner with full color + bold
clear
echo -e "${B_BLUE}
╔════════════════════════════════════════════════════════════════════════════════════╗
║                                                                                    ║
║   ${B_PURPLE}██████╗ ████████╗███████╗██████╗  █████╗  ██████╗████████╗   ${B_BLUE}║
║   ${B_PURPLE}██╔══██╗╚══██╔══╝██╔════╝██╔══██╗██╔══██╗██╔════╝╚══██╔══╝   ${B_BLUE}║
║   ${B_PURPLE}██████╔╝   ██║   █████╗  ██████╔╝███████║██║        ██║      ${B_BLUE}║
║   ${B_PURPLE}██╔═══╝    ██║   ██╔══╝  ██╔══██╗██╔══██║██║        ██║      ${B_BLUE}║
║   ${B_PURPLE}██║        ██║   ███████╗██║  ██║██║  ██║╚██████╗   ██║      ${B_BLUE}║
║   ${B_PURPLE}╚═╝        ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝ ╚═════╝   ╚═╝      ${B_BLUE}║
║                                                                                    ║
║            ${B_WHITE}${BOLD}PTERODACTYL WINGS SETUP SCRIPT${B_BLUE}                ║
║                   ${B_CYAN}${BOLD}Powered by AlexxP62${B_BLUE}                     ║
║                                                                                    ║
╚════════════════════════════════════════════════════════════════════════════════════╝${NC}
"

echo -e "      ${B_CYAN}${BOLD}✨ Script créé et maintenu par AlexxP62 ✨${NC}"
echo -e "      ${B_PURPLE}${BOLD}📩 Assistance Discord : https://discord.gg/steamunlocker${NC}\n"

if [ "$EUID" -ne 0 ]; then
    print_error "Ce script doit être exécuté en tant que root ! Utilisez sudo."
    exit 1
fi

print_header "🚀 DÉBUT DE L'INSTALLATION 🚀"

# 1. Docker
print_header "INSTALLATION DE DOCKER"
print_status "Installation de Docker"
curl -sSL https://get.docker.com/ | CHANNEL=stable bash
check_success "Docker installé"

print_status "Démarrer le service Docker"
sudo systemctl enable --now docker > /dev/null 2>&1
check_success "Service Docker démarré"

# 2. GRUB
print_header "⚙️ OPTIMISATION DU SYSTÈME"
if [ -f "/etc/default/grub" ]; then
    print_status "Application des paramètres GRUB requis"
    sudo sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT=.*/GRUB_CMDLINE_LINUX_DEFAULT="swapaccount=1"/' /etc/default/grub
    sudo update-grub > /dev/null 2>&1
    check_success "GRUB optimisé !" "Échec de la mise à jour de GRUB"
else
    print_info "Configuration GRUB introuvable - ignorer"
fi

# 3. Wings
print_header "🦅 INSTALLATION PTERODACTYL WINGS"
print_status "Création du répertoire de configuration"
sudo mkdir -p /etc/pterodactyl
check_success "Répertoire créé" "Échec de la création du répertoire"

print_status "Architecture du système de détection"
ARCH=$(uname -m)
if [ "$ARCH" == "x86_64" ]; then
    ARCH="amd64"
elif [ "$ARCH" == "aarch64" ]; then
    ARCH="arm64"
else
    print_error "Architecture non prise en charge : $ARCH"
    exit 1
fi
print_success "Détecté : ${B_WHITE}$ARCH${NC}"

print_status "Téléchargement du dernier binaire Wings"
curl -L -o /usr/local/bin/wings "https://github.com/pterodactyl/wings/releases/latest/download/wings_linux_$ARCH" > /dev/null 2>&1
check_success "Wings téléchargées !" "Échec du téléchargement"

print_status "Définition des autorisations d'exécution"
sudo chmod u+x /usr/local/bin/wings
check_success "Autorisations appliquées" "Erreur d'autorisation"

# 4. Service
print_header "🔧 CONFIGURATION DU SERVICE SYSTEMD"
print_status "Création du fichier wings.service"
sudo tee /etc/systemd/system/wings.service > /dev/null <<EOF
[Unit]
Description=Pterodactyl Wings Daemon
After=docker.service
Requires=docker.service

[Service]
User=root
WorkingDirectory=/etc/pterodactyl
LimitNOFILE=4096
ExecStart=/usr/local/bin/wings
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
check_success "Fichier de service créé" "Échec de la création du service"

print_status "Rechargement du deamon systemd"
sudo systemctl daemon-reload
check_success "Daemon rechargé !" "Échec du rechargement"

print_status "Activation des Wings au démarrage"
sudo systemctl enable wings
check_success "Wings démarrera au démarrage !" "Échec de l'activation"

# 5. SSL
print_header "🔒 GÉNÉRATION D'UN CERTIFICAT SSL"
print_status "Création du répertoire des certificats"
sudo mkdir -p /etc/certs/wing
cd /etc/certs/wing

print_status "Génération d'un certificat auto-signé (10 ans)"
sudo openssl req -new -newkey rsa:4096 -days 3650 -nodes -x509 \
  -subj "/CN=localhost" -keyout privkey.pem -out fullchain.pem > /dev/null 2>&1
check_success "Certificat SSL prêt !" "Échec de la génération du certificat"

# 6. wing helper
print_header "🛠️ INSTALLATION DE LA COMMANDE D'AIDE « wing »"
print_status "Déploiement de l'assistant de commande rapide"
sudo tee /usr/local/bin/wing > /dev/null <<'EOF'
#!/bin/bash
echo -e "\033[0;95m\033[1m
╔════════════════════════════════════════════════════╗
║             ${B_WHITE}COMMANDES RAPIDES WINGS${PURPLE}                ║
╚════════════════════════════════════════════════════╝
\033[0m"
echo
echo -e "\033[0;96m\033[1m🚀 Démarrer Wings :${NC}       \033[0;92m\033[1msudo systemctl start wings\033[0m"
echo -e "\033[0;96m\033[1m📊 Statut :${NC}            \033[0;92m\033[1msudo systemctl status wings\033[0m"
echo -e "\033[0;96m\033[1m📜 Journaux en direct :${NC}         \033[0;92m\033[1mjournalctl -u wings -f\033[0m"
echo
echo -e "\033[0;93m\033[1m⚠️  Important : mappez le port 8080 → 443 dans les paramètres du nœud !\033[0m"
echo
echo -e "\033[0;94m\033[1m🎧 Assistance Discord :${NC} https://discord.gg/steamunlocker\033[0m"
echo
EOF
sudo chmod +x /usr/local/bin/wing
check_success "Commande « wing » installée !" "Échec de la création de l'assistant"

# Complete message
print_header "🎉 INSTALLATION TERMINÉE ! 🎉"
echo -e "${B_GREEN}      🦅 Pterodactyl Wings est entièrement installé et prêt à voler !${NC}\n"
echo -e "${B_WHITE}      📋 Prochaines étapes :${NC}"
echo -e " ${B_CYAN}      • Utilisez la configuration automatique ci-dessous ou modifiez la configuration manuellement.${NC}"
echo -e " ${B_CYAN}      • Démarrer Wings :${B_GREEN} sudo systemctl start wings${NC}"
echo -e " ${B_CYAN}      • Aide rapide à tout moment :${B_GREEN} wing${NC}\n"

# Auto-config
echo -e "${B_PURPLE}      🔧 Configurer automatiquement Wings maintenant ?${NC}"
read -p "$(echo -e "${B_YELLOW}      [y/N]: ${NC}")" AUTO_CONFIG
if [[ "$AUTO_CONFIG" =~ ^[Yy]$ ]]; then
    print_header "⚡ CONFIGURATION AUTOMATIQUE ⚡"
    echo -e "${B_YELLOW}      🔑 Entrez les détails de votre nœud à partir du Panneau → Nœuds → Configuration :${NC}\n"
    read -p "$(echo -e "${B_CYAN}      UUID:${NC} ")" UUID
    read -p "$(echo -e "${B_CYAN}      Token ID:${NC} ")" TOKEN_ID
    read -p "$(echo -e "${B_CYAN}      Token:${NC} ")" TOKEN
    read -p "$(echo -e "${B_CYAN}      Panel URL[](https://...):${NC} ")" REMOTE

    print_status "Enregistrement de la configuration"
    sudo tee /etc/pterodactyl/config.yml > /dev/null <<CFG
debug: false
uuid: ${UUID}
token_id: ${TOKEN_ID}
token: ${TOKEN}
api:
  host: 0.0.0.0
  port: 8080
  ssl:
    enabled: true
    cert: /etc/certs/wing/fullchain.pem
    key: /etc/certs/wing/privkey.pem
system:
  data: /var/lib/pterodactyl/volumes
  sftp:
    bind_port: 2022
remote: '${REMOTE}'
CFG
    check_success "Configuration enregistrée avec succès !" "Échec de l'enregistrement de la configuration"

    print_status "Lancement des Wings"
    sudo systemctl start wings
    check_success "Wings est désormais disponible ! 🦅" "Échec du démarrage de Wings"

    echo -e "\n${B_GREEN}      ✅ Configuration automatique terminée !${NC}"
    echo -e "${B_YELLOW}      Vérifier le statut :${NC} ${B_GREEN}systemctl status wings${NC}"
    echo -e "${B_YELLOW}      Afficher les journaux :${NC} ${B_GREEN}journalctl -u wings -f${NC}\n"
else
    echo -e "\n${B_YELLOW}      ⚠️ Configuration automatique ignorée${NC}"
    echo -e "${B_YELLOW}      Étapes manuelles :${NC}"
    echo -e " ${B_GREEN}      1. Modifiez le fichier /etc/pterodactyl/config.yml avec les informations relatives à votre nœud.${NC}"
    echo -e " ${B_GREEN}      2. Exécutez : sudo systemctl start wings${NC}\n"
fi

# Final epic footer
echo -e "${B_BLUE}
╔══════════════════════════════════════════════════════════════╗
║                                                              ║
║         ${B_WHITE}${BOLD}Merci d'utiliser le script Wings de AlexxP62 !${B_BLUE}         ║
║     ${B_PURPLE}${BOLD}https://discord.gg/steamunlocker${B_BLUE}     ║
║                                                              ║
╚══════════════════════════════════════════════════════════════╝${NC}"
