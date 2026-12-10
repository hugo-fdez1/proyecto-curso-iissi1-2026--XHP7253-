INSERT INTO usuarios (correo, nombre, contraseña) VALUES
    ('hugo.pelirrojo@fantasy.es', 'Hugo Fernández', 'Pelirrojo69'),
    ('miguel.sanchez@fantasy.es', 'Miguel Ángel Sánchez', 'PassMiguel26'),
    ('qbinvilcor@fantasy.es', 'Kevin Villarán', 'Kevinbetico67'),
    ('carlostafur.admin@fantasy.es', 'Carlos Administrador', 'AdminLiga2026');

INSERT INTO administradores (usuarioId) VALUES
    (3),
    (4);

INSERT INTO participantes (usuarioId, presupuesto) VALUES
    (1, 194500000.00),
    (2, 197700000.00);

INSERT INTO ligas (participanteId, nombre, codigo) VALUES
    (1, 'Liga Fantasy IISSI1', 'LIGA26A1');

INSERT INTO participanteLiga (participanteId, ligaId) VALUES
    (1, 1),
    (2, 1);


insert into equipos(participanteId, ligaId) values
    (1, 1),
    (2, 1);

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



INSERT INTO transacciones (equipoId, jugadorId, cantidad, fechaHora, estado) VALUES
    (1, 10, 5500000.00, '2026-09-01 18:15:00', 'ACEPTADA'),
    (1, 23, 1100000.00, '2026-09-03 12:30:00', 'PENDIENTE'),
    (2, 15, 2300000.00, '2026-09-01 19:00:00', 'ACEPTADA'),
    (2, 10, 5200000.00, '2026-09-01 18:10:00', 'RECHAZADA'),
    (2, 23, 1250000.00, '2026-09-03 14:00:00', 'PENDIENTE');

INSERT INTO partidos (jornadaId, equipo1Id, equipo2Id, fechaHora, estado) VALUES
    (1, 1, 2, '2026-09-05 21:00:00', 'FINALIZADO'),
    (2, 2, 1, '2026-09-12 18:30:00', 'FINALIZADO'),
    (3, 1, 2, '2026-09-20 20:00:00', 'PENDIENTE');

INSERT INTO puntuaciones (partidoId, jugadorId, puntos, goles, asistencias) VALUES
    -- Partido 1 (Jornada 1 - FINALIZADO)
    (1, 1, 6, 0, 0),
    (1, 2, 5, 0, 1),
    (1, 3, 7, 1, 0),
    (1, 5, 4, 0, 0),
    (1, 6, 8, 0, 1),
    (1, 8, 12, 1, 2),
    (1, 10, 16, 3, 1),
    (1, 11, 10, 2, 0),
    (1, 12, 3, 0, 0),
    (1, 13, 6, 0, 0),
    (1, 15, 5, 0, 0),
    (1, 16, 7, 0, 1),
    (1, 17, 11, 1, 2),
    (1, 19, 9, 1, 1),
    (1, 20, 6, 0, 1),
    (1, 21, 14, 2, 0),

    -- Partido 2 (Jornada 2 - FINALIZADO)
    (2, 1, 8, 0, 0),
    (2, 2, 6, 0, 0),
    (2, 3, 5, 0, 1),
    (2, 5, 7, 1, 0),
    (2, 6, 9, 0, 1),
    (2, 8, 13, 1, 2),
    (2, 10, 15, 2, 2),
    (2, 11, 9, 1, 1),
    (2, 12, 5, 0, 0),
    (2, 13, 6, 0, 0),
    (2, 15, 4, 0, 0),
    (2, 16, 8, 0, 0),
    (2, 17, 10, 0, 2),
    (2, 19, 12, 1, 2),
    (2, 20, 5, 0, 0),
    (2, 21, 15, 2, 1);
