
Vagrant.configure("2") do |config|

  # sistema operativo
  config.vm.box = "debian/bookworm64"

  # Nombre de la máquina
  config.vm.hostname = "lempCarla"

  # recursos de la vm
  config.vm.provider "virtualbox" do |vb|
    vb.name = "lempCarla"
    vb.memory = 2048
    vb.cpus = 2
  end

  # Redirección de puertos entre host y vm
  config.vm.network "forwarded_port",
    guest: 80, host: 8080

  config.vm.network "forwarded_port",
    guest: 443, host: 8443

  # ejecutar provisionamiento lemp.sh
  config.vm.provision "shell",
    path: "provision/lemp.sh"

  # ejecutar provisionamiento wordpress
  config.vm.provision "shell", 
    path: "provision/wordpress.sh"

end

