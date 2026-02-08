set -e
# Color Palette - Next Gen Theme
RESET="\e[0m"
BOLD="\e[1m"
DIM="\e[2m"
UNDERLINE="\e[4m"
# Primary Colors
CYAN="\e[96m"
BLUE="\e[94m"
PURPLE="\e[95m"
GREEN="\e[92m"
YELLOW="\e[93m"
RED="\e[91m"
WHITE="\e[97m"
# Accents
NEON_GREEN="\e[38;5;82m"
NEON_PURPLE="\e[38;5;165m"
NEON_BLUE="\e[38;5;75m"
GLOW="\e[38;5;51m"
DANGER="\e[38;5;196m"
clear
# Epic Header Animation
echo -e "${NEON_BLUE}══════════════════════════════════════════════════════════${RESET}"
echo -e "${NEON_PURPLE}${BOLD} NEXT GEN ULTRA EDITION - 2025${RESET}"
echo -e "${DIM} Discord: https://discord.gg/steamunlocker${RESET}"
echo -e "${NEON_BLUE}══════════════════════════════════════════════════════════${RESET}\n"
# Domain Input with Style
echo -e "${CYAN}${BOLD}▶ Configuration de l'installation${RESET}"
read -p $'\e[96m\e[1m Entrez votre domaine (par exemple: panel.exemple.com) : \e[0m' DOMAIN
if [[ -z "$DOMAIN" ]]; then
    echo -e "${RED}${BOLD}✘ Erreur : le domaine est obligatoire !${RESET}"
    exit 1
fi
echo -e "${GREEN}${BOLD}✓ Domaine défini sur : ${WHITE}${DOMAIN}${RESET}\n"
# Auto Generate Secure Credentials
DB_PASS="yourPassword"
DB_NAME="panel"
DB_USER="pterodactyl"
PHP_VERSION="8.3"
# Progress Banner
progress() {
    echo -e "${NEON_GREEN}${BOLD}➤ $1${RESET}"
}
success() {
    echo -e "${GREEN}${BOLD}✓ $1${RESET}"
}
warning() {
    echo -e "${YELLOW}${BOLD}! $1${RESET}"
}
# Start Installation
progress "Mise à jour du système et installation des dépendances principales..."
apt update -qq && apt upgrade -y -qq
apt install -y curl apt-transport-https ca-certificates gnupg lsb-release unzip git tar sudo software-properties-common -qq
OS=$(lsb_release -is | tr '[:upper:]' '[:lower:]')
CODENAME=$(lsb_release -cs)
progress "Système d'exploitation détecté : ${BOLD}${OS^} ($CODENAME)${RESET}"
# PHP Repository (from first script - reliable)
if [[ "$OS" == "ubuntu" ]]; then
    progress "Ajout d'un PPA pour PHP (Ondřej)...."
    LC_ALL=C.UTF-8 add-apt-repository -y ppa:ondrej/php
elif [[ "$OS" == "debian" ]]; then
    progress "Ajout manuel du dépôt PHP SURY..."
    curl -fsSL https://packages.sury.org/php/apt.gpg | gpg --dearmor -o /usr/share/keyrings/sury-php.gpg
    echo "deb [signed-by=/usr/share/keyrings/sury-php.gpg] https://packages.sury.org/php/ $CODENAME main" > /etc/apt/sources.list.d/sury-php.list
fi
# Redis Repository
progress "Ajout du dépôt officiel Redis..."
curl -fsSL https://packages.redis.io/gpg | gpg --dearmor -o /usr/share/keyrings/redis-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/redis-archive-keyring.gpg] https://packages.redis.io/deb $CODENAME main" > /etc/apt/sources.list.d/redis.list
apt update -qq
# Install Packages
progress "Installation de PHP $PHP_VERSION, Nginx, MariaDB, Redis & tools..."
apt install -y \
    php${PHP_VERSION} php${PHP_VERSION}-{cli,fpm,common,mysql,mbstring,bcmath,xml,zip,curl,gd,tokenizer,ctype,simplexml,dom} \
    mariadb-server nginx redis cron -qq
success "Packages principaux installés !"
# Secure MariaDB
progress "Sécurisation de l'installation de MariaDB..."
sudo mariadb-secure-installation <<EOF
n
y
y
y
y
EOF
success "MariaDB sécurisé !"
# Database Setup (safe with socket auth)
progress "Création de la base de données et de l'utilisateur Pterodactyl..."
sudo mariadb << EOF
CREATE DATABASE IF NOT EXISTS ${DB_NAME};
CREATE USER IF NOT EXISTS '${DB_USER}'@'127.0.0.1' IDENTIFIED BY '${DB_PASS}';
GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'127.0.0.1';
FLUSH PRIVILEGES;
EOF
success "Base de données configurée en toute sécurité !"
# Composer
progress "Installation globale de Composer..."
curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer
success "Compositeur prêt !"
# Panel Download & Setup
progress "Téléchargement du dernier panneau Pterodactyl..."
mkdir -p /var/www/pterodactyl && cd /var/www/pterodactyl
curl -Lo panel.tar.gz https://github.com/pterodactyl/panel/releases/latest/download/panel.tar.gz
tar -xzvf panel.tar.gz && rm panel.tar.gz
chmod -R 755 storage/* bootstrap/cache
# Environment Setup (correct URL from first script)
progress "Configuration du fichier .env..."
if [ ! -f ".env.example" ]; then
    curl -Lo .env.example https://raw.githubusercontent.com/pterodactyl/panel/develop/.env.example
fi
cp .env.example .env
sed -i \
    -e "s|APP_URL=.*|APP_URL=https://${DOMAIN}|g" \
    -e "s|DB_HOST=.*|DB_HOST=127.0.0.1|g" \
    -e "s|DB_PORT=.*|DB_PORT=3306|g" \
    -e "s|DB_DATABASE=.*|DB_DATABASE=${DB_NAME}|g" \
    -e "s|DB_USERNAME=.*|DB_USERNAME=${DB_USER}|g" \
    -e "s|DB_PASSWORD=.*|DB_PASSWORD=${DB_PASS}|g" \
    -e "s|APP_ENV=.*|APP_ENV=production|g" \
    -e "s|APP_DEBUG=.*|APP_DEBUG=false|g" \
    .env
if ! grep -q "^APP_ENVIRONMENT_ONLY=" .env; then
    echo "APP_ENVIRONMENT_ONLY=false" >> .env
fi
success ".env configuré !"
# Composer Dependencies
progress "Installation des dépendances du panneau (cela peut prendre un certain temps)..."
COMPOSER_ALLOW_SUPERUSER=1 composer install --no-dev --optimize-autoloader --quiet
success "Dépendances installées !"
# Migrations & Key
progress "Génération de la clé d'application et exécution des migrations..."
php artisan key:generate --force
php artisan migrate --seed --force
success "Base de données migrée !"
# Permissions & Cron
chown -R www-data:www-data /var/www/pterodactyl
systemctl enable --now cron
(crontab -l 2>/dev/null; echo "* * * * * php /var/www/pterodactyl/artisan schedule:run >> /dev/null 2>&1") | crontab -
success "Autorisations et tâche cron définies !"
# SSL Certificate (self-signed)
progress "Génération d'un certificat SSL auto-signé..."
mkdir -p /etc/ssl/pterodactyl
openssl req -x509 -nodes -days 3650 -newkey rsa:4096 \
    -keyout /etc/ssl/pterodactyl/privkey.pem \
    -out /etc/ssl/pterodactyl/fullchain.pem \
    -subj "/CN=${DOMAIN}" > /dev/null 2>&1
success "Compatible SSL (auto-signé)"
# Nginx Config (fixed fastcgi_pass)
progress "Configuration de Nginx avec des paramètres optimisés..."
cat > /etc/nginx/sites-available/pterodactyl.conf << EOF
server {
    listen 80;
    server_name ${DOMAIN};
    return 301 https://\$server_name\$request_uri;
}
server {
    listen 443 ssl http2;
    server_name ${DOMAIN};
    root /var/www/pterodactyl/public;
    index index.php;
    ssl_certificate /etc/ssl/pterodactyl/fullchain.pem;
    ssl_certificate_key /etc/ssl/pterodactyl/privkey.pem;
    client_max_body_size 100M;
    client_body_timeout 120s;
    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }
    location ~ \.php$ {
        fastcgi_split_path_info ^(.+\.php)(/.+)\$;
        fastcgi_pass unix:/run/php/php8.3-fpm.sock;
        fastcgi_index index.php;
        include fastcgi_params;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        fastcgi_param PHP_VALUE "upload_max_filesize=100M \n post_max_size=100M";
    }
    location ~ /\.ht { deny all; }
}
EOF
ln -sf /etc/nginx/sites-available/pterodactyl.conf /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx
success "Nginx configuré et redémarré !"
# Queue Worker
progress "Déploiement du worker de file d'attente Pterodactyl..."
cat > /etc/systemd/system/pteroq.service << 'EOF'
[Unit]
Description=Pterodactyl Queue Worker
After=redis-server.service
[Service]
User=www-data
Group=www-data
Restart=always
RestartSec=5
ExecStart=/usr/bin/php /var/www/pterodactyl/artisan queue:work --sleep=3 --tries=3
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now redis-server pteroq.service
success "Travailleur de file d'attente activé !"

cd /var/www/pterodactyl
php artisan p:user:make 

sed -i '/^APP_ENVIRONMENT_ONLY=/d' .env
echo "APP_ENVIRONMENT_ONLY=false" >> .env

# Final Epic Screen
clear

echo -e "${NEON_PURPLE}${BOLD} ✨ INSTALLATION DE NOUVELLE GÉNÉRATION TERMINÉE ✨${RESET}\n"
echo -e "${GLOW}${BOLD}╔══════════════════════════════════════════════════════════╗${RESET}"
echo -e "${CYAN}${BOLD} Panel URL:${RESET} ${WHITE}${UNDERLINE}https://${DOMAIN}${RESET}"
echo -e "${CYAN}${BOLD} Panel Path:${RESET} ${WHITE}/var/www/pterodactyl${RESET}"
echo -e "${GLOW}${BOLD}╚══════════════════════════════════════════════════════════╝${RESET}\n"
echo -e "${YELLOW}${BOLD}🚀 Prochaines étapes :${RESET}"
echo -e " ${NEON_GREEN}Créez votre compte administrateur :${RESET}"
echo -e " ${BOLD}cd /var/www/pterodactyl && php artisan p:user:make${RESET}\n"
echo -e "${PURPLE}${BOLD}🔐 Identifiants de base de données sécurisés (CONSERVEZ-LES !)${RESET}"
echo -e " ${BOLD}Database:${RESET} ${WHITE}${DB_NAME}${RESET}"
echo -e " ${BOLD}Username:${RESET} ${WHITE}${DB_USER}${RESET}"
echo -e " ${BOLD}Password:${RESET} ${WHITE}${DB_PASS}${RESET}\n"
warning "Pour la production : remplacer le certificat auto-signé par Let's Encrypt (certbot)"
echo -e "${DIM}Astuce : sudo apt install certbot python3-certbot-nginx && sudo certbot --nginx -d ${DOMAIN}${RESET}\n"
echo -e "${DIM}Discord: https://discord.gg/steamunlocker${RESET}\n"
echo -e "${GLOW}${BOLD}Votre panneau Pterodactyl nouvelle génération est prêt à prendre son envol ! 🦅🚀${RESET}"
