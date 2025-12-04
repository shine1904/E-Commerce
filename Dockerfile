FROM php:8.1-apache

# Install system dependencies and PHP extensions commonly needed by CodeIgniter
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        libpng-dev \
        libjpeg-dev \
        libfreetype6-dev \
        libonig-dev \
        libzip-dev \
        zip \
        unzip \
        git \
        curl \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) gd mysqli pdo pdo_mysql mbstring zip exif pcntl \
    && a2enmod rewrite \
    && rm -rf /var/lib/apt/lists/*

# Allow .htaccess to work for mod_rewrite (CodeIgniter often uses URL rewriting)
RUN sed -i 's/AllowOverride None/AllowOverride All/g' /etc/apache2/apache2.conf

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Copy project files
COPY --chown=www-data:www-data . /var/www/html

# Ensure permissions
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# If composer.json exists, install PHP dependencies (best-effort during build)
RUN if [ -f /var/www/html/composer.json ]; then cd /var/www/html && composer install --no-interaction --prefer-dist --no-dev || true; fi

EXPOSE 80

CMD ["apache2-foreground"]
