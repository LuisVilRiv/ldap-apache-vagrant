Vagrant.configure("2") do |config|
  config.vm.box = "debian/bookworm64"
  config.vm.synced_folder ".", "/vagrant", disabled: true

  config.vm.provider :libvirt do |lv|
    lv.memory = 1024
    lv.cpus = 1
    lv.uri = "qemu:///system"
  end

  maquinas = {
    "negocio" => "192.168.57.7",
    "ldap"    => "192.168.57.8",
  }

  maquinas.each do |nombre, ip|
    config.vm.define nombre do |m|
      m.vm.hostname = "#{nombre}.luis.test"
      m.vm.network "private_network", ip: ip, libvirt__network_name: "ldap-net", libvirt__dhcp_enabled: false
      m.vm.provision "shell", path: "provision/base.sh"
      m.vm.provision "shell", path: "provision/#{nombre}.sh"
    end
  end
end
