# Fedora 45 base VM, a small @core install like the plain Fedora images that cloud and VM providers offer. Built by testlab-vm.
text
poweroff
lang en_US.UTF-8
keyboard us
timezone UTC --utc
network --bootproto=dhcp --onboot=yes
rootpw --lock
repo --name=updates --metalink=https://mirrors.fedoraproject.org/metalink?repo=updates-released-f$releasever&arch=$basearch
zerombr
clearpart --all --initlabel
reqpart
part / --fstype=ext4 --size=1024 --grow
bootloader --append="console=tty0 console=ttyS0,115200n8 console=ttyAMA0,115200n8"

%packages
@core
cloud-init
cloud-utils-growpart
qemu-guest-agent
vim-enhanced
htop
-firewalld
%end

%post
# Leave nothing machine specific behind, so every clone starts fresh.
truncate -s 0 /etc/machine-id
rm -f /etc/ssh/ssh_host_* /root/anaconda-ks.cfg /root/original-ks.cfg
cloud-init clean --logs
dnf clean all
%end
