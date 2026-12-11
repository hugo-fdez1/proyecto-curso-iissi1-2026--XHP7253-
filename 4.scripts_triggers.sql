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
        'No se puede completar la compra de un jugador por un precio menor al 
        50% del valor del jugador ni se puede vender por un precio mayor al 150%.';
    end if;
end //
delimiter ;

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

-- R.N.04. Jugador compartido--
delimiter //
create or replace trigger jugadorCompartido
before insert on equipoJugador
for each row
begin
    declare n INT;
    set n = (Select Count(equipoJugador.id)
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
