#!/bin/bash

# test-my-hw.bash
# Скрипт для автоматического тестирования домашнего задания

set -e

CONFIG_FILE="./config.conf"
TEMP_DIR="./java-temp"
SOURCES_FILE="./sources_list.txt"
JAVA_SOLUTIONS_DIR="java-solutions"
JAVA_PACKAGE_ROOT="info/kgeorgiy/ja"

# --- Проверка конфигурации ---
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Ошибка: конфигурационный файл $CONFIG_FILE не найден."
    exit 1
fi

source "$CONFIG_FILE"

if [ -z "$TEST_DIR" ] || [ -z "$MAIN_DIR" ] || \
   [ -z "$STUDENT_DIR" ] || [ -z "$HW_NAME" ] || \
   [ -z "$TEST_MODULE" ] || [ -z "$TEST_VARIANT" ] || [ -z "$TEST_CLASS" ]; then
    echo "Ошибка: не все необходимые переменные заданы в config.conf."
    exit 1
fi

# --- Обновление тестов ---
if [ ! -d "./$TEST_DIR" ]; then
    echo "Ошибка: директория с тестами './$TEST_DIR' не найдена."
    exit 1
fi

echo "Обновляем тесты..."
cd "$TEST_DIR"
git reset --hard
git clean -fd
git pull
cd ..

# --- Подготовка temp ---
rm -rf "$TEMP_DIR"
mkdir "$TEMP_DIR"

echo "Копируем artifacts и lib..."

if [ -d "./$TEST_DIR/artifacts" ]; then
    cp -r "./$TEST_DIR/artifacts/"* "$TEMP_DIR/" 2>/dev/null || true
fi

if [ -d "./$TEST_DIR/lib" ]; then
    cp -r "./$TEST_DIR/lib/"* "$TEMP_DIR/" 2>/dev/null || true
fi

# --- Компиляция решения ---

SOURCE_BASE="./$MAIN_DIR/$JAVA_SOLUTIONS_DIR/$JAVA_PACKAGE_ROOT/$STUDENT_DIR/$HW_NAME"

if [ ! -d "$SOURCE_BASE" ]; then
    echo "Ошибка: директория решения '$SOURCE_BASE' не найдена."
    exit 1
fi

echo "Компилируем решение из $SOURCE_BASE"

find "$SOURCE_BASE" -name "*.java" > "$SOURCES_FILE"

if [ ! -s "$SOURCES_FILE" ]; then
    echo "Ошибка: не найдено ни одного .java файла."
    rm -f "$SOURCES_FILE"
    exit 1
fi

javac -d "$TEMP_DIR" @"$SOURCES_FILE"

rm -f "$SOURCES_FILE"

echo "Компиляция завершена."

# --- Запуск тестов ---

echo "Запускаем тесты..."

cd "$TEMP_DIR"

java -cp . -p . -m "$TEST_MODULE" "$TEST_VARIANT" "$TEST_CLASS"

cd ..

echo "Тестирование завершено."
