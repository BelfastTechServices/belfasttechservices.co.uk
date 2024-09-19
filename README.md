bts-site
==============

# install

## git instructions

```
sudo rm -rf bts-site /var/www/bts-ssl
```

### git url

```
git clone git@github.com:BelfastTechServices/belfasttechservices.co.uk.git bts-site
sudo cp -r bts-site/bts/ /var/www/bts-ssl && sudo chown chris:www-data -R /var/www/bts-ssl
```

# Setup - multiple domains/ssl sites

```
nano bts-site/bts-ssl.conf
sudo cp bts-site/bts-ssl.conf /etc/apache2/sites-available/bts-ssl.conf && sudo a2ensite bts-ssl
sudo apache2ctl configtest && sudo systemctl reload apache2
sudo certbot --apache -d belfasttechservices.co.uk -d www.belfasttechservices.co.uk --agree-tos --no-redirect
```

## set up MySQL database

```
sudo mysql -u root
CREATE DATABASE `bts-site` CHARACTER SET utf8mb4;
CREATE USER 'bts-site'@'localhost' IDENTIFIED BY '';
GRANT ALL PRIVILEGES ON `bts-site` . * TO 'bts-site'@'localhost';
FLUSH PRIVILEGES;
quit
```

## PHP-FPM pool

```
V=$(ls /etc/php | sort -V | tail -1); echo $V
sudo useradd --system --user-group --no-create-home --home-dir /var/www/bts-ssl --shell /usr/sbin/nologin bts-ssl
sudo adduser www-data bts-ssl
printf '%s\n' '[bts-ssl]' 'user = bts-ssl' 'group = bts-ssl' 'listen = /run/php/bts-ssl.sock' 'listen.owner = www-data' 'listen.group = www-data' 'listen.mode = 0660' 'pm = ondemand' 'pm.max_children = 5' 'pm.process_idle_timeout = 60s' | sudo tee /etc/php/$V/fpm/pool.d/bts-ssl.conf
sudo php-fpm$V -t && sudo systemctl reload php$V-fpm
```

## wget instructions

```
sudo rm -rf latest.tar.gz wordpress aad-sso-wordpress /var/www/bts-ssl
wget https://wordpress.org/latest.tar.gz && tar -xzvf latest.tar.gz && rm latest.tar.gz
nano wordpress/wp-config-sample.php && cp wordpress/wp-config-sample.php wordpress/wp-config.php
# stop a stolen admin login editing PHP from the dashboard (updates still work)
sed -i "/^\/\* Add any custom values/a define( 'DISALLOW_FILE_EDIT', true );" wordpress/wp-config.php && grep DISALLOW_FILE_EDIT wordpress/wp-config.php
sudo cp -r wordpress/ /var/www/bts-ssl && sudo chown bts-ssl:bts-ssl -R /var/www/bts-ssl
git clone https://github.com/psignoret/aad-sso-wordpress.git
sudo cp -r aad-sso-wordpress/ /var/www/bts-ssl/wp-content/plugins/
sudo cp -r bts-site/bts/atlassian-domain-verification-4b0j94cc-a885-101k-653k-c9adc33a230a.html /var/www/bts-ssl/atlassian-domain-verification-4b0j94cc-a885-101k-653k-c9adc33a230a.html
sudo cp -r bts-site/bts/.well-known/ /var/www/bts-ssl/.well-known
sudo chown bts-ssl:bts-ssl -R /var/www/bts-ssl
sudo find /var/www/bts-ssl -type d -exec chmod 2750 {} \;
sudo find /var/www/bts-ssl -type f -exec chmod 640 {} \;
# re-tighten wp-config.php: updater never writes it, and it holds DB creds
sudo chown chris:bts-ssl /var/www/bts-ssl/wp-config.php && sudo chmod 640 /var/www/bts-ssl/wp-config.php
# so Apache picks up its new bts-ssl group
sudo systemctl reload apache2
```
