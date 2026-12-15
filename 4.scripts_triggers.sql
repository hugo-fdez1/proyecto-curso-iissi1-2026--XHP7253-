-- R.N.01. Compraventa limitada
delimiter //
create or replace trigger compraventaLimitada
before insert on transacciones for each row
begin
    declare ct decimal(11,2);
    declare v decimal(11,2);

    set ct = new.cantidad;

    select jugadores.valor into v
    from jugadores
    where jugadores.id = new.jugadorId;

    if(ct <= (v*0.5) or ct >= (v*1.5)) then
        signal sqlstate '45001' set message_text=
        'La cantidad no puede ser menor al 50% ni mayor al 150% del valor del jugador.';
    end if;
end //
delimiter ;

/*
INSERT INTO transacciones (equipoId, jugadorId, cantidad, fechaHora, estado)
VALUES (1, 23, 500000.00, NOW(), 'PENDIENTE');

INSERT INTO transacciones (equipoId, jugadorId, cantidad, fechaHora, estado)
VALUES (1, 23, 1500000.00, NOW(), 'PENDIENTE');
*/

-- R.N.02. Compra según el valor del equipo--
delimiter //
create or replace trigger compraSegunValor
before insert on equipoJugador
for each row
begin 
    declare valorJugador decimal(11,2);
    declare valorEquipo decimal(13,2);
    set valorEquipo = (select IFNULL(SUM(jugadores.valor),0) 
                        from equipoJugador
                        join jugadores on jugadores.id=equipoJugador.jugadorId
                        where equipoJugador.equipoId=new.equipoId);
    set valorJugador = (select jugadores.valor
                        from jugadores
                        where jugadores.id=new.jugadorId);
    if (valorJugador>=valorEquipo*0.6 and valorequipo>0) then
        signal sqlstate '45003' set message_text=
        "Un participante no puede comprar a un jugador cuyo valor de mercado suponga un 60% del valor total de su equipo";
    end if;
end //
delimiter ;

/*
INSERT INTO jugadores (id, nombre, valor, posicion, estadoFisico, foto)
VALUES (100, 'Jugador Estrella Prueba', 20000000.00, 'DEL', 'DISPONIBLE', NULL);

INSERT INTO equipoJugador (equipoId, jugadorId)
VALUES (1, 100);
*/

-- R.N.03. Límite de ligas
delimiter //
create or replace trigger limiteLigas
before insert on participanteLiga for each row
begin
    declare c int;
    select count(participanteLiga.participanteId) into c
    from participanteLiga
    where participanteLiga.participanteId = new.participanteId ;

    if (c >= 5) then
        signal sqlstate '45003' set message_text=
        'Un mismo participante no puede estar en más de 5 ligas a la vez.';
    end if;
end //
delimiter ;

/*
INSERT INTO ligas (id, participanteId, nombre, codigo) VALUES
    (101, 1, 'Liga Prueba 2', 'PRUEBA02'),
    (102, 1, 'Liga Prueba 3', 'PRUEBA03'),
    (103, 1, 'Liga Prueba 4', 'PRUEBA04'),
    (104, 1, 'Liga Prueba 5', 'PRUEBA05'),
    (105, 1, 'Liga Prueba 6', 'PRUEBA06');

INSERT INTO participanteLiga (participanteId, ligaId) VALUES
    (1, 101),
    (1, 102),
    (1, 103),
    (1, 104);

INSERT INTO participanteLiga (participanteId, ligaId)
VALUES (1, 105);

*/

-- R.N.04. Jugador compartido--
delimiter //
create or replace trigger jugadorCompartido
before insert on equipoJugador
for each row
begin
    declare n INT;
    set n = (Select COUNT(*)
            from equipoJugador
            join equipos on equipoJugador.equipoId=equipos.id
            where equipoJugador.jugadorId=new.jugadorId and (
                select equipos.ligaId from equipos where equipos.id = new.equipoId
            )=equipos.ligaId);
    if (n>=1) then
        signal sqlstate '45004' set message_text=
        'Un jugador no puede estar en dos o más equipos a la vez en una misma liga';
    end if;
end //
delimiter ;

/*
-- Falla con 45004
INSERT INTO equipoJugador (equipoId, jugadorId)
VALUES (2, 1);
*/


-- R.N.05. Límite de plantilla--
delimiter //
create or replace trigger limiteDePlantilla
before insert on equipoJugador
for each row 
begin
    declare n INT;
    set n = (Select count(distinct equipoJugador.jugadorId)
            from equipoJugador
            where equipoJugador.equipoId=new.equipoId
            );
    if (n+1>22) then
        signal sqlstate '45005' set message_text=
        'Un equipo no puede tener más de 22 jugadores';
    end if;
end //
delimiter ;

/*
INSERT INTO jugadores (id, nombre, valor, posicion, estadoFisico, foto) VALUES
    (101, 'Relleno 1', 1000000.00, 'DEF', 'DISPONIBLE', NULL),
    (102, 'Relleno 2', 1000000.00, 'DEF', 'DISPONIBLE', NULL),
    (103, 'Relleno 3', 1000000.00, 'DEF', 'DISPONIBLE', NULL),
    (104, 'Relleno 4', 1000000.00, 'MED', 'DISPONIBLE', NULL),
    (105, 'Relleno 5', 1000000.00, 'MED', 'DISPONIBLE', NULL),
    (106, 'Relleno 6', 1000000.00, 'MED', 'DISPONIBLE', NULL),
    (107, 'Relleno 7', 1000000.00, 'DEL', 'DISPONIBLE', NULL),
    (108, 'Relleno 8', 1000000.00, 'DEL', 'DISPONIBLE', NULL),
    (109, 'Relleno 9', 1000000.00, 'POR', 'DISPONIBLE', NULL),
    (110, 'Relleno 10', 1000000.00, 'DEF', 'DISPONIBLE', NULL),
    (111, 'Relleno 11', 1000000.00, 'MED', 'DISPONIBLE', NULL),
    (112, 'Relleno 12', 1000000.00, 'DEL', 'DISPONIBLE', NULL);

INSERT INTO equipoJugador (equipoId, jugadorId) VALUES
    (1, 101), (1, 102), (1, 103), (1, 104),
    (1, 105), (1, 106), (1, 107), (1, 108),
    (1, 109), (1, 110), (1, 111);

INSERT INTO equipoJugador (equipoId, jugadorId)
VALUES (1, 112);
*/

-- R.N.06. Un partido por jornada
delimiter //
create or replace trigger unPartidoPorJornada
before insert on partidos
for each row
begin
    declare n int;

    select count(partidos.id) into n
    from partidos
    where partidos.jornadaId = new.jornadaId
      and (partidos.equipo1Id = new.equipo1Id
           or partidos.equipo2Id = new.equipo1Id
           or partidos.equipo1Id = new.equipo2Id
           or partidos.equipo2Id = new.equipo2Id);

    if (n >= 1) then
        signal sqlstate '45006' set message_text =
        'Un equipo de una liga no puede jugar más de un partido por jornada.';
    end if;
end //
delimiter ;

/*
INSERT INTO partidos (jornadaId, equipo1Id, equipo2Id, fechaHora, estado)
VALUES (3, 2, 1, '2026-09-21 20:00:00', 'PENDIENTE');
*/

-- R.N.07. Modificación de partido finalizado
delimiter //
create or replace trigger modPartidoFin
before update on partidos for each row
begin
    declare e varchar(30);

    select estado into e 
    from partidos
    where partidos.id = old.id;

    if (e = 'FINALIZADO') then
        signal sqlstate '45007' set message_text=
        'No se puede modificar un partido una vez haya finalizado.';
    end if;
end //
delimiter ;
/*
UPDATE partidos
SET estado = 'EN_JUEGO'
WHERE id = 1;
*/

/*
DELETE FROM equipoJugador WHERE jugadorId >= 100;
DELETE FROM participanteLiga WHERE ligaId >= 100;
DELETE FROM ligas WHERE id >= 100;
DELETE FROM jugadores WHERE id >= 100;
*/
