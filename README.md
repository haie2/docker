<p  align="center">

<img  src="/.github/home-page-images/laradock-logo.jpg?raw=true"  alt="Laradock Logo"/>

</p>

  
  

<p  align="center"><b>Full PHP development environment based on Docker.</b></p>

  

<p  align="center">

<a  href="http://zalt.me"><img  src="http://forthebadge.com/images/badges/built-by-developers.svg"  alt="forthebadge"  width="180"></a>

</p>

  

<br>

<br>

  

<h4  align="center"  style="color:#7d58c2">Use Docker First - Learn About It Later!</h4>

  

<p  align="center">

<a  href="http://laradock.io">

<img  src="https://raw.githubusercontent.com/laradock/laradock/master/.github/home-page-images/documentation-button.png"  width="300px"  alt="Laradock Documentation"/>

</a>

</p>

  
  

## Introducation

  
  

### Khởi tạo & run containers

1. Tạo thư mục docker tại thự mục làm việc

2. Tạo thư mục `www` và thư mục `data` trong thư mục docker

3. clone respository vào thư mục `docker` : `git clone https://github.com/khiconit/docker-shopify-app.git`

4. Enter the docker-shopify-app folder and rename .env.example to .env và sửa lại các cấu hình tên username và password

5. Run your containers:`docker-compose up -d nginx php-fpm php-worker redis mariadb phpmyadmin workspace `

  

### Thêm domain

Mở thư mục nginx/sites copy file `laravel.example.conf => your-domain.com.conf`

Mở file vừa sao chép & sửa các thông tin bao gồm: 


 - Thay thế laravel.test => your-domain.com
 - Thay thế /var/www/app/public bằng /var/www/*your-app-folder*/public


Khởi động lại nginx để nhận tên miền mới: `docker-compose restart nginx`

  

### Run các câu lệnh php

- Để chạy các câu lệnh php như `php artisan` ta truy cập vào workspace bằng command: `docker-compose exec --user=laradock workspace bash` và cd đến thư mục code app của bạn để chạy command
- Chown quyền cho thư mục app với command: `php artisan exec workspace bash -c "chown -R laradock:laradock /var/www"`