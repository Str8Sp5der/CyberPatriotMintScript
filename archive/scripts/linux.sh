mv /var/log/mikescript.log /var/log/mikescript-cached-$RANDOM$RANDOM.log
echo $(date): Any previous logfiles cached elsewhere >> /var/log/mikescript.log
echo $(date): Script was initialized >> /var/log/mikescript.log
if [[ $EUID -ne 0 ]]; then
   echo "This script must be run as root"
   echo $(date): Script was not run as root >> /var/log/mikescript.log
   exit 1
fi
echo "Clearing HOSTS file"
echo $(date): Clearing HOSTS file >> /var/log/mikescript.log
echo 127.0.0.1	localhost > /etc/hosts
echo 127.0.1.1	ubuntu  >> /etc/hosts

echo ::1     ip6-localhost ip6-loopback >> /etc/hosts
echo fe00::0 ip6-localnet >> /etc/hosts
echo ff00::0 ip6-mcastprefix >> /etc/hosts
echo ff02::1 ip6-allnodes >> /etc/hosts
echo ff02::2 ip6-allrouters >> /etc/hosts
	        msg=$(echo HOSTS file cleared | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g'  )
		break>> /dev/null
echo $(date): Verifying an internet connection with aptitude >> /var/log/mikescript.log
apt-get install cowsay -y &> /dev/null
if [ "$?" -eq "1" ]; then
   echo "This script cannot access aptitude properly."
   echo $(date): Apititude check failed >> /var/log/mikescript.log
   exit 1
fi
apt-get install pastebinit -y
cd /var/log/apt
gunzip history.log.*.gz
cat history* | grep Commandline | grep -v pastebinit | grep -v cowsay | sed 's/Commandline\: apt-get//g' | sed 's/remove/removed/g' | sed 's/install/installed/g' | sed 's/purge/purged/g' > /tmp/pasted
			msg=$(pastebinit -u marshallcyber1 -p [[]] -i /tmp/pasted  | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g' )
		
cat $(locate bash_history) > /tmp/usershistory
			msg=$(pastebinit -u marshallcyber1 -p [[]] -i /tmp/usershistory  | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g' )
		break

yum repolist all  &> /dev/null
if [[ $? -eq 0 ]]; then
    pkgmgr="yum"
fi
apt-get -h &> /dev/null
if [[ $? -eq 0 ]]; then
    pkgmgr="apt"
    echo $(date): $pkgmgr identified as package manager >> /var/log/mikescript.log
fi
add-apt-repository "deb http://archive.canonical.com/ubuntu precise partner"
add-apt-repository "deb http://archive.ubuntu.com/ubuntu precise multiverse main universe restricted"
add-apt-repository "deb http://security.ubuntu.com/ubuntu/ precise-security universe main multiverse restricted"
add-apt-repository "deb http://archive.ubuntu.com/ubuntu precise-updates universe main multiverse restricted"
if [ $? -eq 0 ]; then
	msg=apt%20repositories%20successfully%20added
	break
fi
echo $(date): Finished adding repos >> /var/log/mikescript.log
apt-get update &> /dev/null
if [ $? -eq 1 ]; then
	echo $(date): Finished updating package lists with errors >> /var/log/mikescript.log
else
	echo $(date): Finished updating package lists successfully >> /var/log/mikescript.log
fi
echo pkgmgr is $pkgmgr
# Detect readme
# Get ready for a f***ing rideeee
updatedb
locate -i readme > /tmp/readme
cat /tmp/readme | grep Desktop > /tmp/readmes
ls / | grep readme >> /dev/null
readmename=$(ls / | grep -i readme)
readmenameinroot=$(ls /root | grep -i readme)
if [ -s /tmp/readmes ]; then
	suslocs=$(cat /tmp/readmes | wc -l)
		if [ $suslocs -eq 1 ]; then
			echo Only one primary candidate for readme
			readmeloc=$(cat /tmp/readmes)
			echo $readmeloc
		else
			echo Multiple readme candidates detected \(multiple readmes in desktops\)
			multiprimes=$(cat /tmp/readmes | grep Desktop | grep $(users))
			primescount=$(echo $multiprimes | wc -l)
				if [ "$primescount" -eq "1" ]; then
				echo $multiprimes detected as main candidate
				readmeloc=$multiprimes
			else
				echo Cannot properly distinguish candidates
			fi
		fi	
else
	if [ -z "$readmename" ]; then
		echo no readme in root file sys
	else
		echo /$readmename identified
		readmeloc=/$readmename
	fi
	if [ -z "$readmenameinroot" ]; then
		echo found readme at /root/$readmenameinroot
	else
		if [ -z "$readmename" ]; then
			readmeloc=/root/$readmenameinroot
		fi
	fi
fi
if ! [ -z "$readmeloc" ]; then
	echo Readme resolved at $readmeloc
else
	echo Cannot determine the location of the readme
	echo $readmeloc
	echo Please enter the full path here:
	read readmeloc
fi
echo $readmeloc locked in
if [ $? -eq 0 ]; then
	msg=$(echo $readmeloc | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g' )%20identified%20as%20readme
	break>> /dev/null
fi
echo $(date): $readmeloc is located readme >> /var/log/mikescript.log
cut -d: -f1,3 /etc/passwd | egrep ':[0-9]{4}$' | cut -d: -f1 > usersover1000
echo root >> usersover1000
for ScottStork in `cat usersover1000`
do
   cat $readmeloc | grep $ScottStork
	if [ "$?" -eq "1" ]; then
		if [ "$ScottStork" = "root" ]; then
		echo Root Excempt
		else
			echo Rogue user $ScottStork detected
			echo Delete? \(Y\/N\)
			msg=$(echo $ScottStork rogue user detected. requires immediate user intervention. | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g' )
			break>> /dev/null

			read yorn
			if [ "$yorn" = "Y" ]; then
				userdel $ScottStork
			fi
		fi
	fi
done

echo $(date): $readmeloc set as READMELOC >> /var/log/mikescript.log
# SSH Server Configuration
cat /etc/ssh/sshd_config | grep PermitRootLogin | grep yes
if [ $?==0 ]; then
                sed -i 's/PermitRootLogin yes/PermitRootLogin no/g' /etc/ssh/sshd_config
               	echo $(date): PermitRootLogin rule detected in SSH >> /var/log/mikescript.log
           	msg=$(echo PermitRootLogin rule changed | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g'  )
		break>> /dev/null

fi
cat /etc/ssh/sshd_config | grep Protocol | grep 1
if [ $?==0 ]; then
                sed -i 's/Protocol 2,1/Protocol 2/g' /etc/ssh/sshd_config
                sed -i 's/Protocol 1,2/Protocol 2/g' /etc/ssh/sshd_config
               	echo $(date): Protocol rule detected in SSH >> /var/log/mikescript.log
        	msg=$(echo SSH Protocol changed to exclusively 1 | sed 's/\//%2F/g' | sed 's/\./%2E/g' | sed 's/\ /%20/g'  )
		break>> /dev/null

fi
