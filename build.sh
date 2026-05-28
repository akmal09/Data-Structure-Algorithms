#!/bin/bash

# ═══════════════════════════════════════════════════════════
#  CONFIGURATION
# ═══════════════════════════════════════════════════════════

WAR_NAME="web-app"
PROJECT_DIR="$(dirname "$0")/web-app"
SRC_DIR="$PROJECT_DIR/src"
LIB_DIR="$PROJECT_DIR/lib"
OUT_DIR="$PROJECT_DIR/out/classes"
WAR_BUILD_DIR="$PROJECT_DIR/war-build"
WEB_XML="$PROJECT_DIR/web/WEB-INF/web.xml"

# Use CATALINA_HOME env var if set, otherwise use default path
if [ -z "$CATALINA_HOME" ]; then
    TOMCAT_HOME="/opt/tomcat9"
else
    TOMCAT_HOME="$CATALINA_HOME"
fi

echo ""
echo "═══════════════════════════════════════════════════════════"
echo " BUILD CONFIG"
echo "═══════════════════════════════════════════════════════════"
echo " WAR Name    : $WAR_NAME.war"
echo " Project Dir : $PROJECT_DIR"
echo " Tomcat Home : $TOMCAT_HOME"
echo "═══════════════════════════════════════════════════════════"
echo ""

# ═══════════════════════════════════════════════════════════
#  STEP 1 — CLEAN previous build
# ═══════════════════════════════════════════════════════════
echo "[1/6] Cleaning previous build..."

rm -rf "$OUT_DIR"
rm -rf "$WAR_BUILD_DIR"
rm -f  "$PROJECT_DIR/$WAR_NAME.war"

echo "      Done."

# ═══════════════════════════════════════════════════════════
#  STEP 2 — COMPILE Java source files
# ═══════════════════════════════════════════════════════════
echo "[2/6] Compiling Java source files..."

mkdir -p "$OUT_DIR"

# Collect all .java files
find "$SRC_DIR" -name "*.java" > "$PROJECT_DIR/sources.txt"

javac -cp "$LIB_DIR/servlet-api.jar:$LIB_DIR/gson-2.10.1.jar" \
      -d "$OUT_DIR" \
      @"$PROJECT_DIR/sources.txt"

if [ $? -ne 0 ]; then
    echo ""
    echo "[ERROR] Compilation failed. Fix the errors above and try again."
    rm -f "$PROJECT_DIR/sources.txt"
    exit 1
fi

rm -f "$PROJECT_DIR/sources.txt"
echo "      Done."

# ═══════════════════════════════════════════════════════════
#  STEP 3 — ASSEMBLE WAR folder structure
# ═══════════════════════════════════════════════════════════
echo "[3/6] Assembling WAR folder structure..."

mkdir -p "$WAR_BUILD_DIR/WEB-INF/classes"
mkdir -p "$WAR_BUILD_DIR/WEB-INF/lib"

cp -r "$OUT_DIR/"* "$WAR_BUILD_DIR/WEB-INF/classes/"
cp "$WEB_XML"                    "$WAR_BUILD_DIR/WEB-INF/web.xml"
cp "$LIB_DIR/gson-2.10.1.jar"   "$WAR_BUILD_DIR/WEB-INF/lib/"

echo "      Done."

# ═══════════════════════════════════════════════════════════
#  STEP 4 — PACKAGE into WAR file
# ═══════════════════════════════════════════════════════════
echo "[4/6] Packaging into $WAR_NAME.war..."

cd "$WAR_BUILD_DIR"
jar cf "$PROJECT_DIR/$WAR_NAME.war" .
cd - > /dev/null

if [ $? -ne 0 ]; then
    echo ""
    echo "[ERROR] WAR packaging failed."
    exit 1
fi

echo "      Done."

# ═══════════════════════════════════════════════════════════
#  STEP 5 — DEPLOY to Tomcat
# ═══════════════════════════════════════════════════════════
echo "[5/6] Deploying to Tomcat..."

if [ ! -d "$TOMCAT_HOME/webapps" ]; then
    echo ""
    echo "[ERROR] Tomcat not found at: $TOMCAT_HOME"
    echo "        Update TOMCAT_HOME in this script or set CATALINA_HOME env variable."
    exit 1
fi

# Remove old deployment if exists
rm -f  "$TOMCAT_HOME/webapps/$WAR_NAME.war"
rm -rf "$TOMCAT_HOME/webapps/$WAR_NAME"

cp "$PROJECT_DIR/$WAR_NAME.war" "$TOMCAT_HOME/webapps/"

echo "      Done."

# ═══════════════════════════════════════════════════════════
#  STEP 6 — START Tomcat
# ═══════════════════════════════════════════════════════════
echo "[6/6] Starting Tomcat..."

# Stop Tomcat if already running
"$TOMCAT_HOME/bin/shutdown.sh" 2>/dev/null
sleep 3

"$TOMCAT_HOME/bin/startup.sh"

echo ""
echo "═══════════════════════════════════════════════════════════"
echo " BUILD SUCCESSFUL"
echo "═══════════════════════════════════════════════════════════"
echo " App running at:"
echo " http://localhost:8080/$WAR_NAME/api/todos"
echo " http://localhost:8080/$WAR_NAME/api/tags"
echo "═══════════════════════════════════════════════════════════"
echo ""