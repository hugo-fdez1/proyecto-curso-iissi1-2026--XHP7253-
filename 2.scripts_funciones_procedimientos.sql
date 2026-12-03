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