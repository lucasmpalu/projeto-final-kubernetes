<?php

// Aquí hardcodeamos los datos de conexión a la DB
// En un entorno productivo, usar variables de entorno extraídas de un archivo .env o similar donde estan las herramientas de extracción
$servername = "mysql-service"; // nombre del servicio del DB en Kubernetes
$username = "admin";
$password = "adminpass";
$database = "hospital";

// Creando conexión


$link = new mysqli($servername, $username, $password, $database);

/* check connection */
if (mysqli_connect_errno()) {
    printf("Connect failed: %s\n", mysqli_connect_error());
    exit();
}

?>
