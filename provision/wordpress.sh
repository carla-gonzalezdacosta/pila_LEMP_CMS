#!/bin/bash
set -e

# Cargar las variables del archivo .env
source /vagrant/.env

# Directorio donde se instalará WordPress
WP_PATH="/var/www/html"

# Descargar e instalar WP-CLI
if ! command -v wp &> /dev/null; then
    curl -o /tmp/wp-cli.phar https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
    php /tmp/wp-cli.phar --info
    chmod +x /tmp/wp-cli.phar
    mv /tmp/wp-cli.phar /usr/local/bin/wp
fi

# Descargar WordPress
if [ ! -f "$WP_PATH/wp-settings.php" ]; then
    wp core download --path="$WP_PATH" --allow-root
fi

# Crear el archivo de configuración
if [ ! -f "$WP_PATH/wp-config.php" ]; then
    wp config create \
        --dbname="$DB_NAME" \
        --dbuser="$DB_USER" \
        --dbpass="$DB_PASSWORD" \
        --dbhost="localhost" \
        --path="$WP_PATH" \
        --allow-root
fi

# Instalar WordPress y crear el administrador
if ! wp core is-installed --path="$WP_PATH" --allow-root; then
    wp core install \
        --url="$WP_URL" \
        --title="$WP_TITLE" \
        --admin_user="$WP_ADMIN_USER" \
        --admin_password="$WP_ADMIN_PASSWORD" \
        --admin_email="$WP_ADMIN_EMAIL" \
        --skip-email \
        --path="$WP_PATH" \
        --allow-root
fi

# Actualizar las URL de WordPress
wp option update home "$WP_URL" --path="$WP_PATH" --allow-root
wp option update siteurl "$WP_URL" --path="$WP_PATH" --allow-root

# Instalar y activar el idioma español
wp language core install "$WP_LOCALE" --path="$WP_PATH" --allow-root
wp site switch-language "$WP_LOCALE" --path="$WP_PATH" --allow-root

# Creación de los tres usuarios si no existen
if ! wp user get "$WP_EDITOR_USER" --path="$WP_PATH" --allow-root > /dev/null 2>&1; then
    wp user create "$WP_EDITOR_USER" editor@example.com \
        --role=editor \
        --user_pass="1234" \
        --path="$WP_PATH" \
        --allow-root
fi

if ! wp user get "$WP_AUTHOR_USER" --path="$WP_PATH" --allow-root > /dev/null 2>&1; then
    wp user create "$WP_AUTHOR_USER" autor@example.com \
        --role=author \
        --user_pass="1234" \
        --path="$WP_PATH" \
        --allow-root
fi

if ! wp user get "$WP_CONTRIBUTOR_USER" --path="$WP_PATH" --allow-root > /dev/null 2>&1; then
    wp user create "$WP_CONTRIBUTOR_USER" colaborador@example.com \
        --role=contributor \
        --user_pass="1234" \
        --path="$WP_PATH" \
        --allow-root
fi

# Configurar zona horaria
wp option update timezone_string "$WP_TIMEZONE" --path="$WP_PATH" --allow-root
wp option update permalink_structure '/%postname%/' --path="$WP_PATH" --allow-root

# Asignar permisos
chown -R www-data:www-data "$WP_PATH"
find "$WP_PATH" -type d -exec chmod 755 {} \;
find "$WP_PATH" -type f -exec chmod 644 {} \;

echo "Instalación de WordPress completada."
