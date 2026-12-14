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

-- call jugadores_mas_puntuacion_por_equipo(1);

-- Procedimiento que añada a un participante a una liga al usar el código
delimiter //
CREATE OR REPLACE PROCEDURE unirse_liga(pId INT,cod VARCHAR(255))
BEGIN
	DECLARE lId INT;
	DECLARE exit handler FOR SQLEXCEPTION
	begin
		ROLLBACK;
		RESIGNAL;
	END;
	
	START TRANSACTION;
		if(CHAR_LENGTH(cod)<>8) then
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=
			'El código debe ser de 8 caracteres alfanuméricos.';
		END if;
	
		SET lId=(SELECT l.id FROM ligas l
		WHERE l.codigo=cod);
		
		if(lId IS NULL) then
			SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=
			'La liga no existe.';
		END if;
		
		INSERT INTO participanteliga(participanteId,ligaId)
		VALUES(pId,lId);
		
		INSERT INTO equipos(participanteId,ligaId)
		VALUES(pId,lId);
	COMMIT;
END //
delimiter ;

-- CALL unirse_liga(1,'12345678')

-- Procedimiento que acepte una puja y actualice los presupuestos, las plantillas, y rechache el resto de pujas --
delimiter //
CREATE OR REPLACE PROCEDURE aceptar_puja(idT INT)
BEGIN
	DECLARE eId INT;
	DECLARE jId INT;
	DECLARE cantidadT DECIMAL(11,2);
	DECLARE estadoT VARCHAR(255);
	DECLARE pId INT;
	DECLARE lId INT;
	DECLARE presupuestoC DECIMAL(11,2);
	
	DECLARE exit handler FOR SQLEXCEPTION
	begin
		ROLLBACK;
		RESIGNAL;
	END;
	
	START TRANSACTION;
	   SELECT t.equipoId, t.jugadorId, t.cantidad, t.estado, e.participanteId, e.ligaId, p.presupuesto
	      INTO eId, jId, cantidadT, estadoT, pId, lId, presupuestoC
	   	FROM transacciones t
	      JOIN equipos e ON t.equipoId = e.id
	      JOIN participantes p ON e.participanteId = p.id
	      WHERE t.id = idT;
	      
	   if(eId IS null) then
	   	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=
	   	'No existe la transacción';
		END if;
		
		if(estadoT<>'PENDIENTE') then
	   	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=
	   	'No se puede aceptar una transacción que no esté pendiente';
		END if;
		
		if(presupuestoC<cantidadT) then
	   	SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT=
	   	'El presupuesto es menor que la cantidad que se intenta pagar';
		END if;
		
		UPDATE transacciones 
		SET transacciones.estado='ACEPTADA'
		WHERE transacciones.id=idT;
		
		UPDATE transacciones 
        JOIN equipos ON equipos.id=transacciones.equipoId
        SET transacciones.estado = 'RECHAZADA'
        WHERE transacciones.jugadorId = jId AND equipos.ligaId = lId
   		AND transacciones.estado = 'PENDIENTE'AND transacciones.id <> idT;
   		
   	UPDATE participantes
        SET presupuesto = presupuesto - cantidadT
        WHERE id = pId;
      
      INSERT INTO equipoJugador (equipoId, jugadorId)
        VALUES (eId, jId);
		
	COMMIT;
END //
delimiter ;

-- Procedimiento que realice una puja dado el equipo involucrado, el jugador que se quiere fichar, y el dinero de la puja --
DELIMITER //
CREATE OR REPLACE PROCEDURE realizar_puja(
    id_equipo INT, 
    id_jugador INT, 
    cantidad_puja DECIMAL(11,2)
)
BEGIN
    INSERT INTO transacciones (equipoId, jugadorId, cantidad, fechaHora, estado)
    VALUES (id_equipo, id_jugador, cantidad_puja, NOW(), 'PENDIENTE');
END //
DELIMITER ;  

-- Procedimiento para añadir un jugador nuevo  --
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

-- Procedimiento para poner todas las puntuaciones asociadas a jugadores y equipos a cero en una liga  --
delimiter //
create or replace procedure anular_puntuaciones(id_liga int)
begin 
    declare exit handler for sqlexception
    begin
        ROLLBACK;
        RESIGNAL;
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
