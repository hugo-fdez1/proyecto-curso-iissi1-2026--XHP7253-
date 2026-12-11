-- FUNCIONES


-- R.F.11--
delimiter //
create or replace Function calcular_transaccion_mas_cara(eId Int)
returns decimal(11,2)
begin 
    declare valor_máximo decimal(11,2);
    select max(t1.cantidad) into valor_máximo from transacciones t1
    where t1.equipoId=eId;
    return valor_máximo;
end //
delimiter ;

DELIMITER //

-- R.F.13--
delimiter //
create or replace function goles_totales_equipo(id_equipo int)
returns int
begin
    declare golesTotales int;

    select ifnull(sum(pu.goles), 0)
    into golesTotales
    from equipoJugador ej
    join puntuaciones pu on ej.jugadorId = pu.jugadorId
    where ej.equipoId = id_equipo;

    return golesTotales;
end //
delimiter ;

-- R.F.14--
DELIMITER // 
CREATE OR REPLACE FUNCTION calcularValorPlantilla(id_equipo INT) RETURNS DECIMAL(11,2)
BEGIN 
    RETURN (
        SELECT SUM(j.valor)
        FROM jugadores j
        JOIN equipoJugador ej ON j.id = ej.jugadorId
        WHERE ej.equipoId = id_equipo
    );
END //
DELIMITER ;

-- R.F.16--
delimiter //
create or replace Function calcular_bajas_equipo(id_equipo INT)
returns INT
begin
return (
    select COUNT(distinct jugadores.id) as calcular_bajas_equipo
    from jugadores
    join equipoJugador on equipoJugador.jugadorId=jugadores.id
    where equipoJugador.equipoId = id_equipo and (jugadores.estadoFisico='LESIONADO' or jugadores.estadoFisico='SANCIONADO')
);
end //
delimiter ;

-- R.F.17--
delimiter //
create or replace Function gasto_total_transaccion_Acep_participante(id_participante INT)
returns decimal(11,2) 
begin
return (
    select SUM(transacciones.cantidad) as gastoTotal
    from transacciones
    join equipos on transacciones.equipoId = equipos.id
    join participantes on equipos.participanteId = participantes.id
    where transacciones.estado = 'ACEPTADA' and 
    participantes.id = id_participante
);
end //
delimiter ;



-- PROCEDIMIENTOS


-- R.F.12--
delimiter //
create or replace procedure jugadores_mas_puntuacion_por_equipo(in idLiga INT)
begin
    select u.nombre, j.nombre, SUM(p.puntos) as ptosTotales
    from jugadores j
    join puntuaciones p on j.id = p.jugadorId
    join equipoJugador ej on j.id = ej.jugadorId
    join equipos e on ej.equipoId = e.id
    join participantes pa on e.participanteId = pa.id
    join usuarios u on pa.usuarioId = u.id
    where e.ligaId = idLiga
    group by e.id, u.nombre, j.id, j.nombre
    order by e.id asc, ptosTotales desc;
end //
delimiter ;

-- call jugadores_mas_puntuacion_por_equipo(1);

-- R.F.15--
delimiter //
create or replace procedure jugador_mas_barato_por_posicion()
begin
    select jugadores.nombre, jugadores.valor, jugadores.posicion, AVG(puntuaciones.puntos) as mediaPuntos
    from jugadores
    left join puntuaciones on jugadores.id = puntuaciones.jugadorId
    where jugadores.estadoFisico = 'DISPONIBLE' 
        and jugadores.valor < 1500000
        and jugadores.id not in (select jugadorId from equipoJugador)
    group by jugadores.id, jugadores.nombre, jugadores.valor, jugadores.posicion
    order by jugadores.posicion, jugadores.valor asc;
end //
delimiter ;

-- call jugador_mas_barato_por_posicion();

 delimiter //
create or replace procedure realizar_puja(id_equipo int, id_jugador int, cantidad_puja decimal(11,2))
begin
    declare num_jugadores int;
    declare valor_jugador decimal(11,2);

-- R.N.05: máximo 22 jugadores en plantilla
    select count(*) into num_jugadores
    from equipoJugador
    where equipoId = id_equipo;

    if num_jugadores >= 22 then
        signal sqlstate '45000'
            set message_text = 'Error (R.N.05): La plantilla ya tiene el máximo de 22 jugadores.';
    end if;


-- R.N.01: puja entre el 50% y el 150% del valor del jugador
    IF cantidad < (valorJugador * 0.50) OR cantidad > (valorJugador * 1.50) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error (R.N.01): La puja debe estar entre el 50% y el 150% del valor del jugador.';
    END IF;  

-- Procedimiento para añadir un jugador nuevo--
delimiter //
create or replace procedure anade_jugador(n VARCHAR(255), v Decimal(11,2), 
                                        p ENUM('DEL', 'MED', 'DEF', 'POR'),
                                        eF ENUM('LESIONADO', 'DISPONIBLE', 'DUDOSO', 'SANCIONADO'),
                                        f varchar(255))
begin
    insert into jugadores(nombre, valor, posicion, estadoFisico, foto)
    values (n,v,p,eF,f);
end //
delimiter ;

-- call anade_jugador('Jugador 26', 950000, 'DEF', 'DISPONIBLE', null);

-- Procedimiento para poner todas las puntuaciones asociadas a jugadores y equipos a cero en una liga--
delimiter //
create or replace procedure anular_puntuaciones(id_liga int)
begin 
    declare exit handler for sqlexception
    begin
        rollback;
        signal sqlstate '45000' set message_text = 'Error al igualar a cero las puntuaciones';
    end ;

    start transaction ;
        update puntuaciones 
        join equipoJugador on equipoJugador.jugadorId = puntuaciones.jugadorId
        join equipos on equipos.id = equipoJugador.equipoId
        set puntuaciones.puntos = 0, puntuaciones.goles = 0, puntuaciones.asistencias = 0
        where equipos.ligaid=id_liga;
    commit;
end //
delimiter ;

-- call anular_puntuaciones(1);
