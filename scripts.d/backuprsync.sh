#!/bin/bash
set -o pipefail
source ~/config.d/backuprsync.conf
if [ $? -ne 0 ] ; then   
	echo "Configuration not found" 
	exit 1
fi

################################################################################
#
#  Script Name: backupfilesrsync.sh
#  Author: rimugu
#  Date Last Modified: 2026-12-12
#  Description: syncs files between pc and celllphone with termux
#  sshd must be running (either manually execute "sshd") or termux service
#  rsync must be installed in all machines, in windows machine with wsl
#
# 1. Use backupfilesrsync {--to |--from |--ToFrom |--FromTo} [--delete|--size-only|--dry-run]
# 2. Return for status
#	 0     Success
#	 1     Syntax or usage error
#	 2     Protocol incompatibility
#	 3     Errors selecting input/output files, dirs
#	 4     Requested action not supported: an attempt was made to manipulate 64-bit
#	       files on a platform that cannot support them; or an option was specified
#	       that is supported by the client and not by the server.
#	 5     Error starting client-server protocol
#	 6     Daemon unable to append to log-file
#	10     Error in socket I/O
#	11     Error in file I/O
#	12     Error in rsync protocol data stream
#	13     Errors with program diagnostics
#	14     Error in IPC code
#	20     Received SIGUSR1 or SIGINT
#	21     Some error returned by waitpid()
#	22     Error allocating core memory buffers
#	23     Partial transfer due to error
#	24     Partial transfer due to vanished source files
#	25     The --max-delete limit stopped deletions
#	30     Timeout in data send/receive
#	35     Timeout waiting for daemon connection
#
# pkill sshd
################################################################################

#Obtain current date YYYMMDDHHMMSS format
currentDate=$(date +%Y-%m-%dT%H:%M:%S%z)
errorCode=0

param1=$1

rm -f $toOutput
rm -f $baseFolder/logs.d/rsync.log
touch $baseFolder/logs.d/rsync.log

Result=0

my_rsync() {
	echo rsync --progress --force --ipv4 --partial --recursive --links --update --times --modify-window=2 --stats --prune-empty-dirs --human-readable --log-file=$baseFolder/logs.d/rsync.log --exclude '.thumbnails' --exclude 'desktop.ini' -e " 'ssh -p 8022 -i '$baseFolder'/.ssh/id_rsa'\" "$@"  |& tee -a $toOutput
	#test --itemize-changes --dry-run 
	# --size-only fixes timestamps
	rsync --progress --force --ipv4 --partial --recursive --links --update --times --modify-window=2 --stats --prune-empty-dirs --human-readable --log-file=$baseFolder/logs.d/rsync.log --exclude '.thumbnails' --exclude 'desktop.ini' -e 'ssh -p 8022 -i '$baseFolder'/.ssh/id_rsa' "$@" |& tee -a $toOutput
	
	rsyncResult=$?

	if [ $rsyncResult -ne 0 ] ; then   
		errorCode=$((errorCode + 1))
		echo -e "Error Count: ${ERROR}$errorCode${NC}"  |& tee -a $toOutput
		echo " " |& tee -a $toOutput
	fi
}


finish_script (){
	echo " " |& tee -a $toOutput
	echo -e "${ALERT}-------------------------------------------${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
	
	echo -e "Total Errors: 	${ERROR}${errorCode}${NC}" |& tee -a $toOutput
	currentDate=$(date +%Y-%m-%dT%H:%M:%S%z)
	echo -e "End Time:	${ALERT}$currentDate${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
	echo "Use backupfilesrsync {--to |--from |--ToFrom |--FromTo} [--delete|--size-only|--dry-run]"
	echo " " |& tee -a $toOutput
		
	exit $Result
}
	
#Main
echo " " |& tee -a $toOutput
echo "BACKING UP FILES WITH RSYNC" |& tee -a $toOutput
echo $currentDate  |& tee -a $toOutput
echo " " |& tee -a $toOutput
echo "Use backupfilesrsync {--to |--from |--ToFrom |--FromTo} [--delete|--size-only|--dry-run]"
echo "Base Folder =		$baseFolder"  |& tee -a $toOutput
echo "Base PC Folder =	$basePCFolder"  |& tee -a $toOutput
echo "Base Cell Folder =	$baseCellFolder"  |& tee -a $toOutput
echo "Folders to Backup =	$folderToBackup" |& tee -a $toOutput
echo "Cell IP =		$cellIP"  |& tee -a $toOutput
echo "User =			$user"  |& tee -a $toOutput
echo "Param 1 =		${param1}" |& tee -a $toOutput
echo "Param 2 =		${2}" |& tee -a $toOutput
echo "rsync options=	$rsyncOptions"  |& tee -a $toOutput

echo " " |& tee -a $toOutput
echo -e "${ALERT}-------------------------------------------${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
echo " " |& tee -a $toOutput


for folder in $folderToBackup
do
	
	folderFrom="$basePCFolder$folder"
	folderTo="$baseCellFolder"
	
	if [ "$param1" = "--to" ] ; then

		echo -e "Backing up ${ERROR}TO ${ALERT}${folder}${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
		echo " " |& tee -a $toOutput
		echo folderFrom = $folderFrom
		echo folderTo = $folderTo
		my_rsync "${folderFrom}" ${cellIP}:${folderTo} $2
		Result=$?
		echo " " |& tee -a $toOutput
	
	elif [ "$param1" = "--from" ] ; then
	
		folderFrom="$baseCellFolder$folder"
		folderTo="$basePCFolder"
		echo -e "Backing up ${ERROR}FROM ${ALERT}${folder}${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
		echo " " |& tee -a $toOutput
		echo folderFrom = $folderFrom
		echo folderTo = $folderTo
		my_rsync ${cellIP}:${folderFrom} "${folderTo}" $2
		Result=$?
		echo " " |& tee -a $toOutput
		
	elif [ "$param1" = "--ToFrom" ] ; then
	
		echo -e "Backing up ${ERROR}TO ${ALERT}${folder}${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
		echo " " |& tee -a $toOutput
		echo folderFrom = $folderFrom
		echo folderTo = $folderTo
		my_rsync "${folderFrom}" ${cellIP}:${folderTo} $2
		Result=$?
		echo " " |& tee -a $toOutput
	
		folderFrom="$baseCellFolder$folder"
		folderTo="$basePCFolder"
		echo -e "Backing up ${ERROR}FROM ${ALERT}${folder}${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
		echo " " |& tee -a $toOutput
		echo folderFrom = $folderFrom
		echo folderTo = $folderTo
		my_rsync ${cellIP}:${folderFrom} "${folderTo}" $2
		Result=$?
		echo " " |& tee -a $toOutput
		
	elif [ "$param1" = "--FromTo" ] ; then
	
		folderFrom="$baseCellFolder$folder"
		folderTo="$basePCFolder"
		echo -e "Backing up ${ERROR}TO ${ALERT}${folder}${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
		echo " " |& tee -a $toOutput
		echo folderFrom = $folderFrom
		echo folderTo = $folderTo
		my_rsync "${folderFrom}" ${cellIP}:${folderTo} $2
		Result=$?
		echo " " |& tee -a $toOutput
	
		folderFrom="$baseCellFolder$folder"
		folderTo="$basePCFolder"
		echo -e "Backing up ${ERROR}FROM ${ALERT}${folder}${NC}" |& tee >(sed 's/\x1b\[[0-9;]*m//g' >> $toOutput)
		echo " " |& tee -a $toOutput
		echo folderFrom = $folderFrom
		echo folderTo = $folderTo
		my_rsync ${cellIP}:${folderFrom} "${folderTo}" $2
		Result=$?
		echo " " |& tee -a $toOutput
		
	else 
		
		echo " " |& tee -a $toOutput
		echo "Usage: backupfilesrsync {--to |--from |--ToFrom |--FromTo} [--delete]" |& tee -a $toOutput
		
		finish_script
		
	fi

done

#echo " " |& tee -a $toOutput
#echo -e "${ERROR}MyIP${NC}" |& tee -a $toOutput
#date -u --iso-8601=s > ~/myip.txt
#curl --location --ipv4 ifconfig.me >> ~/myip.txt
#my_rsync ~/myip.txt $user@${cellIP}:${baseCellFolder}
#echo " " |& tee -a $toOutput


finish_script
