#!/bin/bash
# Script to update all .po files from the .pot template file

# dealing with verbose option and optional mods argument
# ----------------------------------------------------------
OPTIND=1  # Reset in case getopts has been used previously in the shell.
# default to file name in comment, no line number
# it is useful to have poEdit sort by file
FILE_COMMENT="add-location=file"
#to force reorder of .po files (default is ordering only new entries)
FORCE_ORDER= false

# Parse the script options (looks for '-v')
# -v for verbose log, or set VERBOSE=true as an environment variable
# -l to display source code file name and line number in comment
while getopts "vflo" opt; do
    case $opt in
        v) VERBOSE=true ;;
        l) FILE_COMMENT="add-location" ;;
        o) FORCE_ORDER= true ;;
        *) echo "Usage: $0 [-v]" >&2; exit 1 ;;
    esac
done

# Custom echo function that checks the VERBOSE variable
log() {
    if [ "$VERBOSE" = true ]; then
        echo "$@"
    fi
}

shift $((OPTIND-1))
[ "${1:-}" = "--" ] && shift

# If an argument is provided ($1), we use it. Otherwise, we fallback to a default list.
if [ -n "$*" ]; then
    MODS="$*"
else
    # Default list if you just type the command without argument
    MODS="*/"
fi

# doing the job
# ------------------------------------------------------------

# pot and po files should be in /locale folder of each mod
LOCALE_DIR="locale" 

cd mods/

# Loop through each mods
for modpath in $MODS; do
    # Remove the trailing slash for cleaner paths (optional)
    modpath="${modpath%/}"
    modname=`grep "name = " $modpath/mod.conf | sed "s/name = //"`

    # Check if the directory actually exists before doing anything
    if [ -d "$modpath" ]; then
        cd $modpath
        POT_FILE="$LOCALE_DIR/$modname.pot"

        if [ -f "$POT_FILE" ]; then
            log "\nTemplate file $modname: $POT_FILE"
            echo "Processing $modname mod"
            log "------------------------------------------------------------------"

            # First thing first, update the .pot template. We place it in the po/
            # directory at the top level. 
            # You need a recent enough xgettext that supports
            # --package-name
            log "Extracting translatable strings..."
            # Deletes the header, we will add our fixed one
            # S or FS or NS(string)
            # PS(singular string, plural string, number)
            # SC or NFS(context, string) 
            # are current extracted functions
            # This needs to be updated if we add more.
            xgettext --package-name="Exile" \
                     --package-version="0.4" \
                     --from-code=UTF-8 \
                     --add-comments='TR:' \
                     --sort-by-file \
                     --$FILE_COMMENT \
                     --keyword=S \
                     --keyword=FS \
                     --keyword=NS \
                     --keyword=PS:1,2 \
                     --keyword=SC:1c,2 \
                     --keyword=NSC:1c,2 \
                     --no-wrap \
                     --output="temp.pot" \
                     `find . -name '*.lua'`

            # Don't update the .pot file if only the date changed
            if diff -I 'POT-Creation-Date:' temp.pot "$POT_FILE" >/dev/null; then 
                rm temp.pot
                log "No changes needed in $POT_FILE.\n";
            else
                mv temp.pot "$POT_FILE"
                log "$POT_FILE updated in $modpath!\n";
            fi

            # I made the choice to performe the update of .po files anyway
            # In case someone fixed the .pot already (so no changes by the script) but .po are not refreshed.
            # Loop through all .po files in the locale directory
            for po_file in $LOCALE_DIR/*.po; do
                # Check if the file exists to avoid errors if the folder is empty
                [ -e "$po_file" ] || continue

                log "Updating: $po_file"
                if [ "$FORCE_ORDER" = false ] ; then
                    # msgmerge merges the existing .po file with the new strings from the .pot file
                    # do not save old version of the files
                    # do not try to guess new entries translations
                    # keep old translations #| msgid comments
                    # do not wrap long lines
                    # --qiet to not display progress bar
                    msgmerge --update --backup=none --previous --sort-by-file --no-wrap --quiet "$po_file" "$POT_FILE"
                
                else 
                    msgmerge --no-wrap --quiet "$po_file" "$POT_FILE" -o "$po_file".tmp
                    mv "$po_file".tmp "$po_file"
                fi
            done

            log "PO files update completed in $modpath!\n"
        # If no .pot file was found for thatm od
        else
            log "No existing ${modname}.pot file found for $modpath, skipping."
        fi
        cd ..
    else
        echo "Error: no $modpath mod found, skipping."
    fi
done

echo "Completed update of existing .pot and .po files."
