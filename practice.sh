#!/bin/bash

MY_VAR="Hello"
export MY_VAR

echo "Script Start"
echo "Variable Value: $MY_VAR"

if [ "$MY_VAR" = "Hello" ]; then
    echo "MY_VAR is Hello"
fi

for i in 1 2 3; do
    echo "Loop $i"
done

case "$MY_VAR" in
"Hello") echo "Matched Hello" ;;
"World") echo "Matched World" ;;
esac

function greet {
    echo "Welcome to Hacking World!"
}
greet

echo "Sum: $(expr 3 + 5)"
