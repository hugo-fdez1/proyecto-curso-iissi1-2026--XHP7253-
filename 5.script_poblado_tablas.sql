insert into equipos(participanteId, ligaId) values
    -- Liga 1
    (1,1),
    (2,1),
    (3,1),
    (4,1),
    (5,1),

    -- Liga 2
    (1,2),
    (3,2),
    (5,2);

insert into jugadores(nombre, valor, posicion, estadoFisico, foto) values
    ('Jugador 1', 1200000, 'POR', 'DISPONIBLE', null),
    ('Jugador 2', 3500000, 'POR', 'DISPONIBLE', null),
    ('Jugador 3', 850000, 'POR', 'SANCIONADO', null),
    ('Jugador 4', 950000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 5', 1450000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 6', 4200000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 7', 1100000, 'DEF', 'LESIONADO', null),
    ('Jugador 8', 2800000, 'DEF', 'SANCIONADO', null),
    ('Jugador 9', 750000, 'DEF', 'DISPONIBLE', null),
    ('Jugador 10', 1300000, 'MED', 'DISPONIBLE', null),
    ('Jugador 11', 900000, 'MED', 'DISPONIBLE', null),
    ('Jugador 12', 6500000, 'MED', 'DISPONIBLE', null),
    ('Jugador 13', 1400000, 'MED', 'LESIONADO', null),
    ('Jugador 14', 5100000, 'MED', 'DISPONIBLE', null),
    ('Jugador 15', 1150000, 'MED', 'SANCIONADO', null),
    ('Jugador 16', 1490000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 17', 800000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 18', 12000000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 19', 7800000, 'DEL', 'LESIONADO', null),
    ('Jugador 20', 1350000, 'DEL', 'SANCIONADO', null),
    ('Jugador 21', 4900000, 'DEL', 'DISPONIBLE', null),
    ('Jugador 22', 600000, 'DEF', 'DISPONIBLE', null);

insert into equipoJugador(equipoId, jugadorId) values
-- Liga 1 (Equipos 1 a 5)
    (1, 1), 
    (1, 4), 
    (1, 7), 
    (1, 10), 
    (1, 18),
    (2, 2), 
    (2, 5), 
    (2, 8), 
    (2, 12), 
    (2, 19),
    (3, 3), 
    (3, 6), 
    (3, 11), 
    (3, 13), 
    (3, 20),
    (4, 9), 
    (4, 14), 
    (4, 15), 
    (4, 16),
    (5, 17), 
    (5, 21), 
    (5, 22),

-- Liga 2 (Equipos 6 a 8)
    (6, 1), 
    (6, 6), 
    (6, 12), 
    (6, 18),
    (7, 2), 
    (7, 7), 
    (7, 13), 
    (7, 19),
    (8, 3), 
    (8, 8), 
    (8, 15), 
    (8, 20);

insert into jornadas(ligaId, numero, fechaInicio, fechaFin) values
    -- Jornadas de la Liga 1 (todas con la misma fecha)
    (1, 1, '2026-09-04', '2026-09-07'),
    (1, 2, '2026-09-04', '2026-09-07'),
    (1, 3, '2026-09-04', '2026-09-07'),

    -- Jornadas de la Liga 2 (otra fecha distinta, igual entre ellas)
    (2, 1, '2026-10-02', '2026-10-05'),
    (2, 2, '2026-10-02', '2026-10-05');