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

clear

# Futuristic Header

echo -e "${NEON_PURPLE}${BOLD}             NEXT GEN ULTRA EDITION - 2025${RESET}"

echo -e "${GLOW}           Seamless • Zero-Downtime • Future-Proof${RESET}"

echo -e "${DIM}      Discord: https://discord.gg/steamunlocker${RESET}"

echo -e "${NEON_BLUE}══════════════════════════════════════════════════════════${RESET}\n"

# Status Functions

progress() { echo -e "${NEON_GREEN}${BOLD}➤ $1${RESET}"; }

success() { echo -e "${GREEN}${BOLD}✓ $1${RESET}"; }

warning() { echo -e "${YELLOW}${BOLD}! $1${RESET}"; }

error() { echo -e "${RED}${BOLD}✘ $1${RESET}"; }

# Root Check

if [ "$EUID" -ne 0 ]; then

    error "Ce script doit être exécuté en tant que root (utilisez sudo)."

    exit 1

fi

PANEL_DIR="/var/www/pterodactyl"

if [ ! -d "$PANEL_DIR" ]; then

    error "Répertoire du Panel Pterodactyl introuvable à l'adresse $PANEL_DIR"

    exit 1

fi

progress "Navigation vers le répertoire des panneaux..."

cd "$PANEL_DIR"

success "Prêt dans $PANEL_DIR"

progress "Activation du mode maintenance..."

php artisan down >/dev/null 2>&1

success "Le Panel est désormais en mode maintenance."

progress "Téléchargement de la dernière version du Panel Pterodactyl..."

curl -L https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz | tar -xzv >/dev/null 2>&1

success "Dernière version téléchargée et extraite"

progress "Définition des autorisations de stockage..."

chmod -R 755 storage/* bootstrap/cache >/dev/null 2>&1

success "Autorisations mises à jour"

progress "Installation/mise à jour des dépendances Composer..."

composer install --no-dev --optimize-autoloader --quiet

success "Dépendances installées"

progress "Effacement des vues et configurations mises en cache..."

php artisan view:clear >/dev/null 2>&1

php artisan config:clear >/dev/null 2>&1

success "Caches effacées"

progress "Running database migrations..."

php artisan migrate --seed --force >/dev/null 2>&1

success "Migrations terminées"

progress "Correction de la propriété du fichier..."

chown -R www-data:www-data "$PANEL_DIR" >/dev/null 2>&1

success "Propriétaire défini sur www-data"

progress "Redémarrage des travailleurs de la file d'attente..."

php artisan queue:restart >/dev/null 2>&1

success "Les travailleurs de la file d'attente ont redémarré"

progress "Désactivation du mode maintenance..."

php artisan up >/dev/null 2>&1

success "Le Panel est de nouveau en ligne !"

# Epic Completion Screen

clear

echo -e "${NEON_PURPLE}${BOLD}       ✨ MISE À JOUR DU PANNEAU TERMINÉE ✨${RESET}\n"

echo -e "${GLOW}${BOLD}╔═══════════════════════════════════════════════════════════════════════════╗${RESET}"

echo -e "${CYAN}${BOLD}   Votre Panel Pterodactyl fonctionne désormais avec la dernière version !${RESET}"

echo -e "${GLOW}${BOLD}╚═══════════════════════════════════════════════════════════════════════════╝${RESET}\n"

echo -e "${YELLOW}${BOLD}📋 Résumé de la mise à jour :${RESET}"

echo -e "   ${NEON_GREEN}•${RESET} Mode maintenance géré automatiquement"

echo -e "   ${NEON_GREEN}•${RESET} Derniers fichiers de Panel déployés"

echo -e "   ${NEON_GREEN}•${RESET} Autorisations et propriété corrigées"

echo -e "   ${NEON_GREEN}•${RESET} Dépendances du compositeur mises à jour"

echo -e "   ${NEON_GREEN}•${RESET} Caches effacées"

echo -e "   ${NEON_GREEN}•${RESET} Base de données migrée en toute sécurité"

echo -e "   ${NEON_GREEN}•${RESET} Les travailleurs de la file d'attente ont redémarré\n"

echo -e "${YELLOW}${BOLD}🚀 Prochaines étapes :${RESET}"

echo -e "   ${NEON_GREEN}•${RESET} Accédez à votre Panel de configuration et vérifiez que tout fonctionne correctement."

echo -e "   ${NEON_GREEN}•${RESET} Consultez la zone d'administration pour connaître les nouvelles fonctionnalités/le journal des modifications."

echo -e "   ${NEON_GREEN}•${RESET} Surveillez les serveurs et les journaux pour détecter tout problème.\n"

echo -e "${DIM}Discord : https://discord.gg/steamunlocker${RESET}\n"

echo -e "${GLOW}${BOLD}Profitez d'une expérience améliorée ! 🦅✨${RESET}"

echo -e "\n${YELLOW}Appuyez sur Entrée pour quitter...${RESET}"

read -r
