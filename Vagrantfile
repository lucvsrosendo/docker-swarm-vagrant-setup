# -*- mode: ruby -*-
# vi: set ft=ruby :
#
# Vagrantfile — Cluster Docker Swarm local (1 Manager + 3 Workers)
# Desafio DIO | Ambiente de laboratório com VirtualBox
#
# Uso:
#   vagrant up          # sobe todas as VMs e executa o provisionamento
#   vagrant destroy -f  # remove todas as VMs
#

Vagrant.configure("2") do |config|

  # Box leve e estável (Ubuntu 20.04 LTS)
  config.vm.box = "ubuntu/focal64"

  # ---------------------------------------------------------------
  # Configuração comum a todas as VMs (VirtualBox)
  # ---------------------------------------------------------------
  config.vm.provider "virtualbox" do |vb|
    vb.memory = 1024   # 1 GB de RAM — suficiente para Swarm em lab
    vb.cpus   = 1      # 1 vCPU por máquina
  end

  # ---------------------------------------------------------------
  # MASTER — nó Manager do Swarm
  # ---------------------------------------------------------------
  config.vm.define "master" do |master|
    master.vm.hostname = "master"
    # IP fixo na rede privada host-only
    master.vm.network "private_network", ip: "192.168.50.10"

    # Script de provisionamento específico do Manager
    master.vm.provision "shell", path: "master.sh"
  end

  # ---------------------------------------------------------------
  # WORKERS — nós Worker do Swarm (node01, node02, node03)
  # ---------------------------------------------------------------
  {
    "node01" => "192.168.50.11",
    "node02" => "192.168.50.12",
    "node03" => "192.168.50.13"
  }.each do |name, ip|
    config.vm.define name do |node|
      node.vm.hostname = name
      node.vm.network "private_network", ip: ip

      # Mesmo script para todos os workers
      node.vm.provision "shell", path: "worker.sh"
    end
  end

end
