set -e

# Next-Gen Neon Color Theme

RESET="\e[0m"

BOLD="\e[1m"

DIM="\e[2m"

UNDERLINE="\e[4m"

CYAN="\e[96m"

BLUE="\e[94m"

PURPLE="\e[95m"

GREEN="\e[92m"

YELLOW="\e[93m"

RED="\e[91m"

WHITE="\e[97m"

NEON_GREEN="\e[38;5;82m"

NEON_PURPLE="\e[38;5;165m"

NEON_BLUE="\e[38;5;75m"

GLOW="\e[38;5;51m"

DANGER="\e[38;5;196m"

clear

# Epic Warning Header


echo -e "${DANGER}${BOLD}                ⚡ DÉSINSTALLATEUR DANGEREUX ⚡${RESET}"

echo -e "${NEON_PURPLE}${BOLD}                NEXT GEN ULTRA EDITION - 2026${RESET}"

echo -e "${GLOW}           Irréversible • Rapide • Suppression complète${RESET}"

echo -e "${DIM}      Discord: https://discord.gg/steamunlocker${RESET}"

echo -e "${NEON_BLUE}══════════════════════════════════════════════════════════${RESET}\n"

# Status Functions

progress() { echo -e "${NEON_GREEN}${BOLD}➤ $1${RESET}"; }

success() { echo -e "${GREEN}${BOLD}✓ $1${RESET}"; }

warning() { echo -e "${YELLOW}${BOLD}! $1${RESET}"; }

danger() { echo -e "${DANGER}${BOLD}⚠ $1${RESET}"; }

error() { echo -e "${RED}${BOLD}✘ $1${RESET}"; }

# Confirmation with style

confirm_action() {

    local message="$1"

    echo -e "\n${DANGER}${BOLD}ZONE DANGEREUSE${RESET}"

    echo -e "${YELLOW}${BOLD}   $message${RESET}\n"

    read -p $'\e[93m\e[1m   Êtes-vous ABSOLUMENT sûr ? Tapez « YES » pour continuer : \e[0m' -r REPLY

    echo

    if [[ "$REPLY" == "YES" ]]; then

        return 0

    else

        echo -e "${GREEN}${BOLD}   Opération annulée en toute sécurité.${RESET}\n"

        return 1

    fi

}

# Cleanup Nginx

cleanup_nginx() {

    progress "Nettoyage des configurations Nginx de Pterodactyl..."

    rm -f /etc/nginx/sites-enabled/pterodactyl.conf 2>/dev/null && success "Suppression de la configuration des sites activés"

    rm -f /etc/nginx/sites-available/pterodactyl.conf 2>/dev/null && success "Suppression de la configuration des sites disponibles"

    rm -f /etc/nginx/conf.d/pterodactyl.conf 2>/dev/null && success "Suppression de la configuration conf.d"

    

    if command -v nginx >/dev/null 2>&1; then

        systemctl restart nginx >/dev/null 2>&1 && success "Nginx redémarré"

    fi

}

# Uninstall Panel

uninstall_panel() {

    echo -e "${NEON_PURPLE}${BOLD}╔═══════════════════════════════════════════════╗${RESET}"

    echo -e "${NEON_PURPLE}${BOLD}║     DÉSINSTALLATION DU PANEL PTERODACTYL      ║${RESET}"

    echo -e "${NEON_PURPLE}${BOLD}╚═══════════════════════════════════════════════╝${RESET}\n"

    if ! confirm_action "Cela supprimera DEFINITIVEMENT le panneau, la base de données et tous les serveurs."; then

        return

    fi

    progress "Arrêt du travailleur de file d'attente..."

    systemctl stop pteroq.service 2>/dev/null || true

    systemctl disable pteroq.service 2>/dev/null || true

    rm -f /etc/systemd/system/pteroq.service

    systemctl daemon-reload

    success "Ouvrier de file d'attente supprimé"

    progress "Suppression de la tâche cron..."

    (crontab -l 2>/dev/null | grep -v '/var/www/pterodactyl/artisan schedule:run') | crontab - 2>/dev/null || true

    success "Tâche Cron supprimée"

    progress "Suppression des fichiers du Panel..."

    rm -rf /var/www/pterodactyl

    success "Répertoire des panneaux supprimé"

    progress "Suppression de la base de données et de l'utilisateur..."

    mysql -e "DROP DATABASE IF EXISTS panel;" 2>/dev/null || true

    mysql -e "DROP USER IF EXISTS 'pterodactyl'@'127.0.0.1';" 2>/dev/null || true

    mysql -e "FLUSH PRIVILEGES;" 2>/dev/null || true

    success "Base de données nettoyée"

    cleanup_nginx

    echo -e "\n${GREEN}${BOLD}✓ Pterodactyl Panel complètement désinstallé !${RESET}\n"

}

# Uninstall Wings

uninstall_wings() {

    echo -e "${NEON_PURPLE}${BOLD}╔════════════════════════════════════════════════╗${RESET}"

    echo -e "${NEON_PURPLE}${BOLD}║      DÉSINSTALLATION DES WINGS PTERODACTYL     ║${RESET}"

    echo -e "${NEON_PURPLE}${BOLD}╚════════════════════════════════════════════════╝${RESET}\n"

    if ! confirm_action "Cela supprimera DEFINITIVEMENT Wings et toutes les données/volumes du serveur."; then

        return

    fi

    progress "Arrêt du service Wings..."

    systemctl stop wings 2>/dev/null || true

    systemctl disable wings 2>/dev/null || true

    rm -f /etc/systemd/system/wings.service

    systemctl daemon-reload

    success "Service Wings supprimé"

    progress "Suppression des données Wings..."

    rm -rf /etc/pterodactyl /var/lib/pterodactyl /var/log/pterodactyl

    rm -f /usr/local/bin/wings /usr/local/bin/wing

    success "Tous les fichiers Wings supprimés"

    echo -e "\n${GREEN}${BOLD}✓ Wings pterodactyl complètement désinstallées !${RESET}\n"

}

# Uninstall Both

uninstall_both() {

    echo -e "${DANGER}${BOLD}╔══════════════════════════════════════════════════════╗${RESET}"

    echo -e "${DANGER}${BOLD}║         OPTION NUCLÉAIRE : PANEL + WINGS             ║${RESET}"

    echo -e "${DANGER}${BOLD}╚══════════════════════════════════════════════════════╝${RESET}\n"

    if ! confirm_action "Cela EFFACERA TOUT : panneau, ailes, bases de données, serveurs."; then

        return

    fi

    uninstall_panel

    uninstall_wings

    echo -e "${GREEN}${BOLD}✓ Le système Pterodactyl complet a été détruit.${RESET}\n"

}

# Menu

show_menu() {

    clear

    echo -e "${DANGER}${BOLD}                DÉSINSTALLATEUR DE PTERODACTYL${RESET}"

    echo -e "${NEON_PURPLE}${BOLD}                  NEXT GEN ULTRA EDITION${RESET}\n"

    echo -e "${GLOW}${BOLD}╔══════════════════════════════════════════════════╗${RESET}"

    echo -e "${CYAN}${BOLD}   Sélectionnez l'option de suppression :${RESET}"

    echo -e "${GLOW}${BOLD}╠══════════════════════════════════════════════════╣${RESET}"

    echo -e "${YELLOW}   ${GREEN}${BOLD}1)${RESET} ${WHITE}Désinstaller uniquement le Panel${RESET}"

    echo -e "${YELLOW}   ${GREEN}${BOLD}2)${RESET} ${WHITE}Désinstaller Wings uniquement${RESET}"

    echo -e "${YELLOW}   ${GREEN}${BOLD}3)${RESET} ${WHITE}Désinstaller Panel + Wings (NucleaDésinstaller Panel + Wings (Nucléaire)${RESET}"

    echo -e "${YELLOW}   ${RED}${BOLD}0)${RESET} ${WHITE}Quitter le programme de désinstallation${RESET}"

    echo -e "${GLOW}${BOLD}╚══════════════════════════════════════════════════╝${RESET}\n"

    danger "Toutes les actions sont IRRÉVERSIBLES. Les données seront définitivement supprimées !"

    echo -e "${DIM}Discord: https://discord.gg/steamunlocker${RESET}\n"

}

# Main Loop

while true; do

    show_menu

    read -p $'\e[93m\e[1mChoisissez l\'option [0-3]: \e[0m' choice

    echo

    case $choice in

        1) uninstall_panel ;;

        2) uninstall_wings ;;

        3) uninstall_both ;;

        0) 

            echo -e "${GREEN}${BOLD}Quitter le programme de désinstallation en toute sécurité. Au revoir !${RESET}\n"

            exit 0

            ;;

        *) 

            error "Choix invalide ! Veuillez sélectionner 0–3."

            sleep 2

            ;;

    esac

    echo -e "${YELLOW}Appuyez sur Entrée pour revenir au menu...${RESET}"

    read -r

done
