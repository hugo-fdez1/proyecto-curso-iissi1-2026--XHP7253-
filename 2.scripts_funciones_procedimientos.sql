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