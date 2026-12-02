# Instalación de CMS en pila LEMP
## IWEB - 2º ASIR
### Carla González Da Costa

#### ÍNDICE:
0. Introducción
1. Crear carpeta de la práctica e iniciar vagrant
2. Editar Vagrantfile y crear la máquina virtual
3. Instalación de la pila LEMP
   
     3.1 Crear la carpeta provision
   
     3.2 Crear fichero .env
   
     3.3 Crear el provisionamiento
   
     3.4 Incorporar lemp.sh a vagrantfile

4. Comprobar PHP e instalar WordPress
   
    4.1 Comprobar que PHP funciona con Nginx
   
5. Variables de WordPress
6. Crear provisionamiento WordPress y ejecutarlo
7. Crear tres usuarios más
8. Configurar HTTPS
9. Activar HTTP/2
10. Análisis de seguridad de WordPress con WPScan
    
     10.1 Instalar WPScan
  
     10.2 Realizar el análisis inicial
  
     10.3 Prohibir la edición de temas y plugins desde el panel
  
     10.4 Ocultar la versión de Nginx
  
     10.5 Ocultar la versión de WordPress
  
     10.6 Eliminar archivos que muestran información innecesaria
  
     10.7 Limitar los intentos de inicio de sesión
  
     10.8 Configurar plugin
  
     10.9 Pasar WPScan después del refuerzo
  
     10.10 Comparar ambos análisis
  
11. Screencash


#### 0. Introducción
En esta práctica voy a desplegar WordPress en una máquina virtual Debian 12 utilizando Vagrant y VirtualBox. Para ello, utilizaré una pila LEMP formada por Nginx, MariaDB y PHP-FPM, cuya instalación y configuración se realizará mediante scripts de aprovisionamiento. También configuraré HTTPS con un certificado autofirmado y aplicaré algunas medidas de seguridad a WordPress, realizando posteriormente una auditoría con WPScan para comprobar los resultados.


#### 1. Crear carpeta de la práctica e iniciar vagrant
Lo primero que hago es crear en mis documentos una carpeta donde almacenaré todo lo relacionado con esta práctica, su ruta es `C:\Users\User\Documents\ASIR_2\WEB\practica_LEMP_WordPress`

El siguiente paso es iniciar vagrant con `vagrant init `, lo cual me va a crear un Vagrantfile y tendré que modificar después paara que se crea la vm de está práctica junto a sus recursos necesarios. 

![Vagrant init](images/vagrant_init.png)



#### 2. Editar Vagrantfile y crear la máquina virtual
Borro todo el contenido predeterminado del Vagrantfile y los sustituyo por la información y recursos que quiero que tenga la máquina virtual para esta práctica.

![Vagrntfile](images/vagrantfile.png)

Una vez que el Vagrantfile está correcto, hago un `vagrant up` para levantar y crear esa máquina virtual a raíz del fichero de Vagrantfile.

![Vagrant up, máquina creada](images/vagrant_up.png)


#### 3. Instalación de la pila LEMP

  ##### 3.1 Crear la carpeta provision
  Dentro de la carpeta principal de la práctica, voy a crear una carpeta de provisionamiento para guardar los scripts de vagrant que ejecutaré dentro de la máquina.

![Carpeta de provisionamiento](images/provision.png)


  ##### 3.2 Crear fichero .env
  Este fichero es oculto y sirve para guardar variables de la base de datos, en este caso utilizaré MariaDB.

  ![fichero .env](images/env.png)

  ##### 3.3 Crear el provisionamiento
  El siguiente paso consiste en crear el script de provisionamiento para instalar y configurar los tres niveles de la pila LEMP:

  - Nginx: Servidor web.
  - PHP-FPM: Procesa el código PHP de WordPress y devuelve el resultado a Nginx.
  - MariaDB: Base de datos.

  ![script de provisionamiento lemp.sh](images/lemp_sh.png)


  ##### 3.4 Incorporar lemp.sh a vagrantfile
  Para que cuando hagamos `vagrant up` se ejecute el script de provisonamiento, debemos indicarle al Vagrantfile que lo ejecute cuando inicie la máquina. Para ello, debemos modificar el fichero Vagrantfile.
  Adjunto la imagen de lo que añado en el fichero.

  ![Poner provisionamiento en Vagrantfile](images/edicion_vagrantfile.png)

  Una vez modificado Vagrantfile, hago `vagrant provision` para que se ejecute el provisionamiento en la máquina virtual y se cree la pila LEMP. 

  Para hacer la comprobación de que se ha ejecutado correctamente el provisionamiento, me conecto por ssh a la vm `vagrant ssh` y compruebo cada uno de los servicios:
  - systemctl status nginx
  - systemctl status mariadb
  - systemctl status php8.2-fpm

  Todos deben estar activos (running). 

  ![Estado de los servicios de provisionamiento](images/estado_activo01.png)
  ![Estado de los servicios de provisionamiento](images/estado_activo02.png)


  #### 4. Comprobar PHP e instalar WordPress

  ##### 4.1 Comprobar que PHP funciona con Nginx
  Antes de instalar WordPress, voy a comprobar que PHP se esté ejecutando correctamente a través de Nginx.
  Para ello, creo un fichero info.php e introduzco el código para que s eabra la páquina de PHP. Luego, abro el navegador con la ip de localhost junto al puerto de la vm y compruebo que se abre correctamente la página de PHP.

  ![Archivo php info.php](images/info_php.png)

  ![Comprobación](images/pag_info_php.png)

  Conclusión: Nginx recibe la petición del navegador, detecta que se trata de un archivo PHP y lo envía a PHP-FPM mediante el socket UNIX. PHP-FPM interpreta el código y devuelve el resultado a Nginx.


#### 5. Variables de WordPress
Este punto consiste en añadir las variables que voy a utilizar en la instalación de WordPress en el archivo oculto .env

![Modificación .env](images/env_wordpress.png)

#### 6. Crear provisionamiento WordPress y ejecutarlo
Para que mi máquina virtual instale WordPress, se necesita crear un scripts de provisionamiento y posteriormente adjuntralo al Vagrantfile para que cuando hagamos `vagrant provision` ejecute los cambios y se instale WordPress. 

Adjunto la imagen del script de provisionamiento para instalar WordPress.
![provisionamiento WordPress](images/provision_wordpress.png)

Adjunto captura de la edición de Vagrantfile para que ejecute el script de provisionamiento wordpress.sh
![Edición vagrantfile instalación wordpress](images/edicion_vagrantfile_wordpress.png)

El último paso es ejecutar `vagrant provision` y comprobar si se ha instalado correctamente WordPress.

**INCIDENCIA**
Me aparece este error cuando hago `vagrant provision`
![error vagrant provision](images/error01.png)

Creo que es debido a que en el archvio .env tengo el título de WordPress, el cuál es `WP_TITLE=WordPress de Carla Gonzalez Da Costa`, sin comillas, por loq ue voy a modificarlo y ponerle comillas y volver ha hacer un `vagrant provision` y comprobar que funcione ahora correctamente.

Durante la ejecución del segundo provisionamiento, WordPress se descargó correctamente, pero apareció el siguiente error:

Error: 'wp-config.php' not found.
Either create one manually or use `wp config create`.

El problema se debe a que WP-CLI intentaba ejecutar comandos que necesitaban el archivo wp-config.php, pero este archivo todavía no lo he creado. 
Este archivo contiene los datos necesarios para que WordPress se conecte con la base de datos MariaDB.

Para solucionarlo, creo añado `wp config create` y uso las variables que he definido en el fichero .env para configurar la base de datos, el usuario y la contraseña.

![Edición fichero wordpress.sh](images/edicion02_wordpress.png)

Ahora ejecuto `vagrantr provision`y compruebo.

Me aparece otro error:
```
   default: === INSTALACION DE LEMP FINALIZADA ===
==> default: Running provisioner: shell...
    default: Running: C:/Users/User/AppData/Local/Temp/vagrant-shell20261201-21556-c039ij.sh
    default: Success: Generated 'wp-config.php' file.
    default: Error: The site you have requested is not installed.
    default: Run `wp core install` to create database tables.
The SSH command responded with a non-zero exit status. Vagrant
assumes that this means the command failed. The output for this command
should be in the log above. Please read the output to determine what
went wrong.
```

Se ha creado correctamente el fichero config.php pero me falta ejecutar `wp core install`, el cual es el comando que crea las tablas de WordPress en la base de datos y configura el administrador.
Para solucionarlo, he comprobado mi script wordpress.sh y lo tenía puesto el core install pero no en el orden correcto, lo tenía al final y es por eso que me daba el erro. Para ello, lo he modificado y lo he colocado después de crear el archivo de configutación config.php

Una vez modificado, vuelvo a ejecutar el provisionamiento y ha comprobar. 

![Comprobacion correcta vagrant provision](images/instalacion_wordpress.png)
En esta imagen comprobamos que se ha instalado correctamente. 

Ahora compruebo que se abre desde el navegador con IP localhost y puesto 8080.

![correcta instalación wordpress](images/wordpress.png)

Y en la página http://localhost:8080/wp-admin/ también me deja entrar correctamnete.

![comprobación correcta admin wordpress](images/pag_admin_wp.png)


#### 7. Crear tres usuarios más
Este paso consiste en crear los tres usuarios, ya identificados sus variables en .env, mediante WP-CLI.
Para ello, en el provisionamiento wordpress.sh añado los usuarios.
![creación usuarios WP-CLI](images/creacion_usuarios.png)

Ahora voy a comprobar que se han creado correctamente los usuarios.
![comprobación de usuarios creados en wordpress](images/usuarios_creados.png)


#### 8. Configurar HTTPS
Voy a entrar en la vm por ssh y creo una carpeta dentro de mi máquina virtual para los certificados.
```bash
sudo mkdir -p /etc/nginx/ssl
```
A continuación, creo dos archivos para la clave pirvada del certificado (nginx.key) y el certificado SSL (nginx.crt)
```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 -keyout /etc/nginx/ssl/nginx.key -out /etc/nginx/ssl/nginx.crt
```

![Comprobación archivos certificado](images/archivos_certificado.png)
Como vemos en la captura que he adjuntado, se comprueba que se han creado correctamente los dos archivos. 

El siguiente paso es abrir el archivo de configuración de Nginx y permitir que WordPress se pueda visitar mediante HTTPS. 

He añadido todo el código que está en el recuadro rojo y hay dos bloques que significan:
- El primero escucha por el puerto 80 (HTTP).
- El segundo escucha por el puerto 443 (HTTPS) y utiliza los certificados que he creado.

![modificación configuración nginx](images/conf_certificate.png)


Una vez guardada la modificación, con el comando `sudo nginx -t`comprueboq ue no haya errores.
```bash
vagrant@lempCarla:~$ sudo nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
vagrant@lempCarla:~$
```
La configuración es correcta.

Para que se ejecuta el cambio, reinicio Nginx y compruebo que esté activo.
![reiniciar nginx](images/nginx_activo.png)

Por último, compruebo que WordPress se puede abrir con el protoclo https: https://localhost


**INCIDENCIA**

Cuando intento abrirlo por el navegador me da un error de que se ha rechazado la conexión. 
Compruebo si nginx está escuchando en los puerto 80 y 443 para saber si el servidor https está levantado, y en la captura observamos que sí.
![error https](images/error02.png)

La siguiente prueba que hago es si el puerto https responde correctamnete desde dentro de la propia vm.

![comprobacion](images/error03.png)

Con esta captura ya vemos el problema, Wordpress está redirigiendo la conexión https al puerto 8080, que corresponde a http, no a https.
Es por ello que ahora voy a averiguar donde está configurada la URL incorrecta. 
Acabo de acordarme, que antes, cuando creé el archvio oculto .env, puse como variable la dirección http, ya que antes trabjaba con ese protoclo, y no lo he vuelto a cambiar.

![error](images/correcion_error.png)
Como se ve en la imagen, lo tenía como http y es por eso que me da error.
Para solucionarlo, voy a cambiar ese línea por `WP_URL=https://localhost:8443`

Una vez cambiado, vuelvo ha ahcer un ´vagrant provision` para que me coja las modificaciones  vuelvo ha abrir la dirección con https desde el navegador para comrpobar si ahora funciona.

Me vuelve ha aparecer un error, pero en este caso me dice que la url puede estar inactiva.

Por ello, compruebo si nginx está activo y sí está running. Luego ejecuto:
```bash
curl -vk https://localhost
```
Y me indica que el puerto 443 no está activo.

```bash
vagrant@lempCarla:~$ curl -vk https://localhost
*   Trying 127.0.0.1:443...
* connect to 127.0.0.1 port 443 failed: Connection refused
*   Trying [::1]:443...
* connect to ::1 port 443 failed: Connection refused
* Failed to connect to localhost port 443 after 5 ms: Couldn't connect to server
* Closing connection 0
curl: (7) Failed to connect to localhost port 443 after 5 ms: Couldn't connect to server
```

Mediante el comando `sudo ss -tlnp | grep nginx` he comprobado que nginx está activi pero solo está escuchando el puerto 80 y el 443 ha desaparecido.
```bash
vagrant@lempCarla:~$ sudo ss -tlnp | grep nginx
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=1833,fd=5),("nginx",pid=1832,fd=5),("nginx",pid=1831,fd=5))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=1833,fd=6),("nginx",pid=1832,fd=6),("nginx",pid=1831,fd=6))
vagrant@lempCarla:~$
```

Abro el archivo de Nginx `sudo nano /etc/nginx/sites-available/default` y compruebo que el archivo solo contiene el servidor http y no el https. Recuerdo que antes lo puse, pero a lo mejor no lo habré guardado bien. Para solucionarlo, añado el contenido que antes añadí y no se guardó, guardo el archivo y compruebo si la sintaxis es correcta: `sudo nginx -t`

Una vez que me indica syntax ok, reinicio el servicio de nginx y compruebo que escucha por https: 
```bash
sudo ss -tlnp | grep nginx
```

Ahora está bien, escucha por el puerto 443:
```bash
vagrant@lempCarla:~$ sudo ss -tlnp | grep nginx
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=1926,fd=5),("nginx",pid=1925,fd=5),("nginx",pid=1831,fd=5))
LISTEN 0      511          0.0.0.0:443       0.0.0.0:*    users:(("nginx",pid=1926,fd=13),("nginx",pid=1925,fd=13),("nginx",pid=1831,fd=13))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=1926,fd=6),("nginx",pid=1925,fd=6),("nginx",pid=1831,fd=6))
LISTEN 0      511             [::]:443          [::]:*    users:(("nginx",pid=1926,fd=14),("nginx",pid=1925,fd=14),("nginx",pid=1831,fd=14))
vagrant@lempCarla:~$
```

Compruebo desde la terminal: curl -vk https://localhost
Sin embargo, he detectado que WordPress sigue redirigiendo a una dirección incorrecta: `Location: https://localhost:8080/`

He estado buscando información y tengo que añadir estas líneas de comando en el provisionamiento de WordPress para que actualice las direcciones URL que he guardadas en la base de datos.
```
wp option update home "$WP_URL" --path="$WP_PATH" --allow-root
wp option update siteurl "$WP_URL" --path="$WP_PATH" --allow-root
```
Ahora ejecuto el provisionamiento y una vez terminado, desde el navegador cargo la url de WordPress con https. Pero me vuelve ha salir el mismo error.

Voy a buscar más información a ver de que puede ser el error porque ahora mismo no lo se. 

Después de mucho investigar lo que estaba mal es que el scripts lemp.sh solo estaba preparado para funcionar por HTTP, y cada vez que ejecutaba vagrant provision, el script volvía a escribir la configuración de Nginx desde cero y me borraba todo lo que yo había añadido a mano para el HTTPS. Para arreglarlo de forma definitiva, he metido directamente en este script la creación del certificado SSL y la configuración del puerto 443 con redirección automática desde el puerto 80 hacia https://localhost:8443, asegurándome también de avisar a PHP de que la conexión es segura y de que WordPress cargue bien todas sus páginas internas sin dar error 404.

Mi fallo ha sido que he verificado en todos los ficheros de scripts que se haya añadido el puerto 443 y modificado de http a https, salvo en el scripts de lemp.sh y por eso me estaba dando error.

Adjunto captura de como queda ahora esa parte del scripts de lemp.sh

![Modificación lemp.sh](images/solucion.png)

Ahora hago un vagrant provision para que se ejecuten los cambios y verifico desde el navergador si ahora si funciona https://localhost:8443
Adjunto la captura de que abre el wordpress correctamente.

![solucion https](images/solucion_https.png)


#### 9. Activar HTTP/2
Voy a configurar HTPP/2, el cual es es una versión mejorada del protocolo HTTP, que es el que utilizan los navegadores para comunicarse con los servidores web.

Para ello, abro el archivo de configuración de nginx y cambio las líneas de http que tenía por estas:
```bash
listen 443 ssl http2 default_server;
listen [::]:443 ssl http2 default_server;
```
Luego compruebo que la sintaxis esté correcta, `sudo nginx -t` y reinicio el servicio nginx.

Compruebo desde la terminal si funciona http/2 con el comando `curl -k -I --http2 https://localhost`

![http/2](images/http_2.png)


#### 10. Análisis de seguridad de WordPress con WPScan

  ##### 10.1 Instalar WPScan
  WPScan es una herramienta de auditoría de seguridad especializada en WordPress. Sirve para analizar una instalación y detectar posibles problemas de seguridad.
  
  Primero, instalo wpscan: `sudo apt install ruby-full ruby-dev build-essential -y` y `sudo gem install wpscan`
  
  Una vez instalado wpscan, voy a crear una carpeta para guardar los resultados de WPScan.
  `mkdir -p ~/auditoria-wpscan`

  ##### 10.2 Realizar el análisis inicial
  
  Ejecuto:
  ```bash
wpscan --url https://localhost --disable-tls-checks --format cli --output ~/auditoria-wpscan/antes.txt
```
  Con este comando lo que hago es analizar la instalación de WordPress, ignora la validación del certificado autofirmado y guardo el resultado en el fichero antes.txt

  Compruebo que se ha creado correctamente:
  ```bash
vagrant@lempCarla:~$ ls -lh ~/auditoria-wpscan/
total 4.0K
-rw-r--r-- 1 vagrant vagrant 2.8K Dec  1 12:55 antes.txt
vagrant@lempCarla:~$
```

  ##### 10.3 Prohibir la edición de temas y plugins desde el panel.
  
  Modifico el archivo de configuración de WordPress (wp-config.php) y añado esta línea `define('DISALLOW_FILE_EDIT', true);` para que se desactive la edición directa del código de los temas y plugins desde el panel de administración de WordPress, evitando que se puedan modificar archivos desde el navegador y mejorando así la seguridad de la instalación.

  ![edición configuración worpress para wpscan](images/wpscan.png)

  ##### 10.4 Ocultar la versión de Nginx
  Queremos evitar que el servidor muestre públicamente su número de versión. Esta información podría ayudar a un atacante a identificar posibles vulnerabilidades.

  Abro el fichero de configuración de nginx (`sudo nano /etc/nginx/nginx.conf`) y dentro del bloque http añado esta línea: `server_tokens off;`. Después compruebo la sintaxis y está correcta:
  ```bash
vagrant@lempCarla:~$ sudo nano /etc/nginx/nginx.conf
vagrant@lempCarla:~$ sudo nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
vagrant@lempCarla:~$
```
Luego reinicio nginx. 

  ##### 10.5 Ocultar la versión de WordPress
  WordPress puede mostrar su número de versión en el código HTML de la página. Queremos evitar que esa información sea visible públicamente.

  Para ocultar la versión de WordPress y mejorar la seguridad de la página, primero comprobé cuál era el tema que tenía activo mediante el comando wp theme list, viendo que se trataba de twentytwentyfive. Después, edité su archivo functions.php, añadiendo estes comandos:

![funtion.php](images/version_wp.png)

Para eliminar tanto la etiqueta generator del código HTML como el parámetro ver= de los archivos CSS y JS. Por último, guardé los cambios. 


  ##### 10.6 Eliminar archivos que muestran información innecesaria
  WordPress incluye algunos archivos que muestran información sobre la instalación, como readme.html y license.txt. No son necesarios para que la página funcione y la práctica indica que debo eliminarlos.

 Primero compruebo si existen:
 ```bash
vagrant@lempCarla:~$ ls -l /var/www/html/readme.html /var/www/html/license.txt
-rw-r--r-- 1 www-data www-data 19903 Dec  1 09:37 /var/www/html/license.txt
-rw-r--r-- 1 www-data www-data  7407 Dec  1 09:37 /var/www/html/readme.html
vagrant@lempCarla:~$
```

Ahora los elimino y luego compruebo que se hayan eliminado correctamente.
```bash
vagrant@lempCarla:~$ sudo rm -f /var/www/html/readme.html /var/www/html/license.txt
vagrant@lempCarla:~$ ls /var/www/html/readme.html /var/www/html/license.txt
ls: cannot access '/var/www/html/readme.html': No such file or directory
ls: cannot access '/var/www/html/license.txt': No such file or directory
```

  ##### 10.7 Limitar los intentos de inicio de sesión
  Cuando alguien intenta entrar en WordPress, tiene que introducir un usuario y una contraseña. Si una persona intenta adivinar la contraseña muchas veces, podría acabar consiguiendo acceso.

Para evitarlo, vamos a instalar un plugin que limita los intentos de acceso y bloquea temporalmente la dirección IP cuando se supera el límite establecido.

Primero instalo el pluggins necesario para este recurso: Limit Login Attempts Reloaded
Loq ue voy ha hacerlo es instalarlo, activarlo y por último comprobar.
```bash
  sudo -u www-data wp plugin install limit-login-attempts-reloaded
  sudo -u www-data wp plugin activate limit-login-attempts-reloaded
  sudo -u www-data wp plugin list
```
![instalación pluggins limitar acceso sesión](images/inicio_sesion.png)

  ###### 10.8 Configurar plugin
  Una vez instalado el plugin, debemos configurarlos para que tenga tantos intentos de inicio de sesión y tiempo de bloqueo de acceso.
  En mi caso, voy a establecer 4 intentos de inicio de sesión permitidos, 20min de tiempo de bloqueo y 4 bloqueos antes de un bloqueo prolongado.

  Primero voy a ver que configuración tiene guardado el plugin Limit Login Attempts Reloaded en la base de datos de WordPress.

  ![configuración del plugin](images/plugin_limit.png)
  
  Como muestra la captura, no aparecen opciones relacionadas con limit en la tabla de opciones de WordPress.

 Vamos a comprobar si el plugin tiene sus ajustes registrados. Ejecuto:
 ```bash
sudo -u www-data wp plugin get limit-login-attempts-reloaded
```
El resultado que devuelve es:
```bash
vagrant@lempCarla:/var/www/html$ sudo -u www-data wp plugin get limit-login-attempts-reloaded
+-------------+------------------------------------------------------------+
| Field       | Value                                                      |
+-------------+------------------------------------------------------------+
| name        | limit-login-attempts-reloaded                              |
| title       | Limit Login Attempts Reloaded                              |
| author      | Limit Login Attempts Reloaded                              |
| version     | 3.4.10                                                     |
| description | Block excessive login attempts and protect your site again |
|             | st brute force                                             |
|             | attacks. Simple, yet powerful tools to improve site perfor |
|             | mance.                                                     |
| status      | active                                                     |
+-------------+------------------------------------------------------------+
vagrant@lempCarla:/var/www/html$
```
Esto indica que este plugin está instalado y activo en WordPress y su función es bloquear intentos excesivos de inicio de sesión para proteger WordPress frente a ataques de fuerza bruta.

Lo que voy ha ha hacer ahora es desde el panel de administración de WordPress configurar directamnete el Limit Login Attempts Reloaded.
Los pasos a seguir son:
1. Acceder desde el navegador a https://localhost e iniciar sesión como administrador (carla_admin).
2. Una vez dentro, en la barra superior, en la lupa, busco Limit Login Attempts y pulso settings.
   ![establacer limites](images/wp_limit.png)

3. Bajo un poco y la sección de Lockout, pongo los límites que yo considere, en mi caso he puesto 4 allowed retries y 20 minutes lockout.
   ![limites](images/limites.png)

4. Y guardo la modificación, bajo hasta abajo y pulso Save Sttings.


  ###### 10.9 Pasar WPScan después del refuerzo.
  Se vuelve a ejecutar WPScan después de aplicar las medidas de seguridad para comprobar si han funcionado y si se ha reducido la información que muestra WordPress a posibles atacantes. Así podemos comparar los resultados del antes y el después y comprobar las mejoras realizadas.

  Ejecuto el segundo análisis: 
  ```bash
wpscan --url https://localhost --disable-tls-checks
```

Guardo el resultado en un fichero llamado wpscan_despues.txt
```bash
wpscan --url https://localhost --disable-tls-checks -o /home/vagrant/wpscan_despues.txt
```
Compruebo que se ha guardado correctamente:
```bash
vagrant@lempCarla:/var/www/html$ ls -l /home/vagrant/wpscan_despues.txt
-rw-r--r-- 1 vagrant vagrant 2723 Dec  1 16:52 /home/vagrant/wpscan_despues.txt
vagrant@lempCarla:/var/www/html$
```

  ###### 10.10 Comparar ambos análisis
  Necesitamos comparar ambos informes para identificar qué medidas de seguridad han funcionado y cuáles todavía debemos corregir.

  Consulto el análisis de antes del refuerzo:
  ```bash
  cat /home/vagrant/wpscan_antes.txt
```

  *Aclaración:* 
  Acabo de darme cuenta y acordarme que como hice los dos análisis en momentos diferentes, tenía los resultados guardados en carpetas distintas. Ahora los junto en la carpeta auditoria-wpscan para tenerlos mejor organizados y poder compararlos fácilmente.

  ```bash
vagrant@lempCarla:/var/www/html$ wpscan --url https://localhost --disable-tls-checks --format cli --output ~/auditoria-wpscan/despues.txt
vagrant@lempCarla:/var/www/html$ ls -lh ~/auditoria-wpscan/
total 8.0K
-rw-r--r-- 1 vagrant vagrant 2.8K Dec  1 12:55 antes.txt
-rw-r--r-- 1 vagrant vagrant 2.7K Dec  1 16:59 despues.txt
vagrant@lempCarla:/var/www/html$
```

Ahora consulto los análisis de antes y después de refuerzo:
```bash
cat ~/auditoria-wpscan/antes.txt
cat ~/auditoria-wpscan/despues.txt
```

| Hallazgo | Riesgo | Medida aplicada | Resultado después |
|---|---|---|---|
| Se mostraba la versión de WordPress. | Permite conocer la versión instalada y buscar posibles vulnerabilidades. | Ocultar la versión de WordPress. | WPScan sigue detectando la versión 7.1.5 mediante otros recursos. |
| Aparecía el archivo `readme.html`. | Muestra información de WordPress que no es necesario dejar visible. | Eliminar `readme.html` y otros archivos informativos. | En el segundo análisis ya no aparece. |
| Se mostraba la versión de Nginx. | Permite conocer información sobre el servidor utilizado. | Ocultar la versión de Nginx. | Versión de Nginx oculta. |
| Estaba permitida la edición de temas y plugins desde el panel. | Si alguien consigue acceder al panel, podría modificar archivos de WordPress. | Desactivar la edición desde el panel. | Edición desactivada. |
| No estaba limitado el número de intentos de inicio de sesión. | Facilita los intentos de acceso mediante fuerza bruta. | Limitar los intentos de inicio de sesión. | Intentos de inicio de sesión limitados. |

En la siguiente tabla recojo los principales hallazgos detectados durante la auditoría con WPScan, los riesgos que suponían y las medidas que he aplicado para mejorar la seguridad de WordPress. También indico el resultado obtenido después de volver a realizar el análisis.

**Entrega:**
El enunciado de la práctica indica que debo adjuntar en GitHub un fichero .env de ejemplo, como el que he aplicado en esta práctica pero sin contraseña ni datos relevantes. Por loq ue voy ha hacer es copiar el fichero con el nombre de .env.example y modificarlo para que no se vean las contraseñas. 


#### 11. Screencash
Adjunto el enlace del screencash del funcionamiento de la práctica con los requisitos establecidos en el enunciado.

[Vídeo screencash práctica Pila LEMP - WordPress](images/screencash_practica_LEMP.mp4)








