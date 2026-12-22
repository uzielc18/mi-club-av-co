# API Club Rigel — Lumen 10 (imagen de producción para Cloud Run).
# Apache + PHP-FPM en un solo contenedor (mod_php), con Composer multi-stage.

FROM php:8.3-apache AS base

# Dependencias del sistema + extensiones PHP (Postgres).
RUN apt-get update && apt-get install -y --no-install-recommends \
        libpq-dev \
        libzip-dev \
        git \
        unzip \
    && docker-php-ext-install pdo_pgsql pgsql zip \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Composer (stage externo).
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# ---- Stage de dependencias ----
FROM base AS vendor
COPY composer.json composer.lock* ./
RUN composer install --no-dev --no-interaction --no-progress --optimize-autoloader

# ---- Imagen final ----
FROM base

COPY . .
COPY --from=vendor /var/www/html/vendor ./vendor

ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Cloud Run inyecta PORT=8080; Apache por defecto escucha en 80.
RUN sed -ri -e 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf \
    && sed -ri -e 's/:80>/>/' /etc/apache2/sites-available/*.conf

RUN mkdir -p /var/www/html/storage/app/public/especialidades \
        /var/www/html/storage/framework/cache \
        /var/www/html/storage/framework/sessions \
        /var/www/html/storage/framework/views \
        /var/www/html/storage/logs \
    && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html/storage

EXPOSE 8080

CMD ["apache2-foreground"]
