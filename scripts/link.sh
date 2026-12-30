#!/usr/bin/env bash
# link.sh put|get|delete <n>   (ARM call the SSMS wizard also makes)
. "$(dirname "$0")/env.sh"; U="https://management.azure.com/subscriptions/<subscription-id>/resourceGroups/rg-sqlmi-link-howto-test/providers/Microsoft.Sql/managedInstances/sqlmi-link-lab-aycahqv7e2pgg/distributedAvailabilityGroups/DAG_HowtoDB$2?api-version=2024-05-01-preview"
case $1 in put) az rest --method put --url "$U" --body "{\"properties\":{\"partnerAvailabilityGroupName\":\"AG_HowtoDB$2\",\"instanceAvailabilityGroupName\":\"AG_HowtoDB${2}_MI\",\"partnerEndpoint\":\"TCP://$SQLIP:5022\",\"instanceLinkRole\":\"Secondary\",\"failoverMode\":\"Manual\",\"seedingMode\":\"Automatic\",\"databases\":[{\"databaseName\":\"HowtoDB$2\"}]}}";;
get) az rest --method get --url "$U";; delete) az rest --method delete --url "$U";; esac
