# Cluster Docker Swarm Local com Vagrant

Projeto de infraestrutura como código (IaC) que provisiona um **cluster Docker Swarm** em ambiente local, utilizando máquinas virtuais gerenciadas pelo **Vagrant** e **VirtualBox**. Ideal para estudos de orquestração de containers e para o portfólio de DevOps.

---

## Sobre o projeto

Este repositório automatiza a criação de um cluster Swarm completo com **1 nó Manager** e **3 nós Workers**. Cada máquina virtual recebe um IP fixo em rede privada, instala o Docker e se integra ao cluster de forma automática via scripts de provisionamento.

O objetivo é reproduzir, em escala de laboratório, a mesma lógica de um ambiente Swarm em produção — com inicialização do Manager, geração de token e join dos Workers — sem depender de cloud pública.

---

## Arquitetura

```
                    ┌─────────────────────────────────────┐
                    │         Host (seu computador)       │
                    │              Vagrant                │
                    └─────────────────┬───────────────────┘
                                      │
              ┌───────────────────────┼───────────────────────┐
              │                       │                       │
              ▼                       ▼                       ▼
     ┌────────────────┐    ┌────────────────┐    ┌────────────────┐
     │    master      │    │    node01      │    │    node02      │
     │  (Manager)     │◄──►│   (Worker)     │◄──►│   (Worker)     │
     │ 192.168.50.10  │    │ 192.168.50.11  │    │ 192.168.50.12  │
     └───────┬────────┘    └────────────────┘    └────────────────┘
             │
             │              ┌────────────────┐
             └─────────────►│    node03      │
                            │   (Worker)     │
                            │ 192.168.50.13  │
                            └────────────────┘
```

| Máquina  | Função  | IP privado     | Recursos   |
|----------|---------|----------------|------------|
| master   | Manager | 192.168.50.10  | 1 GB / 1 CPU |
| node01   | Worker  | 192.168.50.11  | 1 GB / 1 CPU |
| node02   | Worker  | 192.168.50.12  | 1 GB / 1 CPU |
| node03   | Worker  | 192.168.50.13  | 1 GB / 1 CPU |

---

## Tecnologias

| Tecnologia   | Uso no projeto                                      |
|--------------|-----------------------------------------------------|
| **Vagrant**  | Provisionamento e orquestração das VMs              |
| **VirtualBox** | Hipervisor local para as máquinas virtuais        |
| **Ubuntu 20.04 (focal64)** | Sistema operacional das VMs                |
| **Docker Engine** | Runtime de containers em todos os nós          |
| **Docker Swarm** | Orquestração nativa (Manager + Workers)         |
| **Bash**     | Scripts de instalação e join ao cluster             |

---

## Pré-requisitos

Antes de iniciar, instale no host:

1. [VirtualBox](https://www.virtualbox.org/wiki/Downloads) (6.x ou superior)
2. [Vagrant](https://www.vagrantup.com/downloads) (2.x ou superior)
3. Pelo menos **4 GB de RAM livre** (1 GB por VM) e ~10 GB de disco

Verifique as instalações:

```bash
vagrant --version
VBoxManage --version
```

---

## Estrutura do repositório

```
.
├── Vagrantfile   # Definição das 4 VMs (IPs, recursos, provisionamento)
├── master.sh     # Instala Docker, inicia o Swarm e grava o token
├── worker.sh     # Instala Docker e faz join no cluster
└── README.md     # Esta documentação
```

---

## Como subir o cluster

### 1. Clone o repositório

```bash
git clone <url-do-seu-repositorio>
cd docker02
```

### 2. Suba todas as máquinas

```bash
vagrant up
```

O Vagrant irá:

1. Baixar o box `ubuntu/focal64` (na primeira execução)
2. Criar as 4 VMs no VirtualBox
3. Executar `master.sh` no Manager (Docker + `swarm init` + token em `/vagrant`)
4. Executar `worker.sh` em cada Worker (Docker + `swarm join`)

> **Tempo estimado:** 10–20 minutos na primeira execução (download do box + pacotes).

### 3. Verifique os nós do cluster

No host, execute:

```bash
vagrant ssh master -c "docker node ls"
```

Saída esperada (exemplo):

```
ID                            HOSTNAME   STATUS    AVAILABILITY   MANAGER STATUS   ENGINE VERSION
xxxx *                        master     Ready     Active         Leader           24.x.x
yyyy                          node01     Ready     Active                          24.x.x
zzzz                          node02     Ready     Active                          24.x.x
wwww                          node03     Ready     Active                          24.x.x
```

### 4. (Opcional) Acesse uma VM interativamente

```bash
vagrant ssh master
vagrant ssh node01
```

---

## Comandos úteis

| Ação                         | Comando                                      |
|------------------------------|----------------------------------------------|
| Status das VMs               | `vagrant status`                             |
| Listar nós do Swarm          | `vagrant ssh master -c "docker node ls"`     |
| Reprovisionar sem recriar   | `vagrant provision`                          |
| Desligar todas as VMs        | `vagrant halt`                               |
| Remover todas as VMs         | `vagrant destroy -f`                         |
| Recriar do zero              | `vagrant destroy -f && vagrant up`           |

---

## Como funciona o provisionamento

1. **Master** instala o Docker, executa `docker swarm init --advertise-addr 192.168.50.10` e salva o token de worker em `/vagrant/worker_token`.
2. **Workers** instalam o Docker, aguardam o arquivo de token (evitando race condition) e executam `docker swarm join` apontando para o Manager.
3. A pasta `/vagrant` é o *synced folder* padrão do Vagrant — o mesmo diretório do projeto no host é montado em todas as VMs, permitindo compartilhar o token sem SSH entre nós.

---

## Observações

- Os scripts usam `set -e` para falhar cedo em caso de erro.
- O `worker.sh` tenta ler o token por até ~5 minutos antes de abortar.
- Recursos (1 GB / 1 CPU) são intencionalmente modestos para rodar em notebooks.
- Este ambiente é para **estudo e demonstração**; não use em produção sem endurecimento de segurança (firewall, TLS, secrets, etc.).

---

## Autor

Projeto desenvolvido como parte do desafio de DevOps da **Digital Innovation One (DIO)**.

---

## Licença

Este projeto está sob a licença MIT. Sinta-se livre para usar, adaptar e compartilhar.
