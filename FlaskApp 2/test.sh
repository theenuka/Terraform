#!/bin/bash

# Comprehensive test script for Flask App assignment
# This script validates all components before deployment

set -e

echo "🧪 Running Comprehensive Assignment Validation"
echo "=============================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TOTAL_TESTS=0
PASSED_TESTS=0

# Function to print test results
run_test() {
    local test_name="$1"
    local test_command="$2"
    
    TOTAL_TESTS=$((TOTAL_TESTS + 1))
    echo -n "Testing $test_name... "
    
    if eval "$test_command" &>/dev/null; then
        echo -e "${GREEN}✓ PASS${NC}"
        PASSED_TESTS=$((PASSED_TESTS + 1))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        return 1
    fi
}

# Test 1: Check if Podman is installed
echo -e "\n${BLUE}1. Environment Prerequisites${NC}"
run_test "Podman installation" "command -v podman"
run_test "Terraform installation" "command -v terraform"

# Test 2: File structure validation
echo -e "\n${BLUE}2. File Structure Validation${NC}"
run_test "Flask app exists" "test -f app.py"
run_test "Dockerfile exists" "test -f Dockerfile"
run_test "Requirements file exists" "test -f requirements.txt"
run_test "Database config exists" "test -f config/db_config.py"
run_test "Templates directory exists" "test -d templates"
run_test "Terraform directory exists" "test -d terraform"
run_test "Deploy script exists" "test -f deploy.sh"
run_test "Cleanup script exists" "test -f cleanup.sh"

# Test 3: Script permissions
echo -e "\n${BLUE}3. Script Permissions${NC}"
run_test "Deploy script executable" "test -x deploy.sh"
run_test "Cleanup script executable" "test -x cleanup.sh"
run_test "Entrypoint script executable" "test -x entrypoint.sh"

# Test 4: Terraform configuration validation
echo -e "\n${BLUE}4. Terraform Configuration${NC}"
cd terraform
run_test "Terraform syntax validation" "terraform fmt -check=true -diff=true"
run_test "Terraform configuration validation" "terraform validate"
cd ..

# Test 5: Docker/Podman file validation
echo -e "\n${BLUE}5. Container Configuration${NC}"
run_test "Dockerfile syntax" "podman build --dry-run -f Dockerfile ."

# Test 6: Python syntax validation
echo -e "\n${BLUE}6. Python Code Validation${NC}"
run_test "Flask app syntax" "python3 -m py_compile app.py"
run_test "Database config syntax" "python3 -m py_compile config/db_config.py"

# Test 7: Template validation
echo -e "\n${BLUE}7. Template Files${NC}"
run_test "Add template exists" "test -f templates/add.html"
run_test "Show template exists" "test -f templates/show.html"

# Test 8: Documentation
echo -e "\n${BLUE}8. Documentation${NC}"
run_test "Main README exists" "test -f README.md"
run_test "Assignment doc exists" "test -f ASSIGNMENT.md"
run_test "Terraform README exists" "test -f terraform/README.md"

# Test 9: Configuration files
echo -e "\n${BLUE}9. Configuration Files${NC}"
run_test "Terraform variables defined" "test -f terraform/variables.tf"
run_test "Terraform outputs defined" "test -f terraform/outputs.tf"
run_test "Example config exists" "test -f terraform/terraform.tfvars.example"

# Test 10: Gitignore
echo -e "\n${BLUE}10. Version Control${NC}"
run_test "Gitignore exists" "test -f .gitignore"

# Summary
echo -e "\n=============================================="
echo -e "${BLUE}Test Summary${NC}"
echo "=============================================="

if [ $PASSED_TESTS -eq $TOTAL_TESTS ]; then
    echo -e "${GREEN}🎉 All tests passed! ($PASSED_TESTS/$TOTAL_TESTS)${NC}"
    echo -e "${GREEN}✅ Assignment is ready for submission!${NC}"
    exit_code=0
else
    echo -e "${RED}❌ Some tests failed ($PASSED_TESTS/$TOTAL_TESTS)${NC}"
    echo -e "${YELLOW}⚠️  Please review the failed tests above${NC}"
    exit_code=1
fi

echo ""
echo "=============================================="
echo -e "${BLUE}Next Steps:${NC}"
echo "1. Run ./deploy.sh to deploy the application"
echo "2. Test the application at http://localhost:5000"
echo "3. Run ./cleanup.sh when done"
echo "=============================================="

exit $exit_code
