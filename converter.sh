#!/usr/bin/bash
convert() {
    file_name="definitions.txt"

    if [ ! -s "$file_name" ]; then
        echo "Please add a definition first!"
        return
    fi

    echo "Type the line number to convert units or '0' to return"

    awk '{print NR". "$0}' "$file_name"

    while true; do
        read line_number

        if [[ "$line_number" == "0" ]]; then
            return
        fi

        total_lines=$(wc -l < "$file_name")

        if [[ "$line_number" =~ ^[0-9]+$ ]] && [ "$line_number" -ge 1 ] && [ "$line_number" -le "$total_lines" ]; then

            definition=$(sed -n "${line_number}p" "$file_name")
            constant=$(echo "$definition" | awk '{print $2}')
            definition_name=$(echo "$definition" | awk '{print $1}')

            echo "Enter a value to convert:"
            while true; do
                read -a value_input

                num='^-?[0-9]*\.?[0-9]+$'
                if [ "${#value_input[@]}" == 1 ] && [[ "${value_input[0]}" =~ $num ]]; then
                    value="${value_input[0]}"

                    result=$(echo "scale=2; $constant * $value" | bc -l)
                    printf "Result: %s\n" "$result"

                    break
                else
                    echo "Enter a float or integer value!"
                fi
            done

            break

        else
            echo "Enter a valid line number!"
        fi
    done
}

add_definition() {
    file_name="definitions.txt"
    while true; do
        echo "Enter a definition:"

        read -a user_input
        arr_length="${#user_input[@]}"
        definition="${user_input[0]}"
        constant="${user_input[1]}"

        re='^[A-Za-z]+_to_[A-Za-z]+$'
        num='^-?[0-9]*\.?[0-9]+$'

        if [ "$arr_length" == 2 ] && [[ "$definition" =~ $re ]] && [[ "$constant" =~ $num ]]; then
            echo "$definition $constant" >> "$file_name"
            return
        else
            echo "The definition is incorrect!"
        fi
    done
}

delete_definition() {
    file_name="definitions.txt"

    if [ ! -s "$file_name" ]; then
        echo "Please add a definition first!"
        return
    fi

    echo "Type the line number to delete or '0' to return"

    awk '{print NR". "$0}' "$file_name"

    while true; do
        read line_number

        if [[ "$line_number" == "0" ]]; then
            return
        fi

        total_lines=$(wc -l < "$file_name")

        if [[ "$line_number" =~ ^[0-9]+$ ]] && [ "$line_number" -ge 1 ] && [ "$line_number" -le "$total_lines" ]; then

            sed -i "${line_number}d" "$file_name"
            return

        else
            echo "Enter a valid line number!"
        fi
    done
}

echo "Welcome to the Simple converter!"
echo ""

while true; do
    echo "Select an option"
    echo "0. Type '0' or 'quit' to end program"
    echo "1. Convert units"
    echo "2. Add a definition"
    echo "3. Delete a definition"

    read -a choice_input
    case ${choice_input[0]} in
        0 | "quit")
            echo "Goodbye!"
            exit 0
            ;;
        1)
            convert
            ;;
        2)
            add_definition
            ;;
        3)
            delete_definition
            ;;
        *)
            echo "Invalid option!"
            ;;
    esac
done