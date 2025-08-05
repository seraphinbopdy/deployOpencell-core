#!/bin/bash
#
# Author : Antoine Michea
# Copyrigth : Opencell 2023
# Distribution : Not allowed
# Licence : Entreprise Edition
#
#
# Opencell Containers Try Installer Script
#
# Homepage: https://opencellsoft.com
# Requires: bash, mv, rm, type, curl, tar (or unzip on OSX and Windows)
#
# This is an experimental script that deploy Opencell using docker.
# Use it like this:
#
#  $ curl https://container.opencell.eu/deploy-opencell.sh | bash
#	 or
#  $ wget -qO- https://container.opencell.eu/deploy-opencell.sh | bash
#
# In automated environments, you may want to run as root.
# If using curl, we recommend using the -fsSL flags.
#
# This should work on Mac, Linux, and BSD systems, and
# hopefully Windows with Cygwin.


echo "Welcome on opencell Try installer"
echo ">>> Checking compatibility"
#command -v docker >/dev/null 2>&1 || { echo "I require docker but it's not installed. See https://docs.docker.com/installation/ ...  Aborting." >&2; exit 1; }
command -v docker-compose >/dev/null 2>&1 || { echo "I require docker-compose but it's not installed See See https://docs.docker.com/installation/ ....  Aborting." >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "I require curl but it's not installed.  Aborting." >&2; exit 1; }
command -v unzip >/dev/null 2>&1 || { echo "I require unzip but it's not installed.  Aborting." >&2; exit 1; }


export OPENCELL_VERSION=current
echo ">>> Downloading opencell softwares & docker images"
mkdir opencell
cd opencell
curl -L https://container.opencell.eu/docker-compose.yml -o docker-compose.yml

# Ligne ajouter
# Correction des noms d'image pour utiliser les variables .env
# Correction des images pour qu'elles utilisent les variables .env
sed -i 's|OC_IMAGE:OC_IMAGE_VERSION|${OC_IMAGE}:${OC_IMAGE_VERSION}|g' docker-compose.yml
sed -i 's|KC_IMAGE:KC_IMAGE_VERSION|${KC_IMAGE}:${KC_IMAGE_VERSION}|g' docker-compose.yml



mkdir input-files

curl -L http://dl.opencellsoft.com/${OPENCELL_VERSION}/opencell.war -o input-files/opencell.war
curl -L http://dl.opencellsoft.com/${OPENCELL_VERSION}/import-postgres.sql -o input-files/import-postgres.sql
curl -L http://dl.opencellsoft.com/keycloak/init-user-db.sh -o input-files/init-user-db.sh
chmod +x input-files/init-user-db.sh

if curl --output /dev/null --silent --head --fail  https://dl.opencellsoft.com/${OPENCELL_VERSION}/opencell-realm-and-users.json ; then
  echo "Keycloak file available for version ${OPENCELL_VERSION}, downloading"
  curl -L  "https://dl.opencellsoft.com/${OPENCELL_VERSION}/opencell-realm-and-users.json" -o input-files/opencell-realm-and-users.json
else
  echo "No Keycloak file with the package, downloading default"
  curl -L  "https://dl.opencellsoft.com/keycloak/opencell-realm-and-users.json" -o input-files/opencell-realm-and-users.json
fi


echo "Pulling docker images from docker hub"
docker-compose pull

echo "Starting docker-compose"
docker-compose up -d


echo ">>> Waiting opencell is ready"
### Wait for application is up
while ! (curl -sSf http://${OPENCELL_HOST:-localhost}:8080/opencell/about.xhtml | grep Version > /dev/null)
do
sleep 3
echo "Please wait, opencell not yet up"
done


clear
echo ">>> FINISHED !"

echo "Great, now your environnement is ready !"
echo "Please open http://${OPENCELL_HOST:-localhost}:8080/ page to start"
echo "> Administration console is available on http://localhost:8080/opencell with crendialts: opencell.admin / opencell.admin"
echo ""
echo "Any problem with this installer, please contact me : antoine.michea@opencellsoft.com"
