#!/bin/sh
# shellcheck shell=sh
#
# Common functions for the aktualizr action handlers; this file is sourced by
# them and is written for a POSIX shell (dash, busybox ash, zsh in sh mode).
#
# 'local' is not specified by POSIX but is supported by all target shells.
# Several call sites rely on 'local x=$(cmd)' returning the status of 'local'
# (i.e. 0) instead of the status of 'cmd' so do not split those assignments.
# All the target shells (dash, busybox ash, zsh) treat 'local x=$(cmd)' as an
# assignment (no word splitting), hence SC2046 is disabled.
# shellcheck disable=SC3043,SC2155,SC2046,SC2034

REBOOT_SENTINEL_FILE="/run/need-reboot"

# ---
# Error handling support
# ---

# _die: Exit script even from subshells while not evaluating the "die" handler.
# die:  Exit script even from subshells while evaluating "die" handler.
# before_dying: Define expression to evaluate when before dying.
#
# A "die" in the top-level shell evaluates the handler set by "before_dying"
# (if any) and exits with its exit code; a "die" in a subshell (e.g. inside a
# command substitution) exits that subshell with code 112, which the caller
# may propagate explicitly with '|| _exit_handler "$?"'.

_die_handler=''

# Return success if running in the top-level shell (not in a subshell). This is
# done by comparing $$ with the PID of the current process which is read by the
# shell itself (no fork) from /proc/self/stat.
_in_top_level_shell() {
    local _cur_pid='' _rest=''
    { read -r _cur_pid _rest < /proc/self/stat; } 2>/dev/null
    if [ -z "$_cur_pid" ]; then
        # Fallback (/proc not available): the parent of a process exec'ed from
        # a subshell of the current shell is the current shell.
        _cur_pid=$(exec /bin/sh -c 'echo "$PPID"')
    fi
    [ "$_cur_pid" = "$$" ]
}

# Replacement for bash's "set -E; trap _exit_handler ERR": call it explicitly
# as 'var=$(func) || _exit_handler "$?"' where a "die" inside the command
# substitution must be propagated to the current shell.
#
# $1: exit code of a failed command (default: $?).
_exit_handler() {
    local ec="${1:-$?}"
    if [ "$ec" -eq 113 ]; then
        exit "$ec"
    elif [ "$ec" -ge 64 ] && [ "$ec" -le 112 ]; then
        if _in_top_level_shell && [ -n "$_die_handler" ]; then
            # This is the top-level shell (run it and use its exit code).
            eval "$_die_handler"
            exit "$?"
        fi
        # Any exit code in the "user-defined" range propagates to the parent shell.
        exit "$ec"
    fi
    return "$ec"
}

_die() { exit 113; }
die() {
    log "FATAL: $*"
    if _in_top_level_shell && [ -n "$_die_handler" ]; then
        # This is the top-level shell (run it and use its exit code).
        eval "$_die_handler"
        exit "$?"
    fi
    exit 112;
}
before_dying() { _die_handler="$1"; }
# ---

req_program() {
    if [ ! -x "$1" ]; then
        echo "FATAL: Program not found $1." >&2; _die;
    fi
    return 0
}

# External common programs:
# Note: aliases must be defined before the functions using them are defined
# (some shells expand aliases inside $(...) when the function is defined).
req_program "/usr/bin/date"        && alias DATE="/usr/bin/date"
req_program "/usr/bin/mkdir"       && alias MKDIR="/usr/bin/mkdir"
req_program "/usr/bin/sed"         && alias SED="/usr/bin/sed"
req_program "/usr/bin/sha256sum"   && alias SHA256SUM="/usr/bin/sha256sum"
req_program "/usr/bin/touch"       && alias TOUCH="/usr/bin/touch"

# ---
# Basic logging infrastructure initialization.
# ---
prep_log_or_abort() {
    if [ "$LOG_ENABLED" = "1" ]; then
        if ! MKDIR -p "${LOG_DIR}"; then
            echo "Cannot create log directory" >&2; _die
        fi
        if ! TOUCH "${LOG_FILE}"; then
            echo "Cannot access log directory" >&2; _die
        fi
    fi
    return 0
}

log() {
    if [ "$LOG_ENABLED" = "1" ]; then
        printf '%s\n' "$(DATE '+%Y/%m/%d-%H:%M%S') $*" >>"$LOG_FILE"
    fi
}

log_action() {
    if [ "$LOG_ENABLED" = "1" ]; then
       (echo ""
        echo "---"
        printf '%s\n' "Date: $(DATE)"
        printf '%s\n' "Event: $1"
        # Note: 'shift' without arguments is a fatal error in some shells (e.g. dash).
        [ $# -gt 0 ] && shift
        echo "---"
        [ $# -ne 0 ] && echo "Extra parameters:"
        for parm in "$@"; do
            printf '%s\n' "- $parm"
        done
        if [ "$LOG_VARS" = "1" ]; then
            echo "Environment variables:"
            env
        fi) >>"$LOG_FILE"
    fi
}

# ---
# Finish logging infrastructure initialization.
# ---

get_file_sha256() {
    local fname="$1"
    [ -r "$fname" ] || die "Cannot read $fname"
    local sha256=$(SHA256SUM "$fname" | SED -Ene 's/^[[:space:]]*([0-9a-f]{64})[[:space:]]*.*$/\1/p')
    [ -n "$sha256" ] || die "Cannot determine $fname's sha256"
    printf '%s\n' "$sha256"
    return 0
}

check_target_sha256() {
    local real_sha256=$(get_file_sha256 "$SECONDARY_FIRMWARE_PATH")
    local exp_sha256="$SECONDARY_FIRMWARE_SHA256"
    if [ "$real_sha256" = "$exp_sha256" ]; then
        log "Firmware file passed SHA-256 check"
        return 0
    fi
    die "SHA-256 mismatch for $SECONDARY_FIRMWARE_PATH (actual: $(printf '%.12s' "$real_sha256")..., exp.: $(printf '%.12s' "$exp_sha256")...)"
}

check_install_vars() {
    [ -n "$SECONDARY_CUSTOM_METADATA" ] || die "SECONDARY_CUSTOM_METADATA is not set"
    [ -n "$SECONDARY_FIRMWARE_PATH" ]   || die "SECONDARY_FIRMWARE_PATH is not set"
    [ -n "$SECONDARY_FIRMWARE_SHA256" ] || die "SECONDARY_FIRMWARE_SHA256 is not set"
}

on_install_failed() {
    if [ "$LOG_ENABLED" = "1" ]; then
        echo '{"status": "failed", "message": "action failed; check log at '"$LOG_FILE"'"}'
    else
        echo '{"status": "failed", "message": "action failed; enable log to see more"}'
    fi
    exit 0
}
