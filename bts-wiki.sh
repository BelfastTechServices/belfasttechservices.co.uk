# bts-wiki

# PHP-FPM pool
V=$(ls /etc/php | sort -V | tail -1); echo $V
sudo useradd --system --user-group --no-create-home --home-dir /var/www/bts-wiki --shell /usr/sbin/nologin bts-wiki
sudo adduser www-data bts-wiki
printf '%s\n' '[bts-wiki]' 'user = bts-wiki' 'group = bts-wiki' 'listen = /run/php/bts-wiki.sock' 'listen.owner = www-data' 'listen.group = www-data' 'listen.mode = 0660' 'pm = ondemand' 'pm.max_children = 5' 'pm.process_idle_timeout = 60s' | sudo tee /etc/php/$V/fpm/pool.d/bts-wiki.conf
sudo php-fpm$V -t && sudo systemctl reload php$V-fpm

nano bts-site/bts-wiki.conf
sudo cp bts-site/bts-wiki.conf /etc/apache2/sites-available/bts-wiki.conf && sudo a2ensite bts-wiki
sudo apache2ctl configtest && sudo systemctl reload apache2
sudo certbot --apache -d wiki.belfasttechservices.co.uk -d www.wiki.belfasttechservices.co.uk --agree-tos --no-redirect

sudo mysql -u root
CREATE DATABASE `wiki`;
CREATE USER 'wikiuser'@'localhost' IDENTIFIED BY '';
GRANT ALL PRIVILEGES ON `wiki` . * TO 'wikiuser'@'localhost';
FLUSH PRIVILEGES;
quit

sudo rm -rf mediawiki-* /var/www/bts-wiki
wget https://releases.wikimedia.org/mediawiki/1.43/mediawiki-1.43.13.tar.gz; tar -xzvf mediawiki-*.tar.gz
sudo cp -r mediawiki-*/ /var/www/bts-wiki && sudo chown chris:bts-wiki -R /var/www/bts-wiki
# browse to site, run install wizard & generate LocalSettings.php, download file, then add to install & recopy dir to web location
nano mediawiki-1.43.13/LocalSettings.php
sudo rm -rf /var/www/bts-wiki && sudo cp -r mediawiki-*/ /var/www/bts-wiki && sudo chown chris:bts-wiki -R /var/www/bts-wiki
sudo cp -r bts-site/bts/.well-known/ /var/www/bts-wiki/.well-known && sudo chown chris:bts-wiki -R /var/www/bts-wiki
sudo find /var/www/bts-wiki -type d -exec chmod 2750 {} \;
sudo find /var/www/bts-wiki -type f -exec chmod 640 {} \;
sudo chown -R bts-wiki:bts-wiki /var/www/bts-wiki/images
sudo find /var/www/bts-wiki/images -type d -exec chmod 2770 {} \;
