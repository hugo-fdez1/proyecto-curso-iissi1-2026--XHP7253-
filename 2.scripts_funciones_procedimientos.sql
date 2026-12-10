--R.F.14--
delimiter // 
create or replace FUNCTION calcularValorPlantilla(id_equipo INT) returns DECIMAL(11,2)
begin 
return (
    select SUM(jugadores.valor) as valorTotal
    from jugadores
    join equipoJugador on jugadores.id = equipoJugador.jugadorId
    join equipos on equipoJugador.equipoId = equipos.id
    where equipos.id = id_equipo
    );
end //
delimiter ;

--R.F.11--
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


--R.F.13--
DELIMITER //    
DROP FUNCTION IF EXISTS fn_goles_totales_equipo //
CREATE FUNCTION fn_goles_totales_equipo(p_equipoId INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_golesTotales INT;

    SELECT IFNULL(SUM(pu.goles), 0)
    INTO v_golesTotales
    FROM equipoJugador ej
    JOIN puntuaciones pu ON ej.jugadorId = pu.jugadorId
    WHERE ej.equipoId = p_equipoId;

    RETURN v_golesTotales;
END //

DELIMITER ;

--R.F.16--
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

--PROCEDIMIENTOS--

--R.N.05: máximo 22 jugadores en plantilla
    SELECT COUNT(*) INTO v_numJugadores
    FROM equipoJugador
    WHERE equipoId = p_equipoId;

    IF v_numJugadores >= 22 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error (R.N.05): La plantilla ya tiene el máximo de 22 jugadores.';
    END IF;

--R.N.01: puja entre el 50% y el 150% del valor del jugador
    IF p_cantidad < (v_valorJugador * 0.50) OR p_cantidad > (v_valorJugador * 1.50) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error (R.N.01): La puja debe estar entre el 50% y el 150% del valor del jugador.';
    END IF;  


--Procedimiento para poner todas las puntuaciones asociadas a jugadores y equipos a cero en una liga--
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

call anular_puntuaciones(1);
