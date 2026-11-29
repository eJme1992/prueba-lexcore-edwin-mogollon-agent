<?php
// Banco de prueba funcional del front (agente testLaboral). No vive en el proyecto de la prueba:
// se monta en el contenedor y sirve tres cosas en el mismo origen, para que el badge use su URL relativa.
//   /api/*  -> la app Laravel real (public/index.php del proyecto)
//   /src/*  -> resources/js del proyecto, sin copiar (CoverageBadge.vue y constants/coverage.js reales)
//   /       -> index.html de este banco
$uri = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);

if (str_starts_with($uri, '/api/')) {
    $_SERVER['SCRIPT_FILENAME'] = '/app/public/index.php';
    $_SERVER['SCRIPT_NAME'] = '/index.php';
    chdir('/app/public');
    require '/app/public/index.php';
    return true;
}

if (str_starts_with($uri, '/src/')) {
    $file = realpath('/app/resources/js/'.substr($uri, 5));
    if ($file === false && is_file('/app/resources/js/'.substr($uri, 5).'.js')) {
        $file = realpath('/app/resources/js/'.substr($uri, 5).'.js');
    }
    if ($file === false || ! str_starts_with($file, '/app/resources/js/')) {
        http_response_code(404);
        return true;
    }
    header('Content-Type: text/plain; charset=utf-8');
    readfile($file);
    return true;
}

header('Content-Type: text/html; charset=utf-8');
readfile(__DIR__.'/index.html');
return true;
