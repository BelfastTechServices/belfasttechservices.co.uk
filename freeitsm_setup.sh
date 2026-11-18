# freeitsm-site

# PHP-FPM pool
V=$(ls /etc/php | sort -V | tail -1); echo $V
sudo useradd --system --user-group --no-create-home --home-dir /var/www/freeitsm --shell /usr/sbin/nologin freeitsm
sudo adduser www-data freeitsm
printf '%s\n' '[freeitsm]' 'user = freeitsm' 'group = freeitsm' 'listen = /run/php/freeitsm.sock' 'listen.owner = www-data' 'listen.group = www-data' 'listen.mode = 0660' 'pm = ondemand' 'pm.max_children = 5' 'pm.process_idle_timeout = 60s' | sudo tee /etc/php/$V/fpm/pool.d/freeitsm.conf
sudo php-fpm$V -t && sudo systemctl reload php$V-fpm

sudo mkdir -p /var/www/encryption_keys && sudo chmod 750 /var/www/encryption_keys && sudo chown root:freeitsm -R /var/www/encryption_keys
php -r "echo bin2hex(random_bytes(32));" | sudo tee /var/www/encryption_keys/freeitsm.key > /dev/null
sudo chmod 640 /var/www/encryption_keys/freeitsm.key && sudo chown root:freeitsm /var/www/encryption_keys/freeitsm.key
nano bts-site/freeitsm-ssl.conf
sudo cp bts-site/freeitsm-ssl.conf /etc/apache2/sites-available/freeitsm-ssl.conf && sudo a2ensite freeitsm-ssl
sudo apache2ctl configtest && sudo systemctl reload apache2
sudo certbot --apache -d servicedesk.belfasttechservices.co.uk -d www.servicedesk.belfasttechservices.co.uk --agree-tos --no-redirect

sudo mysql -u root
CREATE DATABASE `freeitsm` CHARACTER SET utf8mb4;
CREATE USER 'freeitsm'@'localhost' IDENTIFIED BY '';
GRANT ALL PRIVILEGES ON `freeitsm` . * TO 'freeitsm'@'localhost';
FLUSH PRIVILEGES;
quit

sudo rm -rf freeitsm /var/www/freeitsm
git clone https://github.com/edmozley/freeitsm.git
sudo cp -r freeitsm /var/www/freeitsm
for d in tickets/attachments change-management/attachments uploads recordings lms/content contracts/rfp-builder/uploads system/uploads/branding war-room/attachments forms/images news/images system/uploads/label-fonts; do sudo mkdir -p /var/www/freeitsm/$d; done
sudo chown chris:freeitsm -R /var/www/freeitsm
sudo find /var/www/freeitsm -type d -exec chmod 2750 {} \;
sudo find /var/www/freeitsm -type f -exec chmod 640 {} \;
for d in tickets/attachments change-management/attachments uploads recordings lms/content contracts/rfp-builder/uploads system/uploads/branding war-room/attachments forms/images news/images system/uploads/label-fonts; do sudo find /var/www/freeitsm/$d -type d -exec chmod 2770 {} \;; done
sudo cp /var/www/freeitsm/db_config.sample.php /etc/freeitsm_db_config.php
sudo chown root:freeitsm /etc/freeitsm_db_config.php && sudo chmod 640 /etc/freeitsm_db_config.php
sudo nano /etc/freeitsm_db_config.php
sudo nano /var/www/freeitsm/config.php
sudo rm -rf /var/www/freeitsm/setup
