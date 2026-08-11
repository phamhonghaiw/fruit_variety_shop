# Sử dụng hình ảnh PHP 8.2 chính thức tích hợp sẵn Apache
FROM php:8.2-apache

# Cài đặt các gói phụ thuộc hệ thống cần thiết cho Laravel
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    zip \
    unzip \
    git \
    libonig-dev \
    libxml2-dev \
    libpq-dev \
    && docker-php-ext-install pdo pdo_mysql pdo_pgsql mbstring exif pcntl bcmath gd

# Bật mod_rewrite cho Apache (Cần thiết cho Laravel routing)
RUN a2enmod rewrite

# Cài đặt Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Thiết lập thư mục làm việc
WORKDIR /var/www/html

# Sao chép mã nguồn vào container
COPY . .

# Thay đổi Apache DocumentRoot sang thư mục /public của Laravel
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/conf-available/*.conf

# Cài đặt các thư viện Laravel qua Composer (Tối ưu cho production)
RUN composer install --no-dev --optimize-autoloader

# Phân quyền cho bộ nhớ cache và storage của Laravel
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache \
    && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

# Cấu hình cổng chạy ứng dụng (Render cấp cổng qua biến $PORT)
EXPOSE 80

# Chạy lệnh khởi động
CMD php artisan config:clear && php artisan route:clear && php artisan view:clear && apache2-foreground