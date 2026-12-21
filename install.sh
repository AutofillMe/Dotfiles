#!/usr/bin/env bash

#               ,             oooo   o8o
#             ,o8             `888   `"'
#   .oooo.  .o888oo  .ooooo.   888  oooo   .ooooo.  oooo d8b
#  `P  )88b   888   d88' `88b  888  `888  d88' `88b `888""8P
#   .oP"888   888   888ooo888  888   888  888ooo888  888
#  d8(  888   888 . 888    .o  888   888  888    .o  888    Fedora KDE System Build Tool
#  `Y888""8o  "888" `Y8bod8P' o888o o888o `Y8bod8P' d888b   by: crilp

print_logo() {
    printf '\n\n'
    printf '%b\n' "\033[38;2;173;146;255m              ,             oooo   o8o\033[0m"
    printf '%b\n' "\033[38;2;173;146;255m            ,o8             \`888   \`\"'\033[0m"
    printf '%b\n' "\033[38;2;157;124;255m   .oooo. .o888oo  .ooooo.   888  oooo   .ooooo.  oooo d8b\033[0m"
    printf '%b\n' "\033[38;2;157;124;255m  \`P  )88b  888   d88' \`88b  888  \`888  d88' \`88b \`888\"\"8P\033[0m"
    printf '%b\n' "\033[38;2;144;107;255m   .oP\"888  888   888ooo888  888   888  888ooo888  888\033[0m"
    printf '%b\n' "\033[38;2;144;107;255m  d8(  888  888 . 888    .o  888   888  888    .o  888\033[0m      A Fedora KDE System Build Tool"
    printf '%b\n' "\033[38;2;128;86;255m  \`Y888\"\"8o \"888\" \`Y8bod8P' o888o o888o \`Y8bod8P' d888b\033[0m     by: crilp\n"
}

show_help() {
    echo "Usage: install.sh"
    echo "            -h [--help]"
    echo "                show help"
    echo "            -v [--version]"
    echo "                show version"
    echo "            -r [--reboot]"
    echo "                auto reboot after install"
    echo "            --do-logging=<opt>"
    echo "                opt: all(default), err, none"
}

on_exit() {
    local exit_code=$?

    if [ "$exit_code" -eq 0 ]; then
        echo "Script completed.  Took ${SECONDS} seconds to complete."
    elif [ "$exit_code" -eq 4 ] || [ "$exit_code" -eq 2 ]; then
        :
    else
        echo "Script exited with an error.  Ran for ${SECONDS}." >&2
    fi

    # Wait for tee and awk to finish and flush
    if { true >&3; } 2>/dev/null; then
        exec 1>&3 2>&4 3>&- 4>&-
        wait
    fi

    if [ "$exit_code" -eq 0 ] || [ "$exit_code" -eq 4 ]; then
        exit 0
    elif [ "$exit_code" -eq 2 ]; then
        exit 2
    else
        exit 1
    fi

}

trap "echo 'Script interrupted. Exiting...'; sleep 1; exit 1" INT
trap on_exit EXIT

script_version="3.5.3"
do_logging="all"
do_reboot="false"

while getopts ":hv-:" opt; do
    case "${opt}" in
    h)
        show_help
        exit 4
        ;;
    v)
        print_logo
        echo "  ver. $script_version"
        exit 4
        ;;
    r)
        do_reboot="true"
        ;;
    -)
        case "${OPTARG}" in
        help)
            show_help
            exit 4
            ;;
        version)
            print_logo
            echo "  ver. $script_version"
            exit 4
            ;;
        reboot)
            do_reboot="true"
            ;;
        do-logging=*)
            do_logging="${OPTARG#*=}"
            ;;
        do-logging)
            echo "Missing argument for --do-logging (use --do-logging=<opt>)" >&2
            exit 2
            ;;
        *)
            echo "Unknown option: --$OPTARG" >&2
            exit 2
            ;;
        esac
        ;;
    :)
        echo "Missing argument for -$OPTARG" >&2
        exit 2
        ;;
    \?)
        echo "Unknown option: -$OPTARG" >&2
        exit 2
        ;;
    esac
done
shift $((OPTIND - 1))

#--------------------------------------------------------------------------------------------------------
# Set up logging
#--------------------------------------------------------------------------------------------------------
case "$do_logging" in
    all|err|none) ;;
    *)
        echo "Unknown argument for --do-logging: $do_logging" >&2
        exit 2
        ;;
esac

if [[ "$do_logging" != "none" ]]; then
    log_dir="$HOME/.cache/script-logs"
    if ! [[ -d "$log_dir" ]]; then
        mkdir -p "$log_dir"
    fi
    # Keep only the last 5 log files
    ls -t "$log_dir"/*.log 2>/dev/null | tail -n +6 | xargs -r rm --
    # Make log file
    timestamp=$(date +"%Y-%m-%d_%H-%M-%S")
    log_file="$log_dir/$timestamp-$$.log"
    # Save original stdout/stderr for logging
    exec 3>&1 4>&2
    if [[ "$do_logging" == "all" ]]; then
        # Redirect stdout
        exec > >(tee >(awk '{ print strftime("[%Y-%m-%d %H:%M:%S]"), $0; fflush() }' >>"$log_file") >&3)
    fi
    # Redirect stderr
    exec 2> >(tee >(awk '{ print strftime("[%Y-%m-%d %H:%M:%S]"), $0; fflush() }' >>"$log_file") >&4)
fi

#--------------------------------------------------------------------------------------------------------
# Main script start
#--------------------------------------------------------------------------------------------------------
clear
print_logo
echo -e "  ver. $script_version\n"

# Make sure the script is not being run as root, as it may have unintended consequences
if [ "$EUID" -eq 0 ]; then
    echo "Do not run this script as root or with sudo, as it may have unintended consequences." >&2
    echo "Run it as a normal user instead." >&2
    exit 2
fi

# Set user home directory and validates by printing to terminal
echo "Running as user: $USER"
echo "Home directory: $HOME"
echo "This is a custom script for use in Fedora Linux 45 KDE.  I cannot guarantee it will work in other distros."
if ! command -v dnf &>/dev/null; then
    echo "Could not find command: dnf.  This will break many of the tasks in this script."
fi

# Source all functions
source "$HOME/.dotfiles/utils.sh" || {
    echo "Failed to source $HOME/.dotfiles/utils.sh" >&2
    exit 1
}
utils_version

checkpoint "Are you sure that you want to continue?"

echo
echo "Which tasks would you like to execute?"
echo "Provide the input as a spaced list of numbers or just type 0 for all tasks."
echo
echo "0) All tasks"
# list out tasks
for i in "${!TASKS[@]}"; do
    task="${TASKS[$i]}"
    printf "%d) %s\n" "$((i + 1))" "$task"
done

printf "Enter your choice: "
read -r -a selected_tasks

# Validate selected tasks
if [[ ${#selected_tasks[@]} -eq 0 ]]; then
    echo "No tasks selected." >&2
    exit 1
fi

for index in "${selected_tasks[@]}"; do
    if ! [[ "$index" =~ ^(0|[1-9][0-9]*)$ ]] || ((index > ${#TASKS[@]})); then
        echo "Invalid task number: $index" >&2
        exit 1
    fi
done

# Sort and run selected tasks
selected_tasks=($(printf '%s\n' "${selected_tasks[@]}" | sort -un)) # Remove dups and keep in order

if [[ " ${selected_tasks[*]} " =~ " 0 " ]]; then
    tasks_to_run=("${TASKS[@]}")
else
    tasks_to_run=()
    for index in "${selected_tasks[@]}"; do
        tasks_to_run+=("${TASKS[$((index - 1))]}")
    done
fi

for task in "${tasks_to_run[@]}"; do
    "$task" || {
        echo "Task failed: $task" >&2
        exit 1
    }
done

if [[ "$do_reboot"  == "true" ]]; then
    echo "Rebooting in 3 seconds..."
    echo "3..."
    sleep 1
    echo "2..."
    sleep 1
    echo "1..."
    sleep 1
    echo "Rebooting..."
    sleep 1
    reboot
elif [[ " ${selected_tasks[*]} " =~ " 0 " ]]; then
    echo -e "\nLots of changes were made.\nPlease reboot when convenient.\n"
fi

exit 0
