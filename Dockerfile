FROM php:8.3-apache

RUN apt-get update \
    && apt-get install -y --no-install-recommends unzip curl libsqlite3-dev \
    && docker-php-ext-install pdo_sqlite opcache \
    && apt-get purge -y --auto-remove \
    && rm -rf /var/lib/apt/lists/*

RUN a2enmod rewrite headers

RUN echo "ServerName localhost" >> /etc/apache2/apache2.conf

WORKDIR /var/www

ENV BAIKAL_VERSION=0.13.1

RUN curl -fL "https://github.com/sabre-io/Baikal/releases/download/${BAIKAL_VERSION}/baikal-${BAIKAL_VERSION}.zip" -o /tmp/baikal.zip \
    && unzip -q /tmp/baikal.zip -d /var/www \
    && rm -f /tmp/baikal.zip

ENV APACHE_DOCUMENT_ROOT=/var/www/baikal/html

RUN sed -ri "s!/var/www/html!${APACHE_DOCUMENT_ROOT}!g" /etc/apache2/sites-available/*.conf \
    && printf '<Directory /var/www/baikal/html>\n\tOptions FollowSymLinks\n\tAllowOverride All\n\tRequire all granted\n</Directory>\n' > /etc/apache2/conf-available/baikal.conf \
    && a2enconf baikal

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

RUN chown -R www-data:www-data /var/www/baikal

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
