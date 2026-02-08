set -e

# Next-Gen Color Theme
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

# Futuristic ASCII Header
echo -e "${NEON_PURPLE}${BOLD}             NEXT GEN ULTRA EDITION - 2025${RESET}"
echo -e "${GLOW}       Automatisation transparente, rapide et évolutive${RESET}"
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

TARGET_DIR="/var/www/pterodactyl"
TEMP_REPO="/tmp/alexxp62"

progress "Préparation de l'environnement..."

# Clean old temp
rm -rf "$TEMP_REPO" >/dev/null 2>&1

# Create target
mkdir -p "$TARGET_DIR"

progress "Téléchargement du plan Nebula depuis le référentiel..."
git clone https://github.com/AlexxP62/Vps.git "$TEMP_REPO" >/dev/null 2>&1 || {
    error "Échec de la clonage du référentiel. Vérifiez votre connexion Internet ou l'URL du référentiel."
    exit 1
}
success "Référentiel téléchargé !"

SOURCE_FILE="$TEMP_REPO/nebula.blueprint"

if [ ! -f "$SOURCE_FILE" ]; then
    error "nebula.blueprint introuvable dans le référentiel !"
    rm -rf "$TEMP_REPO"
    exit 1
fi

progress "Déploiement de nebula.blueprint sur le Panel..."
mv "$SOURCE_FILE" "$TARGET_DIR/" && success "Blueprint déployé sur $TARGET_DIR"
rm -rf "$TEMP_REPO"
success "Cleanup complete!"

progress "Vérification du framework Blueprint..."
if command -v blueprint >/dev/null 2>&1; then
    success "Outil Blueprint détecté !"
else
    warning "Outil Blueprint introuvable. Installation en cours..."
    curl -sSL https://blueprint.zip/install.sh | bash
    if command -v blueprint >/dev/null 2>&1; then
        success "Le plan a été installé avec succès !"
    else
        error "Échec de l'installation de l'outil Blueprint."
        exit 1
    fi
fi

progress "Exécution du plan Nebula (cela peut prendre un moment)..."
cd "$TARGET_DIR"

# Run with output visible for user feedback
blueprint -i nebula.blueprint || {
    error "Échec de l'exécution du plan. Vérifiez les journaux ou la compatibilité."
    exit 1
}

success "Le projet Nebula a été mené à bien !"

# Epic Completion Screen
clear

echo -e "${NEON_PURPLE}${BOLD}       ✨ INSTALLATION DE NEBULA TERMINÉE ✨${RESET}\n"

echo -e "${GLOW}${BOLD}╔══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${CYAN}${BOLD}   Blueprint File:${RESET} ${WHITE}${UNDERLINE}${TARGET_DIR}/nebula.blueprint${RESET}"
echo -e "${GLOW}${BOLD}╚══════════════════════════════════════════════════════════╝${RESET}\n"

echo -e "${YELLOW}${BOLD}🚀 Prochaines étapes :${RESET}"
echo -e "   ${NEON_GREEN}•${RESET} Vider le cache : ${BOLD}php artisan view:clear && php artisan config:clear${RESET}"
echo -e "   ${NEON_GREEN}•${RESET} Réinitialiser la file d'attente : ${BOLD}php artisan queue:restart${RESET}"
echo -e "   ${NEON_GREEN}•${RESET} Actualiser le panneau dans le navigateur (Ctrl+Maj+R pour une actualisation complète)"
echo -e "   ${NEON_GREEN}•${RESET} Profitez du superbe thème Nebula !${RESET}\n"

warning "Sauvegardez toujours votre Panel avant d'installer des extensions !"

echo -e "${DIM}Discord: https://discord.gg/steamunlocker${RESET}\n"

echo -e "${GLOW}${BOLD}Votre panneau Pterodactyl brille désormais de mille feux grâce à Nebula ! 🌌✨${RESET}"
echo -e "\n${YELLOW}Appuyez sur Entrée pour quitter...${RESET}"
read -r
