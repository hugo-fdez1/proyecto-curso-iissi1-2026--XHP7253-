insert into equipos(participanteId, ligaId) values
    (1, 1),
    (2, 1);

-- 1. Jugadores (25 jugadores: 22 repartidos en los 2 equipos + 3 libres para transacciones)
insert into jugadores(nombre, valor, posicion, estadoFisico, foto) values

    ('Jugador 1', 1200000, 'POR', 'DISPONIBLE', null),
    ('Jugador 2', 950000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 3', 1450000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 4', 1100000, 'DEF', 'LESIONADO', null),
    ('Jugador 5', 2100000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 6', 1300000, 'MED', 'DISPONIBLE', null),
    ('Jugador 7', 1400000, 'MED', 'LESIONADO', null),
    ('Jugador 8', 3200000, 'MED', 'DISPONIBLE', null),
    ('Jugador 9', 1800000, 'MED', 'SANCIONADO', null),
    ('Jugador 10', 12000000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 11', 4500000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 12', 3500000, 'POR', 'DISPONIBLE', null),
    ('Jugador 13', 4200000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 14', 2800000, 'DEF', 'SANCIONADO', null),
    ('Jugador 15', 1600000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 16', 900000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 17', 6500000, 'MED', 'DISPONIBLE', null),
    ('Jugador 18', 1150000, 'MED', 'SANCIONADO', null),
    ('Jugador 19', 5100000, 'MED', 'DISPONIBLE', null),
    ('Jugador 20', 2400000, 'MED', 'DISPONIBLE', null),
    ('Jugador 21', 7800000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 22', 3900000, 'DEL', 'LESIONADO', null),

    -- 3 Jugadores libres extra para probar transacciones
    ('Jugador 23', 1000000, 'POR', 'DISPONIBLE', null),
    ('Jugador 24', 2000000, 'MED', 'DISPONIBLE', null),
    ('Jugador 25', 5000000, 'DEL', 'DISPONIBLE', null);


insert into equipoJugador(equipoId, jugadorId) values
    -- Equipo 1
    (1, 1),
    (1, 2),
    (1, 3),
    (1, 4),
    (1, 5),
    (1, 6),
    (1, 7),
    (1, 8),
    (1, 9),
    (1, 10),
    (1, 11),

    -- Equipo 2
    (2, 12),
    (2, 13),
    (2, 14),
    (2, 15),
    (2, 16),
    (2, 17),
    (2, 18),
    (2, 19),
    (2, 20),
    (2, 21),
    (2, 22);

insert into jornadas(ligaId, numero, fechaInicio, fechaFin) values
    (1, 1, '2026-09-04', '2026-09-08'),
    (1, 2, '2026-09-11', '2026-09-14'),
    (1, 3, '2026-09-19', '2026-09-22');