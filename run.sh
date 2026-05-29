#!/usr/bin/env bash
# CS432 Distributed Systems — Lab 3: Spark WordCount runner
# Usage:
#   Local test : ./run.sh local
#   HDFS run   : ./run.sh hdfs

set -e

JAR="target/wordcount-1.0.jar"

# JVM flags required for Spark on Java 17+
JVM_FLAGS=(
  --add-opens java.base/sun.nio.ch=ALL-UNNAMED
  --add-opens java.base/java.lang=ALL-UNNAMED
  --add-opens java.base/java.lang.invoke=ALL-UNNAMED
  --add-opens java.base/java.io=ALL-UNNAMED
  --add-opens java.base/java.net=ALL-UNNAMED
  --add-opens java.base/java.nio=ALL-UNNAMED
  --add-opens java.base/java.util=ALL-UNNAMED
  --add-opens java.base/java.util.concurrent=ALL-UNNAMED
  --add-opens java.base/java.util.concurrent.atomic=ALL-UNNAMED
  --add-opens java.base/sun.security.action=ALL-UNNAMED
)

MODE="${1:-local}"

if [ "$MODE" = "hdfs" ]; then
    # ---- HDFS mode (requires Hadoop running) --------------------------------
    INPUT_HDFS="hdfs://localhost:9000/input/input.txt"
    OUTPUT_HDFS="hdfs://localhost:9000/output/wordcount"

    echo "==> Uploading input.txt to HDFS..."
    hdfs dfs -mkdir -p /input
    hdfs dfs -rm -r -f /output/wordcount
    hdfs dfs -copyFromLocal input.txt "$INPUT_HDFS"

    echo "==> Running WordCount on HDFS..."
    java "${JVM_FLAGS[@]}" -jar "$JAR" "$INPUT_HDFS" "$OUTPUT_HDFS"

    echo "==> Copying results back from HDFS..."
    rm -rf output_hdfs
    hdfs dfs -copyToLocal "$OUTPUT_HDFS" output_hdfs

    echo "==> Results:"
    cat output_hdfs/part-*

else
    # ---- Local mode (no Hadoop needed) --------------------------------------
    echo "==> Running WordCount in local mode..."
    rm -rf output_local
    java "${JVM_FLAGS[@]}" -jar "$JAR" input.txt output_local

    echo "==> Results:"
    cat output_local/part-*
fi
