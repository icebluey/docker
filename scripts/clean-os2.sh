#!/usr/bin/env bash
export PATH=$PATH:/bin:/sbin:/usr/bin:/usr/sbin:/usr/local/bin:/usr/local/sbin
TZ='UTC'; export TZ
df -Th
rm -fr /etc/resolv.conf
echo "nameserver 8.8.8.8" >/etc/resolv.conf 

apt update -y -qqq
apt autoremove --purge -y needrestart || : 

for service in snapd.service snapd.socket docker.service containerd.service postgresql.service mysql.service mysqld.service systemd-resolved.service systemd-timesyncd unattended-upgrades udisks2.service; do
    systemctl stop "$service" >/dev/null 2>&1 || :
done
for service in snapd.service snapd.socket docker.service containerd.service postgresql.service mysql.service mysqld.service systemd-resolved.service systemd-timesyncd unattended-upgrades udisks2.service; do
    systemctl disable "$service" >/dev/null 2>&1 || :
done

rm -f /tmp/.installedpackages.tmp.txt
dpkg -l | awk 'NR > 5 && NF >= 2 {print $2}'| sort -V | uniq >/tmp/.installedpackages.tmp.txt
for i in php lxd snap postgresql mysql mssql msodbcsql firefox firebird google-chrome dotnet microsoft mono- powershell llvm docker container podman; do
  if grep -q -i "^${i}" /tmp/.installedpackages.tmp.txt; then
    apt autoremove --purge -y --allow-remove-essential "^${i}.*"
  fi
done
rm -f /tmp/.installedpackages.tmp.txt

apt autoremove --purge -y crun; apt autoremove --purge -y runc

rm -fr ~/snap /snap /var/snap /var/lib/snapd /var/cache/snapd /usr/lib/snapd /tmp/snap*
rm -fr /var/lib/docker* /var/lib/containerd* /usr/libexec/docker* /etc/docker* /etc/containerd*
rm -fr /var/lib/postgresql* /var/lib/mysql*

apt install -y wget ca-certificates openssl curl
apt install -y binutils coreutils util-linux findutils diffutils sed gawk grep file tar gzip bzip2 xz-utils
apt install -y util-linux-extra || true

apt install -y make gcc g++ m4 pkg-config perl libperl-dev groff-base dpkg-dev cmake
apt install -y autoconf autoconf-archive autogen automake autopoint autotools-dev libtool m4 bison flex
apt install -y libseccomp-dev libseccomp2 gperf

apt install -y chrony
systemctl stop chrony.service
sed 's/^\(pool\|server\|refclock\)/#\1/g' -i /etc/chrony/chrony.conf
sed -i '1i\
server time1.google.com iburst minpoll 4 maxpoll 5\
server time2.google.com iburst minpoll 4 maxpoll 5\
server time3.google.com iburst minpoll 4 maxpoll 5\
server time4.google.com iburst minpoll 4 maxpoll 5\
server time.apple.com iburst minpoll 4 maxpoll 5' /etc/chrony/chrony.conf
sleep 2
systemctl start chrony.service
systemctl enable chrony.service
sleep 2
chronyc makestep
sleep 1
hwclock -w

df -Th
exit
