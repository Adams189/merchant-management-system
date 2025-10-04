#!/bin/bash

# Quick start script
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}Starting Merchant Management System...${NC}\n"

# Check if using Docker
if docker ps | grep -q merchant_backend; then
    echo -e "${GREEN}Starting with Docker...${NC}"
    docker-compose start
    echo -e "\n${GREEN}Application started!${NC}"
    echo -e "Frontend: ${BLUE}http://localhost:3000${NC}"
    echo -e "Backend: ${BLUE}http://localhost:8000${NC}"
else
    echo -e "${GREEN}Starting manually...${NC}"
    echo -e "Please run these commands in separate terminals:"
    echo -e "\n1. Backend:"
    echo -e "   ${BLUE}cd backend && source venv/bin/activate && python manage.py runserver${NC}"
    echo -e "\n2. Frontend:"
    echo -e "   ${BLUE}cd frontend && npm run dev${NC}"
fi