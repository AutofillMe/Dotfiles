#!/usr/bin/env bash

#               ,             oooo   o8o
#             ,o8             `888   `"'
#   .oooo.  .o888oo  .ooooo.   888  oooo   .ooooo.  oooo d8b
#  `P  )88b   888   d88' `88b  888  `888  d88' `88b `888""8P
#   .oP"888   888   888ooo888  888   888  888ooo888  888
#  d8(  888   888 . 888    .o  888   888  888    .o  888    Fedora KDE System Build Tool
#  `Y888""8o  "888" `Y8bod8P' o888o o888o `Y8bod8P' d888b   by: crilp

print_logo() {
    printf '%b\n' "\033[38;2;173;146;255m              ,             oooo   o8o\033[0m"
    printf '%b\n' "\033[38;2;173;146;255m            ,o8             \`888   \`\"'"
    printf '%b\n' "\033[38;2;157;124;255m   .oooo. .o888oo  .ooooo.   888  oooo   .ooooo.  oooo d8b\033[0m"
    printf '%b\n' "\033[38;2;157;124;255m  \`P  )88b  888   d88' \`88b  888  \`888  d88' \`88b \`888\"\"8P\033[0m"
    printf '%b\n' "\033[38;2;144;107;255m   .oP\"888  888   888ooo888  888   888  888ooo888  888\033[0m"
    printf '%b\n' "\033[38;2;144;107;255m  d8(  888  888 . 888    .o  888   888  888    .o  888\033[0m      Fedora KDE System Build Tool"
    printf '%b\n' "\033[38;2;128;86;255m  \`Y888\"\"8o \"888\" \`Y8bod8P' o888o o888o \`Y8bod8P' d888b\033[0m     by: crilp"
}

validate_input() {
    local tasks=("$@")
    
    # Last arg is the index count, pop and assign to own var
    local max_index="${tasks[-1]}"
    tasks=("${tasks[@]:0:$(( ${#tasks[@]} - 1 ))}") # Re-index array

    # Check if user selected any tasks at all
    if [ ${#tasks[@]} -eq 0 ]; then
        echo "No tasks selected. Exiting..." >&2
        exit 1
    fi

    # Validate user input to be a number and between 0 and max_index
    local index
    for index in "${tasks[@]}"; do
        if ! [[ "$index" =~ ^(0|[1-9][0-9]*)$ ]] || (( index > max_index )); then
            echo "Invalid task number: $index" >&2
            exit 1
        fi
    done
}

show_help() {
    echo "Usage: install.sh"
    echo "            -h [--help]:"
    echo "                show help"
    echo "            -v [--version]:"
    echo "                show version"
    echo "            --nolog:"
    echo "                no logging"
}

trap "echo 'Script interrupted. Exiting...'; exit 1" INT

script_version="3.2.2"
do_logging=true

while getopts ":hv-:" opt; do
    case "${opt}" in
        h)
            show_help
            exit 0 ;;
        v)
            print_logo
            echo -e "\n  ver. $script_version"
            exit 0
            ;;
        -)
            case ${OPTARG} in
                help)
                    show_help
                    exit 0
                    ;;
                version)
                    print_logo
                    echo -e "\n  ver. $script_version"
                    exit 0
                    ;;
                nolog)
                    do_logging=false ;;
                *)
                    echo "Unknown option: --$OPTARG" >&2
                    exit 1
                    ;;
            esac ;;
        :)
            echo "Missing argument for -$OPTARG" >&2
            exit 1
            ;;
        \?)
            echo "Unknown option: -$OPTARG" >&2
            exit 1
            ;;
    esac
done
shift $((OPTIND - 1))

#--------------------------------------------------------------------------------------------------------
# Set up logging
#--------------------------------------------------------------------------------------------------------
if [[ "$do_logging" == true ]]; then
    log_dir="$HOME/.cache/script-logs"
    if ! [[ -d $log_dir ]]; then
        mkdir -p "$log_dir"
    fi
    # Keep only the last 5 log files
    ls -t "$log_dir"/*.log 2>/dev/null | tail -n +6 | xargs -r rm --
    # Make log file
    timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
    log_file="$log_dir/$timestamp-$$.log"
    # Save original stdout/stderr for logging
    exec 3>&1 4>&2
    # Redirect stdout
    exec > >(tee >(awk '{ print strftime("[%Y-%m-%d %H:%M:%S]"), $0; fflush() }' >> "$log_file") >&3)
    # Redirect stderr
    exec 2> >(tee >(awk '{ print strftime("[%Y-%m-%d %H:%M:%S]"), $0; fflush() }' >> "$log_file") >&4)
fi

#--------------------------------------------------------------------------------------------------------
# Main script start
#--------------------------------------------------------------------------------------------------------
clear
print_logo

# Make sure the script is not being run as root, as it may have unintended consequences
if [ "$EUID" -eq 0 ]; then
    echo "Do not run this script as root or with sudo, as it may have unintended consequences." >&2
    echo "Run it as a normal user instead." >&2
    exit 1
fi

# Set user home directory and validates by printing to terminal
echo "Running as user: $USER"
echo "Home directory: $HOME"

# Source all functions
source "$HOME/.dotfiles/utils.sh" || {
    echo "Failed to source $HOME/.dotfiles/utils.sh" >&2
    exit 1
}
utils_version

# Make sure this is running on Nobara
echo "This is a custom script for use in Fedora Linux 45 KDE.  I cannot guarantee it will work in other distros."

if ! command -v dnf &>/dev/null; then
    echo "Could not find command: dnf.  This will break many of the tasks in this script."
fi

checkpoint "Are you sure that you want to continue?"

echo

# Prompt which task checkpoint they would like to run
echo "Which tasks would you like to execute?"
echo "Provide the input as a spaced list of numbers or just type 0 for all tasks. (Note: all_tasks does not run post_install)"
max_index=0
for task in "${TASK_FUNCTIONS[@]}"; do
    echo "${max_index}) ${task}"
    (( max_index++ ))
done
(( max_index-- )) # Retain zero-indexed count
printf "Enter your choice: "
read -r -a selected_tasks

# Validate input: check if it's a number between 0 and max_index (set above)
validate_input "${selected_tasks[@]}" "$max_index"

# If user selects 0 and other tasks, changes selected task to just 0 to reduce redundancy
if [[ " ${selected_tasks[*]} " =~ " 0 " ]]; then
    selected_tasks=(0) # only run all_tasks
fi

selected_tasks=($(printf '%s\n' "${selected_tasks[@]}" | sort -un)) # Remove dups

# Run tasks
for task_index in "${selected_tasks[@]}"; do
    "${TASK_FUNCTIONS[$task_index]}" || {
        echo "Task failed: ${TASK_FUNCTIONS[$task_index]}" >&2
        exit 1
    }
done

echo "Script completed.  Took ${SECONDS} seconds to complete."
