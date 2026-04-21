#!/bin/bash
#
# ██████╗ ██████╗  ██████╗  ██████╗    ███╗   ███╗ ██████╗ ███╗   ██╗
# ██╔══██╗██╔══██╗██╔═══██╗██╔════╝    ████╗ ████║██╔═══██╗████╗  ██║
# ██████╔╝██████╔╝██║   ██║██║         ██╔████╔██║██║   ██║██╔██╗ ██║
# ██╔═══╝ ██╔══██╗██║   ██║██║         ██║╚██╔╝██║██║   ██║██║╚██╗██║
# ██║     ██║  ██║╚██████╔╝╚██████╗    ██║ ╚═╝ ██║╚██████╔╝██║ ╚████║
# ╚═╝     ╚═╝  ╚═╝ ╚═════╝  ╚═════╝    ╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝
# version 1.0.0

###########################################################################
# CPU Monitoring Script
# Description: Monitors a process continuously and logs an alert
#              when its CPU usage exceeds a defined threshold
###########################################################################

###########################################################################
# Author    :  Christophe Pelichet 
# Email     :  cpelichet@protonmail.com
# Linkedin  :  https://www.linkedin.com/in/christophepelichet/ 
# GitHub    :  https://github.com/christophepelichet
###########################################################################

###########################################################################
# License   :  MIT License
#              See LICENSE file in the project root for full license text
###########################################################################

###########################################################################
# Change Log:
#   2026-04-20 - v1.0.0 - Initial release
###########################################################################

# ============================================================================
# CONFIGURATION
# ============================================================================

# Default Configuration
DEFAULT_CPU_THRESHOLD=90.0          # Default CPU usage threshold in %
readonly CHECK_INTERVAL=5           # Check interval in seconds
readonly ALERT_COOLDOWN=60          # Delay between consecutive alerts
readonly TOP_PROCESSES=10           # Number of processes to display

# Colors for display (optional)
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

# Global variables (set from arguments)
PROCESS_NAME=""
CPU_THRESHOLD=""
LOG_FILE=""

################################################################################
# Display usage information
################################################################################
usage() {
    cat << EOF
Usage: $0 [OPTIONS] PROCESS_NAME

Monitor CPU usage of a process and log alerts when threshold is exceeded.

Arguments:
    PROCESS_NAME        Name of the process to monitor (required)

Options:
    -t, --threshold N   CPU threshold percentage (default: ${DEFAULT_CPU_THRESHOLD}%)
    -l, --log FILE      Log file path (default: /tmp/PROCESS_NAME_cpu.log)
    -h, --help          Display this help message

Examples:
    $0 httpd                        # Monitor httpd with default threshold
    $0 -t 80 nginx                  # Monitor nginx with 80% threshold
    $0 -t 75 -l /var/log/app.log myapp

EOF
    exit 0
}

################################################################################
# Cleanup function on exit
################################################################################
cleanup() {
    echo -e "\n${YELLOW}[INFO]${NC} Stopping CPU monitoring script..."
    exit 0
}

# Trap for clean exit (Ctrl+C)
trap cleanup SIGINT SIGTERM

################################################################################
# Function to get CPU usage of the process
################################################################################
get_process_cpu() {
    local process_name=$1
    # Get %CPU of the process (sum of all instances)
    ps aux | grep "[${process_name:0:1}]${process_name:1}" | awk '{sum+=$3} END {printf "%.1f", sum}'
}

################################################################################
# Function to check if CPU usage exceeds threshold
################################################################################
check_cpu_threshold() {
    local cpu_usage=$1
    awk -v cpu_usage="$cpu_usage" -v threshold="$CPU_THRESHOLD" 'BEGIN {print (cpu_usage > threshold)}'
}

################################################################################
# Function to log the alert
################################################################################
log_alert() {
    local cpu_usage=$1
    local process_name=$2
    
    echo "======================================" >> "$LOG_FILE"
    echo "--- CPU ALERT $(date '+%Y-%m-%d %H:%M:%S') ---" >> "$LOG_FILE"
    echo "Process: $process_name" >> "$LOG_FILE"
    echo "CPU Usage: ${cpu_usage}% (threshold: ${CPU_THRESHOLD}%)" >> "$LOG_FILE"
    echo "======================================" >> "$LOG_FILE"
    echo "" >> "$LOG_FILE"
    
    # Details of the monitored process
    echo "Details of process $process_name:" >> "$LOG_FILE"
    ps faux | grep "[${process_name:0:1}]${process_name:1}" >> "$LOG_FILE"
    echo "" >> "$LOG_FILE"
    
    # List of top CPU-consuming processes
    echo "Top $TOP_PROCESSES processes by CPU usage:" >> "$LOG_FILE"
    ps faux --sort=-%cpu | head -n $((TOP_PROCESSES + 1)) >> "$LOG_FILE"
    echo "" >> "$LOG_FILE"
    echo "--------------------------------------" >> "$LOG_FILE"
    echo "" >> "$LOG_FILE"
}

################################################################################
# Main monitoring function
################################################################################
monitor_cpu() {
    echo -e "${GREEN}[INFO]${NC} Starting monitoring of process $PROCESS_NAME..."
    echo -e "${GREEN}[INFO]${NC} Configured threshold: ${CPU_THRESHOLD}%"
    echo -e "${GREEN}[INFO]${NC} Log file: $LOG_FILE"
    echo -e "${GREEN}[INFO]${NC} Press Ctrl+C to stop"
    echo ""
    
    # Initialize log file
    echo "=== Monitoring of process $PROCESS_NAME started on $(date '+%Y-%m-%d %H:%M:%S') ===" >> "$LOG_FILE"
    echo "Alert threshold: ${CPU_THRESHOLD}%" >> "$LOG_FILE"
    echo "" >> "$LOG_FILE"
    
    while true; do
        # Get CPU usage of the process
        cpu_usage=$(get_process_cpu "$PROCESS_NAME")
        
        # Check if process exists
        if [ -z "$cpu_usage" ] || [ "$cpu_usage" = "0.0" ]; then
            echo -e "${YELLOW}[WARNING]${NC} Process $PROCESS_NAME not detected or inactive"
            sleep "$CHECK_INTERVAL"
            continue
        fi
        
        # Check threshold
        if [ "$(check_cpu_threshold "$cpu_usage")" -eq 1 ]; then
            echo -e "${RED}[ALERT]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $PROCESS_NAME is using ${cpu_usage}% CPU (threshold: ${CPU_THRESHOLD}%)"
            
            # Log the alert
            log_alert "$cpu_usage" "$PROCESS_NAME"
            
            # Wait before next check (cooldown)
            echo -e "${YELLOW}[INFO]${NC} Waiting for $ALERT_COOLDOWN seconds..."
            sleep "$ALERT_COOLDOWN"
        else
            # Optional display of normal state
            echo -e "${GREEN}[OK]${NC} $(date '+%Y-%m-%d %H:%M:%S') - $PROCESS_NAME: ${cpu_usage}% CPU"
            sleep "$CHECK_INTERVAL"
        fi
    done
}

################################################################################
# Script entry point
################################################################################
main() {
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -t|--threshold)
                CPU_THRESHOLD="$2"
                shift 2
                ;;
            -l|--log)
                LOG_FILE="$2"
                shift 2
                ;;
            -h|--help)
                usage
                ;;
            -*)
                echo -e "${RED}[ERROR]${NC} Unknown option: $1"
                usage
                ;;
            *)
                if [ -z "$PROCESS_NAME" ]; then
                    PROCESS_NAME="$1"
                else
                    echo -e "${RED}[ERROR]${NC} Multiple process names specified"
                    usage
                fi
                shift
                ;;
        esac
    done
    
    # Check if process name is provided
    if [ -z "$PROCESS_NAME" ]; then
        echo -e "${RED}[ERROR]${NC} Process name is required"
        usage
    fi
    
    # Set default values if not provided
    CPU_THRESHOLD="${CPU_THRESHOLD:-$DEFAULT_CPU_THRESHOLD}"
    LOG_FILE="${LOG_FILE:-/tmp/${PROCESS_NAME}_cpu.log}"
    
    # Validate CPU threshold is a valid number
    if ! [[ "$CPU_THRESHOLD" =~ ^[0-9]+\.?[0-9]*$ ]]; then
        echo -e "${RED}[ERROR]${NC} CPU threshold must be a valid number"
        exit 1
    fi
    
    # Check if the script is not already running
    script_name=$(basename "$0")
    if [ "$(pgrep -fc "$script_name")" -gt 2 ]; then
        echo -e "${RED}[ERROR]${NC} The script is already running."
        exit 1
    fi
    
    # Check that required commands exist
    for cmd in awk ps; do
        if ! command -v "$cmd" &> /dev/null; then
            echo -e "${RED}[ERROR]${NC} Command '$cmd' is required but not found."
            exit 1
        fi
    done
    
    # Start monitoring
    monitor_cpu
}

# Execute the script
main "$@"
