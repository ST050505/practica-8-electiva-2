FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Paquetes básicos + SSH + sudo + python
RUN apt-get update && apt-get install -y \
    openssh-server sudo python3 python3-apt apt-transport-https ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Preparar sshd
RUN mkdir -p /var/run/sshd
# Permitir autenticación por password (útil para pruebas con Ansible)
RUN sed -ri 's/^#?PasswordAuthentication .*/PasswordAuthentication yes/g' /etc/ssh/sshd_config \
 && sed -ri 's/^#?PermitRootLogin .*/PermitRootLogin no/g' /etc/ssh/sshd_config \
 && sed -ri 's/^#?UsePAM .*/UsePAM yes/g' /etc/ssh/sshd_config

# Crear usuario ansible con sudo sin password
RUN useradd -m -s /bin/bash ansible \
 && echo "ansible:ansible" | chpasswd \
 && usermod -aG sudo ansible \
 && echo "ansible ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ansible \
 && chmod 440 /etc/sudoers.d/ansible

EXPOSE 22

# Comando por defecto: arrancar sshd en primer plano
CMD ["/usr/sbin/sshd","-D"]