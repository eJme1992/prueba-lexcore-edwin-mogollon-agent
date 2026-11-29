<?php
// Banco de prueba de la cola (agente testLaboral). Se ejecuta con tinker y QUEUE_CONNECTION=database.
// Encola dos jobs nuevos y uno con el formato anterior al deploy (sin la propiedad period).
use App\Jobs\GenerateMonthlyStatementJob;
use Illuminate\Support\Facades\DB;

GenerateMonthlyStatementJob::dispatch(3, '2026-11');   // nuevo, con periodo
GenerateMonthlyStatementJob::dispatch(1);              // nuevo, sin periodo

// Job "viejo": el codigo anterior solo tenia la propiedad promovida userId. Se arma su comando
// serializado tal como lo guardaba (sin period) y se encola con el mismo formato de payload.
// Nota: Laravel 13 no serializa propiedades con su valor por defecto (SerializesModels), asi que
// un job nuevo sin periodo produce este mismo formato.
GenerateMonthlyStatementJob::dispatch(3);
$row = DB::table('jobs')->orderByDesc('id')->first();
$payload = json_decode($row->payload, true);
$class = GenerateMonthlyStatementJob::class;
$userId = "\0{$class}\0userId";
$legacy = 'O:'.strlen($class).':"'.$class.'":1:{s:'.strlen($userId).':"'.$userId.'";i:3;}';
$payload['data']['command'] = $legacy;
DB::table('jobs')->where('id', $row->id)->update(['payload' => json_encode($payload)]);

echo 'job viejo: '.str_replace("\0", '\\0', $legacy)."\n";
echo 'jobs en cola: '.DB::table('jobs')->count()."\n";
