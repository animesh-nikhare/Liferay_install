#!/bin/bash

# ----------------------------------------
# LIFERAY LTS INSTALL + MYSQL SETUP SCRIPT
# ----------------------------------------

# --- CONFIGURATION ---
LIFERAY_VERSION="7.4.13.u70"
LIFERAY_ZIP="liferay-dxp-tomcat-${LIFERAY_VERSION}.zip"
LIFERAY_DIR="/c/liferay/liferay"
MYSQL_DB="liferay"
MYSQL_USER="liferay"
MYSQL_PASS="liferay"
JAVA_HOME_PATH="/c/Program Files/Java/jdk-21"
MYSQL_CONNECTOR_URL="https://dev.mysql.com/get/Downloads/Connector-J/mysql-connector-j-8.3.0.zip"
MYSQL_CONNECTOR_ZIP="mysql-connector-j.zip"

# --- STEP 0: Check Java ---
if ! java -version &>/dev/null; then
    echo "[ERROR] Java not found. Please install Java 21 and set JAVA_HOME."
    exit 1
fi
export JAVA_HOME="$JAVA_HOME_PATH"
export PATH=$JAVA_HOME/bin:$PATH

# --- STEP 1: Download Liferay ---
mkdir -p /c/liferay
cd /c/liferay
if [ ! -f "$LIFERAY_ZIP" ]; then
    echo "[INFO] Download Liferay ZIP manually and place in /c/liferay/"
    exit 1
fi
unzip -o "$LIFERAY_ZIP" -d /c/liferay
mv liferay-dxp-* liferay

# --- STEP 2: Check MySQL ---
if ! command -v mysql &>/dev/null; then
    echo "[ERROR] MySQL not found in PATH. Please install MySQL and add it to PATH."
    exit 1
fi

# --- STEP 3: Create MySQL database/user ---
echo "[INFO] Creating MySQL database..."
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS ${MYSQL_DB} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'localhost' IDENTIFIED BY '${MYSQL_PASS}';
GRANT ALL PRIVILEGES ON ${MYSQL_DB}.* TO '${MYSQL_USER}'@'localhost';
FLUSH PRIVILEGES;"

# --- STEP 4: Download MySQL Connector ---
cd /c/liferay
if [ ! -f "$MYSQL_CONNECTOR_ZIP" ]; then
    wget -O "$MYSQL_CONNECTOR_ZIP" "$MYSQL_CONNECTOR_URL"
fi
unzip -o "$MYSQL_CONNECTOR_ZIP" -d mysql-connector
cp mysql-connector/mysql-connector-j-8.3.0/mysql-connector-j-8.3.0.jar "$LIFERAY_DIR/tomcat/lib/ext/"

# --- STEP 5: Create portal-ext.properties ---
cat > "$LIFERAY_DIR/tomcat/webapps/ROOT/WEB-INF/classes/portal-ext.properties" <<EOL
jdbc.default.driverClassName=com.mysql.cj.jdbc.Driver
jdbc.default.url=jdbc:mysql://localhost:3306/${MYSQL_DB}?useUnicode=true&characterEncoding=UTF-8&useFastDateParsing=false
jdbc.default.username=${MYSQL_USER}
jdbc.default.password=${MYSQL_PASS}
EOL

# --- STEP 6: Start Liferay ---
cd "$LIFERAY_DIR/tomcat/bin"
./startup.sh

echo "[SUCCESS] Liferay installation initiated. Visit http://localhost:8080"
