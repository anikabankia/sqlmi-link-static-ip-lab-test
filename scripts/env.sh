export AZURE_CONFIG_DIR=$HOME/.azure-personal
export SUB=<subscription-id> RG=rg-sqlmi-link-howto-test LOC=westus3 VM=win-client SQLIP=10.1.1.10 LBIP=10.0.1.10
. "$HOME/development/sqlmi-link-static-ip-lab-test/secrets/pw.env"; az account set --subscription $SUB
