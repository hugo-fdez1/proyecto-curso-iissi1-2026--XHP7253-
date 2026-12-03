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