FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# 1. Install services, tools, and curl
RUN apt-get update && apt-get install -y \
    openssh-server vsftpd ftp apache2 libapache2-mod-php \
    sudo john net-tools curl \
    && rm -rf /var/lib/apt/lists/*

# 2. Setup RockYou wordlist (Direct download to bypass missing Ubuntu package)
RUN mkdir -p /usr/share/wordlists && \
    curl -L https://github.com/brannondorsey/naive-hashcat/releases/download/data/rockyou.txt -o /usr/share/wordlists/rockyou.txt

# 3. Setup environment directories
RUN echo "ServerName localhost" >> /etc/apache2/apache2.conf
RUN mkdir -p /var/run/sshd /var/run/vsftpd/empty && chmod 0755 /var/run/sshd

# 4. User Configuration (Forcing SHA-512 for John the Ripper compatibility)
RUN useradd -m -s /bin/bash shade && echo 'shade:D0gsDogsD0gs!!!' | chpasswd -c SHA512
RUN echo "shade ALL=(root) NOPASSWD: /usr/bin/cat /etc/shadow" > /etc/sudoers.d/shade_limit
RUN chmod 0440 /etc/sudoers.d/shade_limit

RUN useradd -m -s /bin/bash spectre && echo 'spectre:princess' | chpasswd -c SHA512
RUN useradd -m -s /bin/bash void && echo 'void:Kj9#fL29!pQx7zR@m' | chpasswd -c SHA512
RUN useradd -m -s /bin/bash abyss && echo 'abyss:Vn4$T6bY*9pLq2#Z!' | chpasswd -c SHA512
RUN useradd -m -s /bin/bash eclipse && echo 'eclipse:Xh7&M1pWq9*Lz2!K' | chpasswd -c SHA512

# 5. Hints and READMEs
RUN echo "Go to a certain file that you wouldn't want an intruder poking around in. It's the path to the second half of the flag..." > /home/shade/README.md
RUN chown shade:shade /home/shade/README.md

RUN echo "The flag isn't here. You'll need to use the right protocol to find where I've hidden it. But I heard the creator has bad memory so he reuses passwords..." > /home/spectre/README.md
RUN chown spectre:spectre /home/spectre/README.md

# 6. Hiding the FTP Root (Obscurity Logic)
# Hidden in a system-looking path to prevent easy discovery via shell
RUN mkdir -p /var/lib/ftp-sys-0.1.42/data
RUN echo "X2MwbXAhZXQzfQ==" > /var/lib/ftp-sys-0.1.42/data/flag.txt

RUN chown -R root:root /var/lib/ftp-sys-0.1.42
RUN chmod 755 /var/lib/ftp-sys-0.1.42
RUN chmod 755 /var/lib/ftp-sys-0.1.42/data
RUN chmod 644 /var/lib/ftp-sys-0.1.42/data/flag.txt

# 7. VSFTPD Configuration
RUN echo "spectre" > /etc/vsftpd.user_list
RUN echo "listen=YES\n\
listen_address=127.0.0.1\n\
anonymous_enable=NO\n\
local_enable=YES\n\
write_enable=NO\n\
chroot_local_user=YES\n\
allow_writeable_chroot=NO\n\
local_root=/var/lib/ftp-sys-0.1.42/data\n\
userlist_enable=YES\n\
userlist_file=/etc/vsftpd.user_list\n\
userlist_deny=NO\n\
secure_chroot_dir=/var/run/vsftpd/empty\n\
background=NO" > /etc/vsftpd.conf

# 8. SSH and Web Cleanup
RUN sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
RUN rm -f /var/www/html/index.html

EXPOSE 22 80

CMD service ssh start && service apache2 start && /usr/sbin/vsftpd /etc/vsftpd.conf
