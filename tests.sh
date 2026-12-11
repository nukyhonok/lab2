#!/bin/sh
# Basic checks for the original main with error return codes set to 1.
# Empty search patterns and collisions with an existing temp.txt file are not covered.
set -eu

cd "$(dirname "$0")"
program="$PWD/sed_simplified"
fixtures="$PWD/tests"
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' 0
trap 'exit 1' HUP INT TERM
cd "$test_dir"
passed=0

check_success() {
    expected=$1
    shift
    if ! "$program" "$@" >stdout.log 2>stderr.log; then
        printf 'Команда завершилась с ошибкой: %s\n' "$*" >&2
        cat stderr.log >&2
        exit 1
    fi
    diff -u "$expected" "$1"
    passed=$((passed + 1))
}

check_error() {
    cp input.txt before
    if "$program" "$@" >stdout.log 2>stderr.log; then
        status=0
    else
        status=$?
    fi
    if [ "$status" -ne 1 ] || [ ! -s stderr.log ]; then
        printf 'Ожидались код 1 и сообщение в stderr: %s\n' "$*" >&2
        exit 1
    fi
    diff -u before input.txt
    passed=$((passed + 1))
}

# Check all four commands, empty lines and a missing final newline.
cp "$fixtures/common.in" input.txt
check_success "$fixtures/replace.expected" input.txt -r old new
cp "$fixtures/common.in" input.txt
check_success "$fixtures/delete.expected" input.txt -d old
cp "$fixtures/common.in" input.txt
check_success "$fixtures/prefix.expected" input.txt -p '> '
cp "$fixtures/common.in" input.txt
check_success "$fixtures/suffix.expected" input.txt -s '!'

# Check an empty replacement and an unsuccessful search.
cp "$fixtures/common.in" input.txt
check_success "$fixtures/empty-replace.expected" input.txt -r old ''
cp "$fixtures/common.in" input.txt
check_success "$fixtures/common.in" input.txt -r missing new
check_success "$fixtures/common.in" input.txt -d missing
check_success "$fixtures/common.in" input.txt -p ''
check_success "$fixtures/common.in" input.txt -s ''

# An empty file must stay empty after every command.
: >empty
for command in -r -d -p -s; do
    : >input.txt
    if [ "$command" = -r ]; then
        check_success empty input.txt "$command" old new
    else
        check_success empty input.txt "$command" old
    fi
done

# Replacements must use only the original, nonoverlapping matches.
printf 'aba\n' >input.txt
printf 'aabaa\n' >expected
check_success expected input.txt -r a aa
printf 'aaaaa\n' >input.txt
printf 'XXa\n' >expected
check_success expected input.txt -r aa X

# Patterns and replacement text are literal strings.
printf '.*() .*()\n' >input.txt
printf '%s\n' '&\1 &\1' >expected
check_success expected input.txt -r '.*()' '&\1'
printf '.*()\nkeep\n' >input.txt
printf 'keep\n' >expected
check_success expected input.txt -d '.*()'

# Check UTF-8 text and a long line without a fixed-size buffer.
printf 'начало конец\n' >input.txt
printf 'начало текст\n' >expected
check_success expected input.txt -r конец текст
awk 'BEGIN { for (i = 0; i < 1048576; i++) printf "a"; print "old" }' >input.txt
awk 'BEGIN { for (i = 0; i < 1048576; i++) printf "a"; print "new" }' >expected
check_success expected input.txt -r old new

# Invalid arguments must return 1 and preserve the source file.
cp "$fixtures/common.in" input.txt
check_error
check_error input.txt
check_error input.txt -r
check_error input.txt -r old
check_error input.txt -p text extra
check_error input.txt -d text extra
check_error input.txt -s text extra
check_error input.txt -r old new extra
check_error input.txt -unknown text
check_error missing.txt -p text
check_error . -p text
mkdir temp.txt
check_error input.txt -p text
rmdir temp.txt

# Also check a source path containing spaces.
mkdir 'folder with spaces'
cp "$fixtures/common.in" 'folder with spaces/input.txt'
check_success "$fixtures/replace.expected" 'folder with spaces/input.txt' -r old new

# Limit output size to cause a real write error, leaving the source intact.
awk 'BEGIN { for (i = 0; i < 8192; i++) printf "a"; print "" }' >input.txt
cp input.txt before
if (trap '' XFSZ; ulimit -f 1; "$program" input.txt -p '> ') >stdout.log 2>stderr.log; then
    status=0
else
    status=$?
fi
if [ "$status" -ne 1 ] || [ ! -s stderr.log ]; then
    printf 'Не обработана ошибка записи\n' >&2
    exit 1
fi
diff -u before input.txt
passed=$((passed + 1))

printf 'Базовые проверки пройдены: %s\n' "$passed"
