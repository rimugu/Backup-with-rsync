# Backup-with-rsync
syncs files between pc and celllphone with termux #  sshd must be running (either manually execute "sshd") or termux service #  rsync must be installed in all machines, in windows machine with wsl

*** backupfilesrsync presentation

This requires quiet a bit of initial setup, termux, wsl, ssh keys, etc.
But once setup can run without much intervention with standard tools much faster than many sync tools.



*** backupfilesrsync setup

Intall termux in android
	https://f-droid.org/en/packages/com.termux/
Enable termux storage access, this may be required after every termux update
	termux termux-setup-storage
Install sshd in termux
	pkg install sshd
ssh connection must be stablished at least once before using
	ssh -v u0_a174@192.168.0.197 -p 8022
	record your termux user password here: 12230
Install windows subsystem for linux (if is not in Linux)
	wsl --install
	Select ubuntu 
Create ssh keys
	See backupfilesrsync ssh keys
If using WSL, wsl files can be accessed from the windows using
	\\wsl$\Ubuntu\home
If using WSL, configurations
	#C:\Users\<UserName>\.wslconfig
	#[wsl2]
	#networkingMode=mirrored
	#powershell wsl --shutdown
Copy script.d and config.d files into the pc
Change permissions on backupfilesrsync.sh
	chmod 744 backupfilesrsync.sh
Modify config.d/backupfilesrsync.conf with the appropriate local values
	
	
	
*** backupfilesrsync Usage

Usage: backupfilesrsync {--to |--from |--ToFrom |--FromTo} [--delete]
~/scripts.d/backupfilesrsync.sh --to --delete
~/scripts.d/backupfilesrsync.sh --from --delete

can be added to .bashrc for alias
alias backupfiles='~/scripts.d/backupfilesrsync.sh --to --delete'



**** backupfilesrsync ssh keys

To set up a public key in PuTTY, you need to generate a key pair using PuTTYgen, save the keys, and copy the public key to your remote server.Here is the step-by-step process.
1. Generate Key Pair
Open PuTTYgen (installed alongside PuTTY).
Choose RSA or ED25519 at the bottom.
Click Generate.
Move your mouse randomly in the blank area.
2. Save Your Keys
Type a Key passphrase to secure your key.
Click Save private key (saves as a .ppk file).
Click Save public key (for backup).
Copy the text from the box labeled "Public key for pasting into OpenSSH authorized_keys file".
3. Add Public Key to Server
Log into your remote server using your password.
Open your authorized keys file:
	nano ~/.ssh/authorized_keys
Paste the copied text on a new line.
Save and close the file (Ctrl+O, then Ctrl+X).
Set correct permissions if needed:
	chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys



*** backupfilesrsync TODO

Extend backupfilesrsync setup
Complete backupfilesrsync ssh keys



*** backupfilesrsync notes

#dos2unix backupfiles.sh

#rsync --version
#rsync --protocol=31
#-o TCPKeepAlive=yes -o ClientAliveInterval=60 -o ClientAliveCountMax=99999
#rsync -e 'ssh -o ServerAliveInterval=60' ...
#rsync -vv
#ssh -vv
#rsync --force --preallocate --ipv4 --compress

#rsync: connection unexpectedly closed (0 bytes received so far) [sender] #check on user whoami
#rsync error: error in IPC code (code 14) #test without --delete # try the example for rsync below
#ssh -p 8022 u0_a174@192.168.0.172
#ssh -p 8022 -i $baseFolder.ssh/id_rsa 192.168.0.197
#rsync --progress --times --recursive --links --update --stats --human-readable --exclude .thumbnails -e 'ssh -p 8022 -i /home/osmc/.ssh/osmc.id_rsa' /media/Elements/Audio/TremendaCorte/  u0_a174@192.168.0.197:/sdcard/TremendaCorte
#rsync --progress --partial --times --recursive --links --update --stats --human-readable --exclude .thumbnails --exclude desktop.ini -e 'ssh -p 8022 -i $baseFolder.ssh/id_rsa' '/mnt/c/Users/fhernandez7/OneDrive - DXC Production/Documents/Fabian/Notes' 192.168.0.197:/sdcard/ --delete
#rsync --port=8022 --progress --partial --times --recursive --links --update --stats --human-readable --exclude .thumbnails --exclude desktop.ini  '/mnt/c/Users/fhernandez7/OneDrive - DXC Production/Documents/Fabian/Notes' u0_a214@192.168.0.197:8022/sdcard/   DONT WORK
#rsync '/mnt/c/Users/fhernandez7/OneDrive - DXC Production/Documents/Fabian/Notes' u0_a214@192.168.0.197:8022/sdcard/

#alias osmc2='ssh -v -p 8022 osmc@201.146.142.184'
#osmcto() {
#	echo /sdcard/
#	rsync --progress --times --recursive --links --update --stats --human-readable --exclude .thumbnails -e 'ssh -p 8022 -i $baseFolder.ssh/id_rsa' "/mnt/c/Users/fhernandez7/OneDrive - DXC Production/Documents/Fabian/$1" osmc@201.146.142.184:/media/Elements/"$2" 
#}
#osmcfrom() {
#	echo /sdcard/
#	rsync --progress --times --recursive --links --update --stats --human-readable --exclude .thumbnails -e 'ssh -p 8022 -i $baseFolder.ssh/id_rsa' osmc@201.146.142.184:/media/Elements/"$1" "/mnt/c/Users/fhernandez7/OneDrive - DXC Production/Documents/Fabian/$2" 
#}
