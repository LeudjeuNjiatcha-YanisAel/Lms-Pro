#!/bin/sh
set -eu

php <<'PHP'
<?php
$host = getenv('DB_HOST') ?: 'localhost';
$database = getenv('DB_NAME') ?: 'lms_db';
$user = getenv('DB_USER') ?: 'postgres';
$password = getenv('DB_PASS') ?: '';
$port = getenv('DB_PORT') ?: '5432';

$pdo = new PDO(
    "pgsql:host=$host;port=$port;dbname=$database",
    $user,
    $password,
    [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
);

$schema = file_get_contents('/var/www/html/sql/schema_postgres.sql');
if ($schema === false) {
    throw new RuntimeException('Unable to read PostgreSQL schema');
}

$pdo->exec($schema);
PHP

exec apache2-foreground
