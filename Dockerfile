# Dockerfile Laravel Cloud Run Production Ready

FROM php:8.3-cli

# Dépendances système
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    libpq-dev \
    libzip-dev \
    zip \
    && docker-php-ext-install \
    pdo \
    pdo_pgsql \
    zip

# Installer Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Dossier app
WORKDIR /var/www/html

# Copier projet
COPY . .

# Installer Laravel
RUN composer install --no-dev --optimize-autoloader

# Permissions
RUN chown -R www-data:www-data storage bootstrap/cache

# Optimisations Laravel
RUN php artisan config:clear || true
RUN php artisan route:clear || true
RUN php artisan view:clear || true

# Script démarrage
RUN echo '#!/bin/sh \
php artisan migrate --force && \
php artisan config:cache && \
php artisan route:cache && \
php artisan view:cache && \
php artisan serve --host=0.0.0.0 --port=${PORT:-8080}' > /start.sh \
&& chmod +x /start.sh

CMD ["/start.sh"]