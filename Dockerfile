FROM ubuntu:24.04

LABEL maintainer="iXluda-Tech"
LABEL description="PHP 8.3 development environment with Nginx, Composer, Node.js"
LABEL org.opencontainers.image.source="https://github.com/iXluda-Tech/php-docker-setup"

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC
ENV COMPOSER_ALLOW_SUPERUSER=1
ENV NODE_VERSION=20

RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

RUN apt-get update \
    && apt-get install -y software-properties-common gnupg ca-certificates curl \
    && add-apt-repository ppa:ondrej/php -y \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
        nginx \
        php8.3-fpm \
        php8.3-cli \
        php8.3-common \
        php8.3-pgsql \
        php8.3-sqlite3 \
        php8.3-gd \
        php8.3-curl \
        php8.3-mysql \
        php8.3-mbstring \
        php8.3-xml \
        php8.3-zip \
        php8.3-bcmath \
        php8.3-soap \
        php8.3-intl \
        php8.3-readline \
        php8.3-xdebug \
        php8.3-opcache \
        php8.3-redis \
        php8.3-imagick \
        php8.3-gmp \
        supervisor \
        git \
        zip \
        unzip \
        sqlite3 \
        nano \
    && curl -fsSL https://deb.nodesource.com/setup_${NODE_VERSION}.x | bash - \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g npm@latest \
    && curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/bin --filename=composer --2 \
    && mkdir -p /run/php \
    && apt-get -y autoremove \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* \
    && echo "daemon off;" >> /etc/nginx/nginx.conf

RUN ln -sf /dev/stdout /var/log/nginx/access.log \
    && ln -sf /dev/stderr /var/log/nginx/error.log

COPY docker/default /etc/nginx/sites-available/default
COPY docker/supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY docker/php-fpm.conf /etc/php/8.3/fpm/php-fpm.conf
COPY docker/init.sh /usr/bin/init

RUN chmod +x /usr/bin/init \
    && mkdir -p /var/www/html

WORKDIR /var/www/html

EXPOSE 80

CMD ["init"]
