#!/bin/bash

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Stopping Merchant Management System...${NC}\n"

docker-compose stop
echo -e "${GREEN}Docker containers stopped${NC}"