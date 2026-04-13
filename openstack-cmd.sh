#!/bin/bash
# ----- Banner -----
VERSION="1.0.0"
AUTHOR="amirhoseinjafari1"

# Colors
_GRAY="\033[0;90m"
_RESET="\033[0m"
_BOLD="\033[1m"
_CYAN="\033[0;36m"
_YELLOW="\033[0;33m"
_MAGENTA="\033[0;35m"

print_banner() {
  echo -e "${_GRAY}────────────────────────────────────${_RESET}"
  echo -e "${_BOLD}${_CYAN}☸ OpenStack CMD${_RESET}  ${_YELLOW}v${VERSION}${_RESET}"
  echo -e "${_MAGENTA}Author:${_RESET} ${AUTHOR} ${_GRAY}(github)${_RESET}"
  echo -e "${_GRAY}────────────────────────────────────${_RESET}"
}

print_banner
# -------------------
# Check if OpenStack environment variables are set
if [ -z "$OS_USERNAME" ] || [ -z "$OS_PASSWORD" ] || [ -z "$OS_PROJECT_NAME" ]; then
    echo "OpenStack environment variables are not set. Please source your OpenStack RC file."
    exit 1
fi

# Display the operations list
while true; do
    echo "Please select an operation to perform:"
    echo "1. List various resources."
    echo "2. Create a new security group."
    echo "3. Add rules to the security group (e.g., allow SSH)."
    echo "4. Reset the state of a specified instance to active."
    echo "5. Attach a network interface to the specified instance."
    echo "6. Boot a new instance using specified parameters."
    echo "7. Reset the state of a specified volume."
    echo "8. Show details of a specified instance."
    echo "9. Set password for a Windows instance."
    echo "0. Exit."

    read -p "Enter your choice (0-9): " choice

    case $choice in
        1)
            echo "Select resource type to list:"
            echo "1. OpenStack Server List"
            echo "2. OpenStack Volume List"
            echo "3. OpenStack Image List"
            echo "4. OpenStack Network List"
            echo "5. OpenStack Hypervisor List"

            read -p "Enter your choice (1-5): " RESOURCE_CHOICE

            case $RESOURCE_CHOICE in
                1)
                    echo "Listing OpenStack Servers:"
                    openstack server list
                    ;;
                2)
                    echo "Listing OpenStack Volumes:"
                    openstack volume list
                    ;;
                3)
                    echo "Listing OpenStack Images:"
                    openstack image list
                    ;;
                4)
                    echo "Listing OpenStack Networks:"
                    openstack network list
                    ;;
                5)
                    echo "Listing OpenStack Hypervisors:"
                    openstack hypervisor list
                    ;;
                *)
                    echo "Invalid choice. Returning to the main menu."
                    continue
                    ;;
            esac
            ;;
        2)
            read -p "Enter security group name: " SECURITY_GROUP
            if [ -n "$SECURITY_GROUP" ]; then
                echo "Creating security group: $SECURITY_GROUP"
                openstack security group create "$SECURITY_GROUP"
            else
                echo "Security group name is required."
            fi
            ;;
        3)
            # Ask for ingress or egress
            echo "Select rule type:"
            echo "1. Ingress (Incoming)"
            echo "2. Egress (Outgoing)"
            read -p "Enter choice (1 or 2): " RULE_TYPE

            if [[ "$RULE_TYPE" == "1" ]]; then
                RULE_DIRECTION="ingress"
            elif [[ "$RULE_TYPE" == "2" ]]; then
                RULE_DIRECTION="egress"
            else
                echo "Invalid choice. Returning to main menu."
                continue
            fi

            read -p "Enter security group name: " SECURITY_GROUP
            if [ -n "$SECURITY_GROUP" ]; then
                echo "Select protocol type:"
                echo "1. Custom TCP Rule"
                echo "2. Custom UDP Rule"
                echo "3. Custom ICMP Rule"
                echo "4. Other Protocol"
                echo "5. All ICMP"
                echo "6. All TCP"
                echo "7. All UDP"
                echo "8. DNS (Port 53)"
                echo "9. HTTP (Port 80)"
                echo "10. HTTPS (Port 443)"
                echo "11. IMAP (Port 143)"
                echo "12. IMAPS (Port 993)"
                echo "13. LDAP (Port 389)"
                echo "14. MS SQL (Port 1433)"
                echo "15. MYSQL (Port 3306)"
                echo "16. POP3 (Port 110)"
                echo "17. POP3S (Port 995)"
                echo "18. RDP (Port 3389)"
                echo "19. SMTP (Port 25)"
                echo "20. SMTPS (Port 465)"
                echo "21. SSH (Port 22)"

                read -p "Enter your choice (1-21): " PROTOCOL_CHOICE

                case $PROTOCOL_CHOICE in
                    1) 
                        read -p "Enter the TCP port number: " TCP_PORT
                        if [ -n "$TCP_PORT" ]; then
                            echo "Adding Custom TCP Rule to security group: $SECURITY_GROUP (Port: $TCP_PORT) - $RULE_DIRECTION"
                            openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port "$TCP_PORT" "$SECURITY_GROUP"
                        else
                            echo "TCP port number is required."
                        fi
                        ;;
                    2) 
                        read -p "Enter the UDP port number: " UDP_PORT
                        if [ -n "$UDP_PORT" ]; then
                            echo "Adding Custom UDP Rule to security group: $SECURITY_GROUP (Port: $UDP_PORT) - $RULE_DIRECTION"
                            openstack security group rule create --$RULE_DIRECTION --proto udp --dst-port "$UDP_PORT" "$SECURITY_GROUP"
                        else
                            echo "UDP port number is required."
                        fi
                        ;;
                    3) 
                        echo "Adding Custom ICMP Rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto icmp "$SECURITY_GROUP"
                        ;;
                    4) 
                        read -p "Enter the protocol (tcp/udp/icmp): " PROTOCOL
                        read -p "Enter the port number: " PORT
                        echo "Adding Other Protocol Rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto "$PROTOCOL" --dst-port "$PORT" "$SECURITY_GROUP"
                        ;;
                    5) 
                        echo "Adding rule to allow all ICMP to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto icmp "$SECURITY_GROUP"
                        ;;
                    6) 
                        echo "Adding rule to allow all TCP to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp "$SECURITY_GROUP"
                        ;;
                    7) 
                        echo "Adding rule to allow all UDP to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto udp "$SECURITY_GROUP"
                        ;;
                    8) 
                        echo "Adding DNS rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto udp --dst-port 53 "$SECURITY_GROUP"
                        ;;
                    9) 
                        echo "Adding HTTP rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 80 "$SECURITY_GROUP"
                        ;;
                    10) 
                        echo "Adding HTTPS rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 443 "$SECURITY_GROUP"
                        ;;
                    11) 
                        echo "Adding IMAP rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 143 "$SECURITY_GROUP"
                        ;;
                    12) 
                        echo "Adding IMAPS rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 993 "$SECURITY_GROUP"
                        ;;
                    13) 
                        echo "Adding LDAP rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 389 "$SECURITY_GROUP"
                        ;;
                    14) 
                        echo "Adding MS SQL rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 1433 "$SECURITY_GROUP"
                        ;;
                    15) 
                        echo "Adding MYSQL rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 3306 "$SECURITY_GROUP"
                        ;;
                    16) 
                        echo "Adding POP3 rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 110 "$SECURITY_GROUP"
                        ;;
                    17) 
                        echo "Adding POP3S rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 995 "$SECURITY_GROUP"
                        ;;
                    18) 
                        echo "Adding RDP rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 3389 "$SECURITY_GROUP"
                        ;;
                    19) 
                        echo "Adding SMTP rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 25 "$SECURITY_GROUP"
                        ;;
                    20) 
                        echo "Adding SMTPS rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 465 "$SECURITY_GROUP"
                        ;;
                    21) 
                        echo "Adding SSH rule to security group: $SECURITY_GROUP - $RULE_DIRECTION"
                        openstack security group rule create --$RULE_DIRECTION --proto tcp --dst-port 22 "$SECURITY_GROUP"
                        ;;
                    *)
                        echo "Invalid choice. Returning to main menu."
                        continue
                        ;;
                esac
            else
                echo "Security group name is required."
            fi
            ;;
        4)
            read -p "Enter instance ID: " INSTANCE_ID
            if [ -n "$INSTANCE_ID" ]; then
                echo "Resetting state of instance: $INSTANCE_ID to active"
                nova reset-state --active "$INSTANCE_ID"
            else
                echo "Instance ID is required."
            fi
            ;;
        5)
            read -p "Enter instance ID: " INSTANCE_ID
            read -p "Enter network ID: " NETWORK_ID
            read -p "Enter fixed IP address: " IP_ADDRESS
            if [ -n "$INSTANCE_ID" ] && [ -n "$NETWORK_ID" ]; then
                echo "Attaching interface to instance: $INSTANCE_ID"
                nova interface-attach --net-id "$NETWORK_ID" ${IP_ADDRESS:+--fixed-ip="$IP_ADDRESS"} "$INSTANCE_ID"
            else
                echo "Instance ID and network ID are required."
            fi
            ;;
        6)
            read -p "Enter instance name: " INSTANCE_NAME
            read -p "Enter flavor ID: " FLAVOR_ID
            read -p "Enter network ID: " NETWORK_ID
            read -p "Enter fixed IP address: " IP_ADDRESS
            read -p "Enter volume ID: " VOLUME_ID
            read -p "Enter availability zone host: " HOST
            if [ -n "$INSTANCE_NAME" ] && [ -n "$FLAVOR_ID" ] && [ -n "$NETWORK_ID" ]; then
                echo "Booting new instance: $INSTANCE_NAME"
                nova boot --flavor "$FLAVOR_ID" --nic net-id="$NETWORK_ID",v4-fixed-ip=${IP_ADDRESS:-''} --block-device source=volume,id="$VOLUME_ID",dest=volume,shutdown=preserve,bootindex=0 "$INSTANCE_NAME" --availability-zone nova:"$HOST"
            else
                echo "Instance name, flavor ID, and network ID are required."
            fi
            ;;
        7)
            read -p "Enter volume ID: " VOLUME_ID
            read -p "Enter desired status for the volume: " STATUS
            if [ -n "$VOLUME_ID" ]; then
                echo "Resetting volume state for volume ID: $VOLUME_ID to status: $STATUS"
                cinder reset-state --state "$STATUS" "$VOLUME_ID"
            else
                echo "Volume ID is required."
            fi
            ;;
        8)
            read -p "Enter instance ID to show details: " INSTANCE_ID
            if [ -n "$INSTANCE_ID" ]; then
                echo "Showing details for instance: $INSTANCE_ID"
                nova show "$INSTANCE_ID"
            else
                echo "Instance ID is required."
            fi
            ;;
        9)
            read -p "Enter instance ID to set password (only for Windows): " INSTANCE_ID
            if [ -n "$INSTANCE_ID" ]; then
                echo "Setting password for Windows instance: $INSTANCE_ID"
                nova set-password "$INSTANCE_ID"
            else
                echo "Instance ID is required."
            fi
            ;;
        0)
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid choice. Please enter a number between 0 and 9."
            ;;
    esac

    echo "Operation completed. Returning to the main menu."
    echo ""
done
