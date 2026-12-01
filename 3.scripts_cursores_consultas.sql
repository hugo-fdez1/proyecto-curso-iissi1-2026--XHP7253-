--R.F.09--
select usuarios.nombre, jornadas.numero,IFNULL(AVG(puntuaciones.puntos),0) from usuarios
left join participantes on participantes.usuarioId=usuarios.id
left join equipos on equipos.participanteId=participantes.id
left join equipoJugador on equipoJugador.equipoId=equipos.id
left join jugadores on jugadores.id=equipoJugador.jugadorId
left join ligas on equipos.ligaId=ligas.id
left join jornadas on jornadas.ligaId=ligas.id
left join partidos on partidos.jornadaId=jornadas.id
left join puntuaciones on puntuaciones.partidoId=partidos.id and puntuaciones.jugadorId=jugadores.id
group by usuarios.nombre,equipos.id, jornadas.id;

--R.F.10--
select jugadores.nombre,SUM(puntuaciones.goles) from jugadores
join puntuaciones on puntuaciones.jugadorId=jugadores.id
group by jugadores.id
order by sum(puntuaciones.goles) Desc
Limit 5
;

--R.F.11--
select u.nombre,j.nombre,t.cantidad from transacciones t
join equipos e on t.equipoId=e.id
join jugadores j on j.id = t.jugadorId
join participantes p on e.participanteId=p.id
join usuarios u on u.id = p.usuarioId
where t.cantidad = (
    select Max(t1.cantidad) from transacciones t1
    where t1.equipoId=e.id
)
;


--R.F.12--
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


--R.F.13--
select usuarios.nombre, SUM(puntuaciones.goles) as golesTotales
from jugadores
join puntuaciones on jugadores.id = puntuaciones.jugadorId
join equipoJugador on jugadores.id = equipoJugador.jugadorId
join equipos on equipoJugador.equipoId = equipos.id
join participantes on equipos.participanteId = participantes.id
join usuarios on participantes.usuarioId = usuarios.id
where equipos.ligaId = 1
group by equipos.id, usuarios.nombre
order by golesTotales Desc;

--R.F.14--
select usuarios.nombre, SUM(jugadores.valor) as valorTotal
from jugadores
join equipoJugador on jugadores.id = equipoJugador.jugadorId
join equipos on equipoJugador.equipoId = equipos.id
join participantes on equipos.participanteId = participantes.id
join usuarios on participantes.usuarioId = usuarios.id
join ligas on equipos.ligaId = ligas.id
where ligas.id = 1
group by usuarios.id,usuarios.nombre
having valorTotal >= 1000000
order by valorTotal Desc;


--R.F.15--
select jugadores.nombre, jugadores.valor, jugadores.posicion, AVG(puntuaciones.puntos) as mediaPuntos
from jugadores
join puntuaciones on jugadores.id = puntuaciones.jugadorId
where jugadores.estadoFisico = 'DISPONIBLE' and jugadores.valor < 1500000
group by jugadores.id, jugadores.nombre
order by jugadores.posicion, jugadores.valor asc


--R.F.16--
select usuarios.nombre, equipos.id, COUNT(jugadores.id) as contador
from jugadores
join equipoJugador on jugadores.id = equipoJugador.jugadorId
join equipos on equipoJugador.equipoId = equipos.id
join participantes on equipos.participanteId = participantes.id
join usuarios on participantes.usuarioId = usuarios.id
join ligas on equipos.ligaId = ligas.id
where ligas.id = 1 and (jugadores.estadoFisico = 'SANCIONADO' or jugadores.estadoFisico = 'LESIONADO')
group by usuarios.id, usuarios.nombre, equipos.id
having contador >= 1;


--R.F.17--
select usuarios.nombre, SUM(transacciones.cantidad) as gastoTotal
from transacciones
join equipos on transacciones.equipoId = equipos.id
join participantes on equipos.participanteId = participantes.id
join usuarios on participantes.usuarioId = usuarios.id
where equipos.ligaId = 1 and transacciones.estado = 'ACEPTADA'
group by usuarios.id, usuarios.nombre
having gastoTotal > 2000000
order by gastoTotal Desc;


--R.F.18--
select jugadores.nombre, jugadores.posicion, SUM(puntuaciones.asistencias) as totalAsistencias
from jugadores
join puntuaciones on jugadores.id = puntuaciones.jugadorId
join partidos on puntuaciones.partidoId = partidos.id
where partidos.estado = 'FINALIZADO'
group by jugadores.id, jugadores.nombre, jugadores.posicion
having totalAsistencias >= 3
order by totalAsistencias Desc; 
