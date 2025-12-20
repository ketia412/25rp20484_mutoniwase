FROM php:8.1-apache

# Install PHP extensions and required tools
RUN apt-get update && apt-get install -y \
    libzip-dev \
    unzip \
    && docker-php-ext-install opcache pdo_mysql zip

# Enable Apache modules
RUN a2enmod rewrite headers

# Remove default index.html if it exists
RUN rm -f /var/www/html/index.html

# Set working directory
WORKDIR /var/www

# Copy application files
COPY --chown=www-data:www-data public/ /var/www/html/
COPY --chown=www-data:www-data config/ /var/www/config/

# Set up Apache configuration
RUN echo '<VirtualHost *:80>\n\
    ServerAdmin webmaster@localhost\n\
    DocumentRoot /var/www/html\n\
    \n\
    <Directory /var/www/html>\n\
        Options Indexes FollowSymLinks\n\
        AllowOverride All\n\
        Require all granted\n\
    </Directory>\n\
    \n       ErrorLog ${APACHE_LOG_DIR}/error.log\n\
    CustomLog ${APACHE_LOG_DIR}/access.log combined\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

# Create feedback.json with correct permissions
RUN mkdir -p /var/www/database && \
    touch /var/www/database/feedback.json && \
    chown -R www-data:www-data /var/www && \
    chmod -R 775 /var/www/database && \
    chmod 664 /var/www/database/feedback.json

# Expose port
EXPOSE 80

# Start Apache
CMD ["apache2-foreground"]
