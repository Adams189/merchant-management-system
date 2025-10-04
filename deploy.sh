#!/bin/bash

# Merchant Management System - Deployment Script
# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Merchant Management System Deployer  ${NC}"
echo -e "${BLUE}========================================${NC}\n"

# Function to print colored messages
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}➜ $1${NC}"
}

print_step() {
    echo -e "\n${BLUE}==== $1 ====${NC}"
}

# Check if Docker is installed
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
    
    print_success "Docker and Docker Compose are installed"
}

# Deploy with Docker
deploy_docker() {
    print_step "Deploying with Docker"
    
    print_info "Stopping existing containers..."
    docker-compose down
    
    print_info "Building and starting containers..."
    docker-compose up --build -d
    
    print_info "Waiting for database to be ready..."
    sleep 10
    
    print_info "Running migrations..."
    docker-compose exec -T backend python manage.py migrate
    
    print_success "Docker deployment complete!"
    echo ""
    echo -e "${GREEN}Application URLs:${NC}"
    echo -e "  Frontend: ${BLUE}http://localhost:3000${NC}"
    echo -e "  Backend API: ${BLUE}http://localhost:8000/api/merchants/${NC}"
    echo -e "  Admin Panel: ${BLUE}http://localhost:8000/admin${NC}"
}

# Deploy without Docker
deploy_manual() {
    print_step "Deploying Manually"
    
    # Check Python
    if ! command -v python &> /dev/null && ! command -v python3 &> /dev/null; then
        print_error "Python is not installed"
        exit 1
    fi
    PYTHON_CMD=$(command -v python3 || command -v python)
    print_success "Python found: $PYTHON_CMD"
    
    # Check Node
    if ! command -v node &> /dev/null; then
        print_error "Node.js is not installed"
        exit 1
    fi
    print_success "Node.js found: $(node --version)"
    
    # Backend setup
    print_step "Setting up Backend"
    cd backend
    
    print_info "Creating virtual environment..."
    $PYTHON_CMD -m venv venv
    
    print_info "Activating virtual environment..."
    source venv/bin/activate
    
    print_info "Installing Python dependencies..."
    pip install -r requirements.txt
    
    if [ ! -f .env ]; then
        print_info "Creating .env file..."
        cat > .env << EOF
DEBUG=True
SECRET_KEY=django-insecure-change-this-in-production-$(date +%s)
DATABASE_NAME=DatabaseName
DATABASE_USER=DatabaseUserName
DATABASE_PASSWORD=DatabasePassword
DATABASE_HOST=localhost
DATABASE_PORT=5432
ALLOWED_HOSTS=localhost,127.0.0.1
CORS_ALLOWED_ORIGINS=http://localhost:3000,http://localhost:3001
EOF
        print_success ".env file created"
    else
        print_success ".env file already exists"
    fi
    
    print_info "Running migrations..."
    $PYTHON_CMD manage.py makemigrations
    $PYTHON_CMD manage.py migrate
    
    print_info "Running tests..."
    $PYTHON_CMD manage.py test
    
    print_success "Backend setup complete!"
    
    # Frontend setup
    print_step "Setting up Frontend"
    cd ../frontend
    
    print_info "Installing Node dependencies..."
    npm install
    
    if [ ! -f .env.local ]; then
        print_info "Creating .env.local file..."
        echo "NEXT_PUBLIC_API_URL=http://localhost:8000/api" > .env.local
        print_success ".env.local file created"
    else
        print_success ".env.local file already exists"
    fi
    
    print_success "Frontend setup complete!"
    
    cd ..
    
    echo ""
    print_success "Manual deployment complete!"
    echo ""
    echo -e "${YELLOW}To start the application:${NC}"
    echo -e "  1. Start PostgreSQL database"
    echo -e "  2. Backend: ${BLUE}cd backend && source venv/bin/activate && python manage.py runserver${NC}"
    echo -e "  3. Frontend: ${BLUE}cd frontend && npm run dev${NC}"
}

# Main menu
show_menu() {
    echo ""
    echo "Choose deployment method:"
    echo "  1) Docker (Recommended)"
    echo "  2) Manual Setup"
    echo "  3) Run Tests Only"
    echo "  4) Stop Docker Containers"
    echo "  5) Exit"
    echo ""
    read -p "Enter choice [1-5]: " choice
    
    case $choice in
        1)
            check_docker
            deploy_docker
            ;;
        2)
            deploy_manual
            ;;
        3)
            run_tests
            ;;
        4)
            stop_docker
            ;;
        5)
            echo "Goodbye!"
            exit 0
            ;;
        *)
            print_error "Invalid choice"
            show_menu
            ;;
    esac
}

# Run tests
run_tests() {
    print_step "Running Tests"
    
    if docker ps | grep -q merchant_backend; then
        print_info "Running tests in Docker container..."
        docker-compose exec backend python manage.py test
    else
        print_info "Running tests locally..."
        cd backend
        source venv/bin/activate
        python manage.py test
        cd ..
    fi
}

# Stop Docker containers
stop_docker() {
    print_step "Stopping Docker Containers"
    docker-compose down
    print_success "Containers stopped"
}

# Run main menu
show_menu