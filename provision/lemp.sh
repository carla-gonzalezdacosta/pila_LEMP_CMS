#!/bin/bash

# Detener el script si se produce algún error
set -e

echo "INICIANDO INSTALACION DE LEMP"

# Cargar las variables del fichero .env
source /vagrant/.env

# 1. Actualizar los repositorios
echo "Actualizando repositorios..."
apt-get update

# 2. Instalar Nginx, MariaDB y PHP-FPM
echo "Instalando Nginx, MariaDB y PHP-FPM..."

apt-get install -y \
    nginx \
    mariadb-server \
    php-fpm \
    php-cli \
    php-mysql \
    php-curl \
    php-gd \
    php-intl \
    php-mbstring \
    php-xml \
    php-zip \
    php-soap \
    php-bcmath \
    unzip \
    curl \
    wget

# Detectar la version de PHP instalada
PHP_VERSION=$(php -r 'echo PHP_MAJOR_VERSION.".".PHP_MINOR_VERSION;')

echo "Version de PHP instalada: $PHP_VERSION"

# 3. Activar los servicios
systemctl enable --now nginx
systemctl enable --now mariadb
systemctl enable --now php${PHP_VERSION}-fpm

# 4. Configurar PHP-FPM

PHP_INI="/etc/php/${PHP_VERSION}/fpm/php.ini"

# Desactivar cgi.fix_pathinfo por seguridad
sed -i 's/^;cgi.fix_pathinfo=1/cgi.fix_pathinfo=0/' "$PHP_INI"

# Configurar el tamaño maximo de subida
sed -i 's/^upload_max_filesize = .*/upload_max_filesize = 64M/' "$PHP_INI"
sed -i 's/^post_max_size = .*/post_max_size = 70M/' "$PHP_INI"

# Aumentar memoria disponible para PHP
sed -i 's/^memory_limit = .*/memory_limit = 256M/' "$PHP_INI"

# 5. Configurar MariaDB para que solo escuche en local
MARIADB_CONF="/etc/mysql/mariadb.conf.d/50-server.cnf"

sed -i 's/^bind-address.*/bind-address = 127.0.0.1/' "$MARIADB_CONF"

systemctl restart mariadb

# 6. Crear la base de datos y su usuario
echo "Configurando la base de datos..."

mariadb <<SQL
CREATE DATABASE IF NOT EXISTS ${DB_NAME}
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';

ALTER USER '${DB_USER}'@'localhost'
IDENTIFIED BY '${DB_PASSWORD}';

GRANT ALL PRIVILEGES ON ${DB_NAME}.*
TO '${DB_USER}'@'localhost';

FLUSH PRIVILEGES;
SQL

# 7. Configurar Nginx para permitir subidas de 64 MB
cat > /etc/nginx/conf.d/upload-size.conf <<'EOF'
client_max_body_size 64M;
EOF

# 8. Generar certificado SSL autofirmado si no existe
mkdir -p /etc/nginx/ssl
if [ ! -f /etc/nginx/ssl/nginx.crt ] || [ ! -f /etc/nginx/ssl/nginx.key ]; then
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
        -keyout /etc/nginx/ssl/nginx.key \
        -out /etc/nginx/ssl/nginx.crt \
        -subj "/C=ES/ST=Madrid/L=Madrid/O=Vagrant/CN=localhost"
fi

# 9. Configurar Nginx para HTTP (80) y HTTPS (443) con PHP-FPM
cat > /etc/nginx/sites-available/default <<EOF
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    server_name _;

    # Redirigir todo el tráfico HTTP a HTTPS en el puerto 8443 del host
    return 301 https://\$host:8443\$request_uri;
}

server {
    listen 443 ssl default_server;
    listen [::]:443 ssl default_server;

    ssl_certificate /etc/nginx/ssl/nginx.crt;
    ssl_certificate_key /etc/nginx/ssl/nginx.key;

    root /var/www/html;
    index index.php index.html index.htm;

    server_name _;

    location / {
        try_files \$uri \$uri/ /index.php?\$args;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php${PHP_VERSION}-fpm.sock;
        fastcgi_param HTTPS on;
    }

    location ~ /\.ht {
        deny all;
    }
}
EOF

# 10. Comprobar la configuracion de Nginx
nginx -t

# Reiniciar los servicios
systemctl restart php${PHP_VERSION}-fpm
systemctl restart nginx

echo "=== INSTALACION DE LEMP FINALIZADA ==="