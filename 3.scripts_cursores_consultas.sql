-- R.F.09 Media de los puntos de un equipo por jornada --
select usuarios.nombre, jornadas.numero,IFNULL(AVG(puntuaciones.puntos),0) from usuarios
join participantes on participantes.usuarioId=usuarios.id
left join equipos on equipos.participanteId=participantes.id
left join equipoJugador on equipoJugador.equipoId=equipos.id
left join jugadores on jugadores.id=equipoJugador.jugadorId
left join ligas on equipos.ligaId=ligas.id
left join jornadas on jornadas.ligaId=ligas.id
left join partidos on partidos.jornadaId=jornadas.id
left join puntuaciones on puntuaciones.partidoId=partidos.id and puntuaciones.jugadorId=jugadores.id
group by usuarios.nombre,equipos.id, jornadas.id;

-- R.F.10. Consulta de los 5 jugadores más goleadores --
select jugadores.nombre,SUM(puntuaciones.goles) from jugadores
join puntuaciones on puntuaciones.jugadorId=jugadores.id
group by jugadores.id
order by sum(puntuaciones.goles) Desc
Limit 5
;

-- R.F.11. Consulta de la transacción más cara por equipo --
select u.nombre,j.nombre,t.cantidad from transacciones t
join equipos e on t.equipoId=e.id
join jugadores j on j.id = t.jugadorId
join participantes p on e.participanteId=p.id
join usuarios u on u.id = p.usuarioId
where t.cantidad = calcular_transaccion_mas_cara(e.id)
;

-- R.F.12. Consulta de los jugadores que más puntúan por equipo --
select usuarios.nombre, jugadores.nombre, SUM(puntuaciones.puntos) as puntosTotales
from jugadores
join puntuaciones on jugadores.id = puntuaciones.jugadorId
join equipoJugador on jugadores.id = equipoJugador.jugadorId
join equipos on equipoJugador.equipoId = equipos.id
join participantes on equipos.participanteId = participantes.id
join usuarios on participantes.usuarioId = usuarios.id
where equipos.ligaId = 1
group by equipos.id, usuarios.nombre, jugadores.id, jugadores.nombre
order by equipos.id Asc, puntosTotales Desc;

-- R.F.13. Consulta de los equipos más goleadores --
SELECT u.nombre, goles_totales_equipo(e.id) AS golesTotales
FROM equipos e
JOIN participantes p ON e.participanteId = p.id
JOIN usuarios u ON p.usuarioId = u.id
WHERE e.ligaId = 1
ORDER BY golesTotales DESC;

-- R.F.14. Consulta del valor total de la plantilla de cada equipo --
SELECT u.nombre, calcularValorPlantilla(e.id) AS valorTotal
FROM equipos e
JOIN participantes p ON e.participanteId = p.id
JOIN usuarios u ON p.usuarioId = u.id
WHERE e.ligaId = 1 and calcularValorPlantilla(e.id)>1000000
ORDER BY valorTotal DESC;


-- R.F.15. Consulta de los jugadores más baratos disponibles por posición --
select jugadores.nombre, jugadores.valor, jugadores.posicion, AVG(puntuaciones.puntos) as mediaPuntos
from jugadores
left join puntuaciones on jugadores.id = puntuaciones.jugadorId
where jugadores.estadoFisico = 'DISPONIBLE' 
  and jugadores.valor < 1500000
  and jugadores.id not in (select jugadorId from equipoJugador)
group by jugadores.id, jugadores.nombre, jugadores.valor, jugadores.posicion
order by jugadores.posicion, jugadores.valor asc;


-- R.F.16. Consulta del número de jugadores lesionados o sancionados por equipo --
select usuarios.nombre,equipos.id,calcular_bajas_equipo(equipos.id) as bajas
from usuarios
join participantes on participantes.usuarioId = usuarios.id
join equipos on equipos.participanteId=participantes.id
join ligas on ligas.id = equipos.ligaId
where ligas.id = 1 and calcular_bajas_equipo(equipos.id) >1;


-- R.F.17. Consulta del gasto total en transacciones aceptadas por participante --
select usuarios.nombre, gasto_total_transaccion_Acep_participante(participantes.id) as gastoTotal, count(transacciones.id) as totalTransacciones
from usuarios
join participantes on usuarios.id = participantes.usuarioId
join equipos on participantes.id = equipos.participanteId
join transacciones on transacciones.equipoId=equipos.id
where equipos.ligaId = 1 and 
gasto_total_transaccion_Acep_participante(participantes.id) > 5000000
and transacciones.estado='ACEPTADA'
group by usuarios.id
order by gastoTotal Desc;


-- R.F.18. Consulta de los jugadores más asistentes en partidos finalizados --
select jugadores.nombre, jugadores.posicion, SUM(puntuaciones.asistencias) as totalAsistencias
from jugadores
join puntuaciones on jugadores.id = puntuaciones.jugadorId
join partidos on puntuaciones.partidoId = partidos.id
where partidos.estado = 'FINALIZADO'
group by jugadores.id, jugadores.nombre, jugadores.posicion
having totalAsistencias >= 3
order by totalAsistencias Desc;
