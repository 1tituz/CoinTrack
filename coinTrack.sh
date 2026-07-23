#!/bin/bash

# ==============================================
# GLOBAL VARIABLES
# ==============================================
API_KEY=""  # Global variable for API key

# ==============================================
# DEPENDENCY CHECK
# ==============================================
check_dependencies() {
    local missing_deps=()
    local deps=("jq" "curl" "awk" "sed" "tr" "cut")

    clear

#    echo ""
#    echo -e "    ${BOLD}Checking system dependencies...${NC}"
#    echo ""

    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing_deps+=("$dep")
            echo -e "    🚨 ${RED}$dep${NC} - ${RED}NOT FOUND${NC}"
        fi
    done

    echo ""

    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        echo -e "    ${RED}${BOLD}❗ Missing dependencies detected!${NC}"
        echo ""
        echo -e "    Please install the following packages:"
        echo ""

        if [[ "$(uname)" == "Darwin" ]]; then
            echo -e "    ${YELLOW}macOS:${NC} brew install ${missing_deps[*]}"
        elif [[ -f /etc/debian_version ]]; then
            echo -e "    ${YELLOW}Debian/Ubuntu:${NC} sudo apt install ${missing_deps[*]}"
        elif [[ -f /etc/fedora-release ]] || [[ -f /etc/redhat-release ]]; then
            echo -e "    ${YELLOW}Fedora/RHEL:${NC} sudo dnf install ${missing_deps[*]}"
        elif [[ -f /etc/arch-release ]]; then
            echo -e "    ${YELLOW}Arch Linux:${NC} sudo pacman -S ${missing_deps[*]}"
        else
            echo -e "    ${YELLOW}Please install:${NC} ${missing_deps[*]}"
        fi

        echo ""
        read -p "    Press Enter to exit..."
        exit 1
    else
        if [[ -f "db.json" ]]; then
            API_KEY=$(jq -r '.DATA.apiKey' db.json)
        fi
    fi
}

# ==============================================
# DATABASE CREATION
# ==============================================
create_initial_db() {
    echo ""
    echo -e "    ${CYAN}${BOLD}📦 Creating initial database with example coins...${NC}"
    echo ""

    cat > db.json << 'EOF'
{
    "DATA": {
        "apiKey": "",
        "Currency": "USD",
        "Portfolio": "1",
        "sortTable": "a",
        "Lable": "on",
        "lastValueRefresh": 0,
        "Totalvalue": "0",
        "sortBy": "marketcap",
        "Coins": {
            "bitcoin": {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": "BTC",
                "name": "Bitcoin"
            },
            "ethereum": {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": "ETH",
                "name": "Ethereum"
            },
            "binancecoin": {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": "BNB",
                "name": "BNB"
            },
            "ripple": {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": "XRP",
                "name": "XRP"
            },
            "solana": {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": "SOL",
                "name": "Solana"
            },
            "tron": {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": "TRX",
                "name": "TRON"
            }
        }
    }
}
EOF

    echo -e "    ${GREEN}✅ Database created with 6 example coins:${NC}"
    echo ""
    echo -e "    ${BOLD}BTC${NC}  - Bitcoin"
    echo -e "    ${BOLD}ETH${NC}  - Ethereum"
    echo -e "    ${BOLD}BNB${NC}  - BNB"
    echo -e "    ${BOLD}XRP${NC}  - XRP"
    echo -e "    ${BOLD}SOL${NC}  - Solana"
    echo -e "    ${BOLD}TRX${NC}  - TRON"
    echo ""
    sleep 1
    check_api_key
}

# ==============================================
# API KEY SETUP
# ==============================================
setup_api_key() {
    echo ""
    echo -e "    ${CYAN}${BOLD}🔑 CoinGecko API Key Setup${NC}"
    echo ""
    echo -e "    ${GRAY3}CoinGecko requires a personal API key for accessing the API.${NC}"
    echo -e "    ${GRAY3}You can get a free Demo API key at:${NC}"
    echo -e "    ${BOLD}https://www.coingecko.com/en/api/pricing${NC}"
    echo ""
    echo -e "    ${GRAY3}Select 'Create Free Account' and generate your key.${NC}"
    echo ""

    read -p "    Enter your CoinGecko API key: " api_key_input

    # Überprüfen, ob eine Eingabe gemacht wurde
    if [[ -z "$api_key_input" ]]; then
        create_initial_db
        echo ""
        echo -e "    ${YELLOW}❗ No API key entered. Cannot proceed without a key.${NC}"
        echo -e "    ${YELLOW}Please restart the script and enter your key.${NC}"
        sleep 3
        exit 1
    fi

    # API_KEY in die globale Variable und in db.json speichern
    API_KEY="$api_key_input"
    jq --arg key "$API_KEY" '.DATA.apiKey = $key' db.json > db.json.tmp && mv db.json.tmp db.json

    echo ""
    echo -e "    ${GREEN}${BOLD}✅ API key saved successfully!${NC}"
    echo ""
    sleep 1
    START
}
# ==============================================
# CHECK API KEY
# ==============================================
check_api_key() {
    # Create db.json if it doesn't exist
    if [[ ! -f "db.json" ]]; then
        echo ""
        echo -e "    ${YELLOW}❗ db.json not found. Creating new database...${NC}"
        echo '{"DATA": {"apiKey": "", "Currency": "USD", "Portfolio": "1", "sortTable": "a", "Lable": "on", "lastValueRefresh": 0, "Totalvalue": "0", "Coins": {}}}' > db.json
    fi

    # Read API key from db.json
    local api_key_from_db=$(jq -r '.DATA.apiKey // ""' db.json 2>/dev/null)

    # If no API key exists, run setup
    if [[ -z "$api_key_from_db" ]] || [[ "$api_key_from_db" == "null" ]] || [[ "$api_key_from_db" == "" ]]; then
        setup_api_key
    else
        # Store API key in global variable
        API_KEY="$api_key_from_db"
        echo -e "    ${GREEN}✅ API key loaded from database.${NC}"
        sleep 1
        START
    fi
}

# ==============================================
# REFRESH PRICES (using global API_KEY)
# ==============================================
REFRESHprices () {
    coins=$(jq -r '.DATA.Coins | keys | join(",")' db.json)

    prices=$(curl --silent --request GET \
        --url "https://api.coingecko.com/api/v3/simple/price?vs_currencies=usd&ids=$coins&include_market_cap=true&include_24hr_vol=true&include_24hr_change=true&x_cg_demo_api_key=$API_KEY")

    if [[ -z "$prices" || "$prices" == "{}" ]]; then
        echo "    🚨 Error fetching prices!"
        return 1
    fi

    jq --argjson prices "$prices" '
        .DATA.Coins |= with_entries(
            ($prices[.key].usd // .value.currentPrice) as $new_price |
            .value.currentPrice_old = .value.currentPrice |
            .value.currentPrice = $new_price |
            .value.Marketcap = ($prices[.key].usd_market_cap // .value.Marketcap) |
            .value.volume_24h = ($prices[.key].usd_24h_vol // .value.volume_24h) |
            .value.change24h = ($prices[.key].usd_24h_change // .value.change24h) |
            .value.FIATholding = ((.value.Holding | tonumber) * $new_price | tostring)
        )
    ' db.json > db.json.tmp && mv db.json.tmp db.json

    SHOWtable
}

# ==============================================
# UPDATE API KEY (with global variable update)
# ==============================================
update_api_key() {
    echo ""
    echo -e "    ${CYAN}${BOLD}🔑 Update CoinGecko API Key${NC}"
    echo ""

    local current_key=$(jq -r '.DATA.apiKey // ""' db.json 2>/dev/null)
    echo ""
    echo -e "    ${GRAY3}CoinGecko requires a personal API key for accessing the API.${NC}"
    echo -e "    ${GRAY3}You can get a free Demo API key at:${NC}"
    echo -e "    ${BOLD}https://www.coingecko.com/en/api/pricing${NC}"
    echo ""
    echo -e "    ${GRAY3}Select 'Create Free Account' and generate your key.${NC}"
    echo ""
    echo ""
    echo -e "    ${GRAY3}Current API key: ${BOLD}${current_key:0:10}...${NC}"
    echo ""
    read -p "    Enter new API key (or 0 to cancel): " new_key

    if [[ -z "$new_key" ]] || [[ "$new_key" == "0" ]]; then
        echo ""
        echo -e "    ${YELLOW}❗ Update cancelled.${NC}"
        sleep 1
        START
    fi

    # Update global variable
    API_KEY="$new_key"

    # Update db.json
    jq --arg key "$new_key" '.DATA.apiKey = $key' db.json > db.json.tmp && mv db.json.tmp db.json

    echo ""
    echo -e "    ${GREEN}${BOLD}✅ API key updated successfully!${NC}"
    sleep 1
    START
}

# ==============================================
# TERMINAL SETUP
# ==============================================
printf '\033[8;45;162t'

# ==============================================
# COLOR DEFINITIONS
# ==============================================
GRAY1='\033[38;5;236m'
GRAY2='\033[38;5;242m'
GRAY3='\033[38;5;248m'
GRAY4='\033[38;5;252m'
GREEN='\033[0;32m'
PURPLE='\033[0;35m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
CYAN='\e[0;36m'
NC='\033[0m'
BOLD='\033[1m'

# ==============================================
# MAIN START FUNCTION
# ==============================================
START () {
    clear
    echo;echo;
    LOGO
    echo;echo;
    if [[ ! -f "db.json" ]]; then
        create_initial_db
#        check_api_key
    fi
    echo;
    REFRESHprices
    MENU
}

LOGO () {
    if [[ -z $lable || $lable == "on" ]]; then
        echo -e "                   _    _______             _     "
        echo -e "                  (_)  |__   __|           | |   "
        echo -e "          ___ ___  _ _ __ | |_ __ __ _  ___| | __"
        echo -e "         / __/ _ \| |  _ \| |  __/ _  |/ __| |/ / "
        echo -e "        | (_| (_) | | | | | | | | (_| | (__|   < "
        echo -e "         \___\___/|_|_| |_|_|_|  \____|\___|_|\_\ "
    fi
    echo;echo;
}

# ==============================================
# RUN CHECKS AND START
# ==============================================

# 1. Check dependencies
check_dependencies


# Note: The rest of your functions (MENU, ADDcoin_by_symbol, etc.)
# can now use $API_KEY without reading from db.json each time.

COINLIST () {
    curl --request GET \
  --url https://api.coingecko.com/api/v3/coins/list \
  --header "x-cg-pro-api-key: $API_KEY" | jq
}
MENU () {
    echo;echo;echo;
    echo -e "    [${BOLD}enter${NC}] Refresh Price | [${BOLD}Symbol${NC}] History | [${BOLD}a${NC}] Add Coin | [${BOLD}d${NC}] Delete Coin | [${BOLD}h${NC}] Update Holdings | [${BOLD}s${NC}] Sort Coins | [${BOLD}k${NC}] Update API Key | [${BOLD}q${NC}] Quit"
    echo;
    read -p "    : " sct

    if [[ -z "$sct" ]]; then
        START
        elif [[ "$sct" == "a" || "$sct" == "A" ]]; then
            ADDcoin_by_symbol
        elif [[ "$sct" == "h" || "$sct" == "H" ]]; then
            UPDATEholding
        elif [[ "$sct" == "d" || "$sct" == "D" ]]; then
            DELcoin_interactive
        elif [[ "$sct" == "s" || "$sct" == "S" ]]; then
            SORTcoins
        elif [[ "$sct" == "c" || "$sct" == "C" ]]; then
            COINLIST
        # Check if it's a symbol (2-5 characters, letters only)
        elif [[ "$sct" =~ ^[A-Za-z]{2,5}$ ]]; then
            HISTORYtable "$sct"
        elif [[ "$sct" == "k" || "$sct" == "K" ]]; then
            update_api_key
        elif [[ "$sct" == "q" || "$sct" == "Q" ]]; then
             return 0
        else
            START
        fi

}
REFRESHprices () {
    coins=$(jq -r '.DATA.Coins | keys | join(",")' db.json)

#    echo "    🌀 Fetching current prices from CoinGecko..."
    prices=$(curl --silent --request GET \
        --url "https://api.coingecko.com/api/v3/simple/price?vs_currencies=usd&ids=$coins&include_market_cap=true&include_24hr_vol=true&include_24hr_change=true&x_cg_demo_api_key=$API_KEY")

    if [[ -z "$prices" || "$prices" == "{}" ]]; then
        echo "    🚨 Error fetching prices!"
        return 1
    fi

#   echo "    ✅ Prices fetched successfully!"

    jq --argjson prices "$prices" '
        .DATA.Coins |= with_entries(
            # Save new price
            ($prices[.key].usd // .value.currentPrice) as $new_price |
            .value.currentPrice_old = .value.currentPrice |
            .value.currentPrice = $new_price |
            .value.Marketcap = ($prices[.key].usd_market_cap // .value.Marketcap) |
            .value.volume_24h = ($prices[.key].usd_24h_vol // .value.volume_24h) |
            .value.change24h = ($prices[.key].usd_24h_change // .value.change24h) |
            # Recalculate FIATholding with new price
            .value.FIATholding = ((.value.Holding | tonumber) * $new_price | tostring)
        )
    ' db.json > db.json.tmp && mv db.json.tmp db.json

   # echo "✅ Prices, Marketcap and FIATholding updated!"
    SHOWtable
}
APIcall () {
    # Move currentPrice to _old
    move=$(cat db.json | jq '.DATA.Coins |= with_entries(
      .value.currentPrice_old = .value.currentPrice
    )')
    echo "$move" | jq > db.json

    # API call
    coins=$(cat db.json | jq -r '.DATA.Coins | keys | join(",")')

    local response=$(curl --silent --request GET \
      --url "https://api.coingecko.com/api/v3/simple/price?vs_currencies=usd&ids="$coins"&include_market_cap=true&include_24hr_vol=true&include_24hr_change=true&x_cg_demo_api_key=$API_KEY")

    # Check if response is valid
    if [[ -z "$response" || "$response" == "{}" ]]; then
        echo "    🚨 Error: No valid response from API"
        exit 1
    fi

    WRITEtoDB "$response"
}
WRITEtoDB () {


    # Pass as --arg (as string, then parse)
    local new=$(jq --arg prices "$1" '
      ($prices | fromjson) as $prices_obj
      | .DATA.Coins |= with_entries(
          .value.currentPrice = ($prices_obj[.key].usd // .value.currentPrice) |
          .value.Marketcap = ($prices_obj[.key].usd_market_cap // .value.Marketcap) |
          .value.volume_24h = ($prices_obj[.key].usd_24h_vol // .value.volume_24h) |
          .value.change24h = ($prices_obj[.key].usd_24h_change // .value.change24h)
        )
    ' db.json)

    # Write new prices
    echo $new | jq > db.json
}

ADDcoin_from_api () {
    echo ""
    echo ""
    echo -e "    ${CYAN}${BOLD}===> Fuzzy Coin Search${NC}"
    echo -e "${GRAY4}"

    echo "    🌀 Loading coin list from CoinGecko..."

    coin_list=$(curl -s --request GET \
        --url "https://api.coingecko.com/api/v3/coins/list")

    if [[ -z "$coin_list" ]] || [[ "$coin_list" == "[]" ]] || [[ "$coin_list" == "null" ]]; then
        echo "    ❗ Error loading coin list!"
        sleep 2s
        START
        return
    fi

    total_coins=$(echo "$coin_list" | jq '. | length')
    echo "    ✅ Coin list loaded! ($total_coins coins available)"
    echo ""

    read -p "    Search term (Symbol, Name or ID): " search_term

    if [[ -z "$search_term" ]]; then
        START
        return
    fi

    search_term_lower=$(echo "$search_term" | tr '[:upper:]' '[:lower:]')

    results=$(echo "$coin_list" | jq -r --arg search "$search_term_lower" '
        .[] |
        select(
            ((.id // "") | ascii_downcase | contains($search)) or
            ((.symbol // "") | ascii_downcase | contains($search)) or
            ((.name // "") | ascii_downcase | contains($search))
        ) |
        "\(.id)|\(.name)|\(.symbol)"
    ')

    if [[ -z "$results" ]]; then
        echo "    ❗ No coins found for '$search_term'!"
        sleep 2s
        ADDcoin_from_api
        return
    fi

    IFS=$'\n' read -rd '' -a result_array <<< "$results"
    total_results=${#result_array[@]}

    echo ""
    echo "    Coins found: ($total_results matches)"
    echo "    --------------------------------------------------------------------------------------------------------------"

    # Display ALL results (no limit)
    count=0
    for result in "${result_array[@]}"; do
        ((count++))
        id=$(echo "$result" | cut -d'|' -f1)
        name=$(echo "$result" | cut -d'|' -f2)
        symbol=$(echo "$result" | cut -d'|' -f3)
        printf "    ${BOLD}%2d. %-55s${NC} (%s) - %s\n" "$count" "$name" "$symbol" "$id"
    done

    echo ""
    read -p "    Select coin number (or 0 to go back): " selection

    if [[ -z "$selection" ]] || [[ "$selection" == "0" ]]; then
        START
        return
    elif ! [[ "$selection" =~ ^[0-9]+$ ]] || [[ "$selection" -lt 1 ]] || [[ "$selection" -gt "$total_results" ]]; then
        echo "    ❗ ${BOLD}Invalid selection!${NC}"
        sleep 1s
        ADDcoin_from_api
        return
    fi

    selected="${result_array[$((selection-1))]}"
    id=$(echo "$selected" | cut -d'|' -f1)
    name=$(echo "$selected" | cut -d'|' -f2)
    symbol=$(echo "$selected" | cut -d'|' -f3)
    symbol=$(echo "$symbol" | tr '[:lower:]' '[:upper:]')

    if jq -e ".DATA.Coins.\"$id\"" db.json > /dev/null 2>&1; then
        echo ""
        echo "    ❗ Coin '$name ($symbol)' already exists in database!"
        sleep 2s
        ADDcoin_from_api
        return
    fi

    jq --arg id "$id" --arg name "$name" --arg symbol "$symbol" '
        .DATA.Coins[$id] = {
            "Holding": "0",
            "FIATholding": "0",
            "Marketcap": "0",
            "currentPrice": 0,
            "currentPrice_old": 0,
            "change24h": "0",
            "volume_24h": "0",
            "symbol": $symbol,
            "name": $name
        }
    ' db.json > db.json.tmp && mv db.json.tmp db.json

    echo ""
    echo "    ✅ Coin '$name ($symbol)' has been added!"
#    echo "    📑 ID: $id"
    echo ""
    sleep 1s
    START
}



ADDcoin_by_symbol () {
    echo ""
    echo -e "    ${CYAN}${BOLD}===> Add Coin by Symbol${NC}"
    echo ""

    read -p "    Enter Symbol (e.g., BTC, ETH): " input_symbol

    if [[ -z "$input_symbol" ]]; then
        START
        return
    fi

    # Convert to uppercase for display, lowercase for API search
    input_symbol_display=$(echo "$input_symbol" | tr '[:lower:]' '[:upper:]')
    input_symbol_search=$(echo "$input_symbol" | tr '[:upper:]' '[:lower:]')

    # Check if symbol already exists in db.json
    existing_coin=""
    coins=($(jq -r '.DATA.Coins | keys[]' db.json))
    for c in "${coins[@]}"; do
        symbol=$(jq -r ".DATA.Coins.\"$c\".symbol // \"$c\"" db.json | tr '[:lower:]' '[:upper:]')
        if [[ "$symbol" == "$input_symbol_display" ]]; then
            existing_coin="$c"
            break
        fi
    done

    if [[ -n "$existing_coin" ]]; then
        echo "    ❗ Symbol '$input_symbol_display' already exists in database!"
        sleep 2s
        START
        return
    fi
    echo ""
    # Get coin list from CoinGecko
    echo "    🌀 Searching for symbol '$input_symbol_display' on CoinGecko..."

    coin_list=$(curl -s --request GET \
        --url "https://api.coingecko.com/api/v3/coins/list")

    if [[ -z "$coin_list" ]] || [[ "$coin_list" == "[]" ]] || [[ "$coin_list" == "null" ]]; then
        echo "    🚨 Error loading coin list!"
        sleep 2s
        START
        return
    fi

    # Find all coins with this symbol
    results=$(echo "$coin_list" | jq -r --arg symbol "$input_symbol_search" '
        .[] |
        select(.symbol == $symbol) |
        "\(.id)|\(.name)|\(.symbol)"
    ')

    if [[ -z "$results" ]]; then
        echo -e "    ❗ ${BOLD}No coins found with symbol '$input_symbol_display'!${NC}"
        echo ""
        echo ""
        read -p "    Use fuzzy search? (y/N): " fuzzy_choice
        if [[ "$fuzzy_choice" =~ ^[yY]$ ]]; then
            ADDcoin_from_api
        else
            START
        fi
        return
    fi

    # Store results as array
    IFS=$'\n' read -rd '' -a result_array <<< "$results"
    total_results=${#result_array[@]}

    # If only one result, add it directly
    if [[ $total_results -eq 1 ]]; then
        selected="${result_array[0]}"
        id=$(echo "$selected" | cut -d'|' -f1)
        name=$(echo "$selected" | cut -d'|' -f2)
        symbol=$(echo "$selected" | cut -d'|' -f3 | tr '[:lower:]' '[:upper:]')

        echo "    ✅ Coin found"
        echo ""
        echo ""
        echo -e "    Name: ${BOLD}$name${NC}"
        echo -e "    Symbol: ${BOLD}$symbol${NC}"
        echo -e "    ID: ${BOLD}$id${NC}"
        echo ""
        read -p "    Add this coin? (y/N): " confirm

        if [[ ! "$confirm" =~ ^[yY]$ ]]; then
            echo ""
            echo -e "    ⛔ ${BOLD}Aborted!${NC}"
            sleep 1s
            START
            return
        fi

        # Add coin to db.json
        jq --arg id "$id" --arg name "$name" --arg symbol "$symbol" '
            .DATA.Coins[$id] = {
                "Holding": "0",
                "FIATholding": "0",
                "Marketcap": "0",
                "currentPrice": 0,
                "currentPrice_old": 0,
                "change24h": "0",
                "volume_24h": "0",
                "symbol": $symbol,
                "name": $name
            }
        ' db.json > db.json.tmp && mv db.json.tmp db.json

        echo ""
        echo "    ✅ Coin '$name ($symbol)' has been added!"
        sleep 1s
        START
        return
    fi

    # Multiple results - show selection menu
    echo "    📚 Multiple coins found with symbol '$input_symbol_display':"
    echo ""
    echo "    --------------------------------------------------------------------------"

    count=0
    for result in "${result_array[@]}"; do
        ((count++))
        id=$(echo "$result" | cut -d'|' -f1)
        name=$(echo "$result" | cut -d'|' -f2)
        symbol=$(echo "$result" | cut -d'|' -f3 | tr '[:lower:]' '[:upper:]')
        printf "     ${BOLD}%2d. %-35s${NC} (%s) - %s\n" "$count" "$name" "$symbol" "$id"
    done

    echo ""
    echo ""
    read -p "    Select coin number: " selection

    if [[ -z "$selection" ]] || [[ "$selection" == "0" ]]; then
        START
        return
    elif ! [[ "$selection" =~ ^[0-9]+$ ]] || [[ "$selection" -lt 1 ]] || [[ "$selection" -gt "$total_results" ]]; then
        echo ""
        echo -e "    ❗ ${BOLD}Invalid selection!${NC}"
        echo ""
        sleep 1s
        ADDcoin_by_symbol
        return
    fi

    # Extract selected coin
    selected="${result_array[$((selection-1))]}"
    id=$(echo "$selected" | cut -d'|' -f1)
    name=$(echo "$selected" | cut -d'|' -f2)
    symbol=$(echo "$selected" | cut -d'|' -f3 | tr '[:lower:]' '[:upper:]')

    # Check if coin already exists in db.json
    if jq -e ".DATA.Coins.\"$id\"" db.json > /dev/null 2>&1; then
        echo ""
        echo "   ❗ Coin '$name ($symbol)' already exists in database!"
        sleep 2s
        ADDcoin_by_symbol
        return
    fi

    # Add coin to db.json
    jq --arg id "$id" --arg name "$name" --arg symbol "$symbol" '
        .DATA.Coins[$id] = {
            "Holding": "0",
            "FIATholding": "0",
            "Marketcap": "0",
            "currentPrice": 0,
            "currentPrice_old": 0,
            "change24h": "0",
            "volume_24h": "0",
            "symbol": $symbol,
            "name": $name
        }
    ' db.json > db.json.tmp && mv db.json.tmp db.json

    echo ""
    echo "    ✅ Coin '$name ($symbol)' has been added!"
  #  echo "    📑 ID: $id"
    echo ""
    sleep 1s
    START
}

DELcoin_interactive () {
    echo;
    echo -e "    ${CYAN}${BOLD}===> Delete Coin from List${NC}"

    # Show all available coins with their symbols
    # echo "    Available coins (Symbol):"
    coins=($(jq -r '.DATA.Coins | keys[]' db.json))

    for coin in "${coins[@]}"; do
        name=$(jq -r ".DATA.Coins.\"$coin\".name // \"$coin\"" db.json)
        symbol=$(jq -r ".DATA.Coins.\"$coin\".symbol // \"$coin\"" db.json)
        # printf "    %-8s  %-20s\n" "$symbol" "$name"
    done

    echo;
    read -p "    Enter Symbol (e.g., BTC, ETH): " input_symbol

    if [[ -z "$input_symbol" ]] || [[ "$input_symbol" == "0" ]]; then
        START
        return
    fi

    # Convert to uppercase
    input_symbol=$(echo "$input_symbol" | tr '[:lower:]' '[:upper:]')

    # Find coin by symbol
    coin=""
    for c in "${coins[@]}"; do
        symbol=$(jq -r ".DATA.Coins.\"$c\".symbol // \"$c\"" db.json | tr '[:lower:]' '[:upper:]')
        if [[ "$symbol" == "$input_symbol" ]]; then
            coin="$c"
            break
        fi
    done

    if [[ -z "$coin" ]]; then
        echo ""
        echo "    ❗ Symbol '$input_symbol' not found!"
#        echo "    Available symbols:"
#        for c in "${coins[@]}"; do
#            symbol=$(jq -r ".DATA.Coins.\"$c\".symbol // \"$c\"" db.json)
#            printf "    %s " "$symbol"
#        done
        sleep 2s
        DELcoin_interactive
        return
    fi

    # Get coin info
    name=$(jq -r ".DATA.Coins.\"$coin\".name // \"$coin\"" db.json)
    symbol=$(jq -r ".DATA.Coins.\"$coin\".symbol // \"$coin\"" db.json)

    echo ""
 #   echo "    🪙"
    echo ""
    echo -e "    Name: ${BOLD}$name${NC}"
    echo -e "    Symbol: ${BOLD}$symbol${NC}"
    echo -e "    ID: ${BOLD}$coin${NC}"
    echo ""

    # Confirmation prompt
    read -p "    Delete coin? (y/N): " confirm
    if [[ ! "$confirm" =~ ^[yY]$ ]]; then
        echo ""
        echo "    ⛔ Aborted!"
        sleep 1s
        START
        return
    fi

    # Delete coin
    jq --arg coin "$coin" '
        del(.DATA.Coins[$coin])
    ' db.json > db.json.tmp && mv db.json.tmp db.json

    echo ""
    echo "    ✅ Coin '$name ($symbol)' has been deleted!"
    sleep 1s

    START
}


UPDATEholding () {
    echo ""
    echo -e "    ${CYAN}${BOLD}===> Update Holdings${NC}"

    # Display all coins with symbol and current holding
   # echo ""
   # echo "    Available coins (Symbol):"

    coins=($(jq -r '.DATA.Coins | keys[]' db.json))


    echo ""
    read -p "    Enter Symbol (e.g., BTC, ETH): " input_symbol

    if [[ -z "$input_symbol" ]] || [[ "$input_symbol" == "0" ]]; then
        START
        return
    fi

    # Convert symbol to uppercase
    input_symbol=$(echo "$input_symbol" | tr '[:lower:]' '[:upper:]')

    # Find coin by symbol (case-insensitive)
    coin=""
    for c in "${coins[@]}"; do
        symbol=$(jq -r ".DATA.Coins.\"$c\".symbol // \"$c\"" db.json | tr '[:lower:]' '[:upper:]')
        if [[ "$symbol" == "$input_symbol" ]]; then
            coin="$c"
            break
        fi
    done

    if [[ -z "$coin" ]]; then
        echo "    ❗ Symbol '$input_symbol' not found!"
        echo "    Available symbols:"
        for c in "${coins[@]}"; do
            symbol=$(jq -r ".DATA.Coins.\"$c\".symbol // \"$c\"" db.json)
            printf "    %s " "$symbol"
        done
        echo ""
        sleep 2s
        UPDATEholding
        return
    fi

    current_price=$(jq -r ".DATA.Coins.\"$coin\".currentPrice" db.json)
    symbol=$(jq -r ".DATA.Coins.\"$coin\".symbol // \"$coin\"" db.json)
    name=$(jq -r ".DATA.Coins.\"$coin\".name // \"$coin\"" db.json)

    echo ""
    echo -e "    Coin: ${BOLD}$name ($symbol)${NC}"
    echo -e "    Current price:  ${BOLD}$current_price USD ${NC}"
    echo -e "    Current holding:  ${CYAN}${BOLD}$(jq -r ".DATA.Coins.\"$coin\".Holding" db.json)${NC} units"
    echo ""

    read -p "    New amount: " holding
    holding=$(echo "$holding" | sed 's/,/./g')

    if [[ -z "$holding" ]] || [[ "$holding" == "0" ]]; then
        START
        return
    elif ! [[ "$holding" =~ ^[0-9]+\.?[0-9]*$ ]]; then
        echo "    ❗ Not a valid number!"
        sleep 1s
        UPDATEholding
        return
    fi

    fiat_holding=$(echo "$holding * $current_price" | bc -l 2>/dev/null)
    if [[ -z "$fiat_holding" ]]; then
        fiat_holding=$(awk -v h="$holding" -v p="$current_price" 'BEGIN {printf "%.2f", h * p}')
    fi

    jq --arg coin "$coin" --arg holding "$holding" --arg fiat "$fiat_holding" '
        .DATA.Coins[$coin].Holding = $holding |
        .DATA.Coins[$coin].FIATholding = $fiat
    ' db.json > db.json.tmp && mv db.json.tmp db.json

    echo ""
    echo "    ✅ Holding for '$name ($symbol)' updated!"
    echo "    📊 $holding units at $current_price USD = $fiat_holding USD"
    echo ""
    sleep 1s
    START
}

SORTcoins () {
    echo ""
    echo -e "    ${CYAN}${BOLD}===> Sort Coins${NC}"
    echo ""
    echo "    Sort by:"
    echo ""
    echo "    1. Marketcap (descending)"
    echo "    2. Holding (descending)"
    echo "    3. 24h Change (descending)"
    echo "    4. Price (descending)"
    echo "    5. USD Value (descending)"
    echo "    6. Coin Name (alphabetical)"
    echo ""
    echo "    0. Back"
    echo ""
    read -p "    : " sort_choice

    case $sort_choice in
        1) sort_by="marketcap" ;;
        2) sort_by="holding" ;;
        3) sort_by="change24h" ;;
        4) sort_by="price" ;;
        5) sort_by="fiat" ;;
        6) sort_by="name" ;;
        *) START; return ;;
    esac

    # Save sorting to db.json
    jq --arg sort "$sort_by" '.DATA.sortBy = $sort' db.json > db.json.tmp && mv db.json.tmp db.json
    echo ""
    echo "    ✅ Sorting set to '$sort_by'!"
    sleep 1s
    START
}


HISTORYtable () {
    local input_symbol="$1"

    # If no symbol was passed, show list and prompt
    if [[ -z "$input_symbol" ]]; then
        echo "    Available coins:"
        coins=($(jq -r '.DATA.Coins | keys[]' db.json))

        for coin in "${coins[@]}"; do
            name=$(jq -r ".DATA.Coins.\"$coin\".name // \"$coin\"" db.json)
            symbol=$(jq -r ".DATA.Coins.\"$coin\".symbol // \"$coin\"" db.json)
            printf "    %-8s  %-20s\n" "$symbol" "$name"
        done

        echo ""
        read -p "    Enter symbol (or 0 to go back): " input_symbol

        if [[ -z "$input_symbol" ]] || [[ "$input_symbol" == "0" ]]; then
            START
            return
        fi
    fi

    # Convert symbol to uppercase
    input_symbol=$(echo "$input_symbol" | tr '[:lower:]' '[:upper:]')

    # Find coin by symbol
    coins=($(jq -r '.DATA.Coins | keys[]' db.json))
    coin=""
    for c in "${coins[@]}"; do
        symbol=$(jq -r ".DATA.Coins.\"$c\".symbol // \"$c\"" db.json | tr '[:lower:]' '[:upper:]')
        if [[ "$symbol" == "$input_symbol" ]]; then
            coin="$c"
            break
        fi
    done

    if [[ -z "$coin" ]]; then
        echo ""
        echo "    ❗ Symbol '$input_symbol' not in Database!"
        sleep 2s
        START
        return
    fi

    name=$(jq -r ".DATA.Coins.\"$coin\".name // \"$coin\"" db.json)
    symbol=$(jq -r ".DATA.Coins.\"$coin\".symbol // \"$coin\"" db.json)
    echo "    ----------------------------------------------------------------------------------------"
    echo ""
    echo -e "    ${CYAN}📊 Historical data for ${BOLD}$name ($symbol)${NC}"
    echo ""
    echo "    🌀 Loading data from CoinGecko..."

    # API call for historical data (365 days)
    response=$(curl -s --request GET \
        --url "https://api.coingecko.com/api/v3/coins/$coin/market_chart?vs_currency=usd&days=365&interval=daily")

    # Check if response is valid
    if [[ -z "$response" ]] || [[ "$response" == "{}" ]] || [[ "$response" == "null" ]]; then
        echo "    🚨 Error loading data!"
        sleep 2s
        START
        return
    fi

    # Check if response contains prices
    if ! echo "$response" | jq -e '.prices' > /dev/null 2>&1; then
        echo "    🚨 No price data available!"
        sleep 2s
        START
        return
    fi

    # Extract all prices
    prices=$(echo "$response" | jq -r '.prices | map(.[1])' 2>/dev/null)
    if [[ -z "$prices" ]] || [[ "$prices" == "null" ]] || [[ "$prices" == "[]" ]]; then
        echo "    🚨 No price data available!"
        sleep 2s
        START
        return
    fi

    # Extract market caps
    market_caps=$(echo "$response" | jq -r '.market_caps | map(.[1])' 2>/dev/null)
    if [[ -z "$market_caps" ]] || [[ "$market_caps" == "null" ]] || [[ "$market_caps" == "[]" ]]; then
        echo "    ❗ No Market Cap data available"
        market_caps="[]"
    fi

    # Extract volumes
    volumes=$(echo "$response" | jq -r '.total_volumes | map(.[1])' 2>/dev/null)
    if [[ -z "$volumes" ]] || [[ "$volumes" == "null" ]] || [[ "$volumes" == "[]" ]]; then
        echo "    ❗ No Volume data available"
        volumes="[]"
    fi

    # Check price count
    price_count=$(echo "$prices" | jq 'length' 2>/dev/null || echo "0")
    if [[ "$price_count" -lt 2 ]]; then
        echo "    🚨 Too few data points ($price_count)"
        sleep 2s
        START
        return
    fi

    # Current price (last entry)
    price_now=$(echo "$prices" | jq '.[-1] // 0' 2>/dev/null)

    # Check if price_now is valid
    if [[ -z "$price_now" ]] || [[ "$price_now" == "null" ]] || [[ "$price_now" == "0" ]]; then
        echo "    ❌ No current price available!"
        sleep 2s
        START
        return
    fi

    echo "    ✅ Data loaded! ($price_count data points)"
    echo ""
    echo ""
    # Header
    printf "    ${BOLD}%-12s  %15s  %11s  %20s  %20s${NC}\n" \
        "Time" "Price" "Change" "Market Cap" "Volume"
    printf "    %s\n" "----------------------------------------------------------------------------------------"

    # Function to determine period color
    get_period_color() {
        local period_name="$1"
        local color=""
        if [[ "$period_name" == "01 Day" ]] || [[ "$period_name" == "03 Days" ]] || [[ "$period_name" == "07 Days" ]] || [[ "$period_name" == "14 Days" ]] || [[ "$period_name" == "21 Days" ]]; then
            color="$NC"  # White (default)
        elif [[ "$period_name" == "01 Month" ]] || [[ "$period_name" == "02 Months" ]] || [[ "$period_name" == "03 Months" ]]; then
            color="$GRAY3"  # Light gray
        else
            color="$GRAY2"  # Medium gray for months 4-12
        fi
        echo "$color"
    }

    # Function to calculate change and display
    calculate_change() {
        local index=$1
        local period_name=$2

        # Extract price
        local price_old=$(echo "$prices" | jq ".[$index] // 0" 2>/dev/null)

        if [[ -z "$price_old" ]] || [[ "$price_old" == "null" ]] || [[ "$price_old" == "0" ]]; then
            return
        fi

        # Market Cap for this point
        local cap_old="N/A"
        if [[ "$market_caps" != "[]" ]]; then
            cap_old=$(echo "$market_caps" | jq ".[$index] // 0" 2>/dev/null)
            if [[ -z "$cap_old" ]] || [[ "$cap_old" == "null" ]]; then
                cap_old="N/A"
            fi
        fi

        # Volume for this point
        local vol_old="N/A"
        if [[ "$volumes" != "[]" ]]; then
            vol_old=$(echo "$volumes" | jq ".[$index] // 0" 2>/dev/null)
            if [[ -z "$vol_old" ]] || [[ "$vol_old" == "null" ]]; then
                vol_old="N/A"
            fi
        fi

        # Calculate change
        local change=$(awk -v now="$price_now" -v old="$price_old" 'BEGIN {
            if (old != 0) {
                printf "%.2f", ((now - old) / old) * 100
            } else {
                printf "0"
            }
        }')

        if [[ -z "$change" ]] || [[ "$change" == "null" ]]; then
            return
        fi

        # Color for change
        local color="$GREEN"
        if [[ "$change" == -* ]] || (( $(echo "$change < 0" | bc -l 2>/dev/null) )); then
            color="$RED"
        fi

        # Row color based on period
        local row_color=$(get_period_color "$period_name")

        # Format Market Cap (in millions)
        local cap_display="N/A"
        if [[ "$cap_old" != "N/A" ]] && [[ "$cap_old" != "null" ]] && [[ "$cap_old" != "0" ]]; then
            cap_m=$(awk -v c="$cap_old" 'BEGIN {printf "%.2fM", c / 1000000}')
            cap_display="$cap_m"
        fi

        # Format Volume (in millions)
        local vol_display="N/A"
        if [[ "$vol_old" != "N/A" ]] && [[ "$vol_old" != "null" ]] && [[ "$vol_old" != "0" ]]; then
            vol_m=$(awk -v v="$vol_old" 'BEGIN {printf "%.2fM", v / 1000000}')
            vol_display="$vol_m"
        fi

        # Output with colors for all columns
        printf "    ${row_color}%-12s${NC}  ${row_color}%15.6f${NC}  ${color}%+10.2f%%${NC}  ${row_color}%20s${NC}  ${row_color}%20s${NC}\n" \
            "$period_name" "$price_old" "$change" "$cap_display" "$vol_display"
    }

    # Define time periods with leading zeros
    # 01 Day = yesterday (Index -2)
    if [[ "$price_count" -ge 2 ]]; then
        calculate_change -2 "01 Day"
    fi

    # 03 Days = 3 days ago (Index -4)
    if [[ "$price_count" -ge 4 ]]; then
        calculate_change -4 "03 Days"
    fi

    # 07 Days = 7 days ago (Index -8)
    if [[ "$price_count" -ge 8 ]]; then
        calculate_change -8 "07 Days"
    fi

    # 14 Days = 14 days ago (Index -15)
    if [[ "$price_count" -ge 15 ]]; then
        calculate_change -15 "14 Days"
    fi

    # 21 Days = 21 days ago (Index -22)
    if [[ "$price_count" -ge 22 ]]; then
        calculate_change -22 "21 Days"
    fi

    # Months (01 Month - 12 Months) with leading zeros
    for months in 1 2 3 4 5 6 7 8 9 10 11 12; do
        local days=$((months * 30))
        local index=$(( -days - 1 ))
        # Leading zero for months < 10
        local period_name=$(printf "%02d" "$months")
        if [[ $months -eq 1 ]]; then
            period_name="${period_name} Month"
        else
            period_name="${period_name} Months"
        fi

        if [[ "$price_count" -ge $((days + 2)) ]]; then
            calculate_change "$index" "$period_name"
        fi
    done

    echo ""
    echo -e "    📈 Current price: ${BOLD}$(printf "%.6f" "$price_now") USD${NC}"

    MENU
}



SHOWtable () {
    export LC_NUMERIC=en_US.UTF-8


    # Read sorting from db.json
    sort_by=$(jq -r '.DATA.sortBy // "marketcap"' db.json)

    # Define sort field
    case $sort_by in
        "marketcap") sort_field=".value.Marketcap // 0" ;;
        "holding") sort_field=".value.Holding // 0" ;;
        "change24h") sort_field=".value.change24h // 0" ;;
        "price") sort_field=".value.currentPrice // 0" ;;
        "fiat") sort_field=".value.FIATholding // 0" ;;
        "name") sort_field=".key" ;;
        *) sort_field=".value.Marketcap // 0" ;;
    esac

    # Sort direction (descending for all except Name)
    if [[ "$sort_by" == "name" ]]; then
        sort_order="sort_by(.key)"
    else
        sort_order="sort_by(- ($sort_field | tonumber))"
    fi

    # Header with truncated coin name column (17 characters)
    printf "    ${BOLD}%-17s  %-8s  %-12s %12s %8s  %22s  %16s  %24s  %8s  %11s${NC}\n"  \
            "Coin Name" "Symbol" "Price" "24h %" "LR %"  "Volumen " "Marketcap" "Holding" "PF%" "USD"
    printf "    %s\n" "----------------------------------------------------------------------------------------------------------------------------------------------------------"

    # Data with sorting and truncated names
    data=$(jq -r --arg sort "$sort_by" '
        .DATA.Coins | to_entries |
        # Apply sorting
        if $sort == "name" then
            sort_by(.key)
        elif $sort == "marketcap" then
            sort_by(- (.value.Marketcap // 0 | tonumber))
        elif $sort == "holding" then
            sort_by(- (.value.Holding // 0 | tonumber))
        elif $sort == "change24h" then
            sort_by(- (.value.change24h // 0 | tonumber))
        elif $sort == "price" then
            sort_by(- (.value.currentPrice // 0 | tonumber))
        elif $sort == "fiat" then
            sort_by(- (.value.FIATholding // 0 | tonumber))
        else
            sort_by(- (.value.Marketcap // 0 | tonumber))
        end |
        .[] |
        .key as $coin |
        .value as $v |
        $v.currentPrice as $price |
        $v.currentPrice_old as $price_old |
        $v.change24h as $change24h |
        $v.volume_24h as $volume |
        $v.Holding as $holding |
        $v.FIATholding as $fiat |
        $v.Marketcap as $marketcap |
        ($v.name // $coin) as $name_full |
        # Truncate name to 14 characters, add "..." if longer
        (if ($name_full | length) > 14 then ($name_full[:14] + "...") else $name_full end) as $name |
        ($v.symbol // $coin) as $symbol |
        (if $price_old != 0 then (($price - $price_old) / $price_old * 100) else 0 end) as $diff |
        (if $change24h >= 0 then "GREEN" else "RED" end) as $color_24h |
        (if $diff >= 0 then "GREEN" else "RED" end) as $color_diff |
        "\($name)|\($symbol)|\($coin)|\($price)|\($change24h)|\($diff)|\($volume)|\($holding)|\($fiat)|\($marketcap)|\($color_24h)|\($color_diff)"' db.json)

    # Calculate total value
    total_fiat=$(echo "$data" | awk -F'|' '{sum += $9} END {print sum}')

    # Display data
    echo "$data" | while IFS='|' read -r name symbol coin price change24h diff volume holding fiat marketcap color_24h color_diff; do
        # Assign color codes
        case $color_24h in
            GREEN) c24="$GREEN" ;;
            RED) c24="$RED" ;;
        esac
        case $color_diff in
            GREEN) cd="$GREEN" ;;
            RED) cd="$RED" ;;
        esac

        # Format values
        diff_rounded=$(printf "%.2f" "$diff" 2>/dev/null || echo "0.00")

        if [[ -z "$holding" || "$holding" == "null" ]]; then
            holding="0"
        fi
        if [[ -z "$fiat" || "$fiat" == "null" ]]; then
            fiat="0"
        fi
        if [[ -z "$marketcap" || "$marketcap" == "null" ]]; then
            marketcap="0"
        fi
        if [[ -z "$volume" || "$volume" == "null" ]]; then
            volume="0"
        fi

        fiat_rounded=$(printf "%.2f" "$fiat" 2>/dev/null || echo "0.00")

        # Marketcap with thousands separator
        marketcap_fmt=$(printf "%.0f" "$marketcap" 2>/dev/null | sed ':a;s/\B[0-9]\{3\}\>/,&/;ta' || echo "0")

        # Volume with thousands separator
        volume_fmt=$(printf "%.0f" "$volume" 2>/dev/null | sed ':a;s/\B[0-9]\{3\}\>/,&/;ta' || echo "0")

        # Calculate percentage share
        if [[ "$total_fiat" != "0" && "$total_fiat" != "0.00" ]]; then
            anteil=$(awk -v f="$fiat" -v t="$total_fiat" 'BEGIN {printf "%.1f", (f / t) * 100}')
        else
            anteil="0.0"
        fi

        # Format price - remove unnecessary zeros
        price_fmt=$(printf "%.6f" "$price" 2>/dev/null | sed -E 's/\.?0+$//')
        if [[ -z "$price_fmt" ]]; then
            price_fmt="$price"
        fi

        # Output with truncated name (%-17s for left-aligned 17-character output)
        printf "    ${BOLD}%-17s${NC}  ${BOLD}%-8s${NC}  ${BOLD}${GRAY3}%-12s${NC} ... ${c24}%+7.2f%%${NC} ${cd}%+7.2f%%${NC}   ...   ${GRAY3}%14s  %17s  ${NC} ...  ${GRAY2} %17s   %6s%%   ${BOLD}%10s${NC}\n" \
        "$name" "$symbol" "$price_fmt" "$change24h" "$diff_rounded" "$volume_fmt" "$marketcap_fmt" "$holding" "$anteil" "$fiat_rounded"
    done

    # Display total value
    total_fiat_rounded=$(printf "%.2f" "$total_fiat" 2>/dev/null || echo "0.00")
    printf "    %s\n" "----------------------------------------------------------------------------------------------------------------------------------------------------------"
    printf "    ${BOLD}%-17s  %-8s  %47s  %8s  %10s  %10s  %12s  %8s %19s %10s${NC}\n" \
            "" "" "" "" "" "" "" "" "$total_fiat_rounded"
}
START
