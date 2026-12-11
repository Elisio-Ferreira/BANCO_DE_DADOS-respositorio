CREATE TABLE convenios (
    id   SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE pacientes (
    id          SERIAL PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    convenio_id INTEGER REFERENCES convenios(id)  -- NULL = particular
);

CREATE TABLE terapeutas (
    id   SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL
);

CREATE TABLE salas (
    id   SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL
);

CREATE TABLE sessoes (
    id              SERIAL PRIMARY KEY,
    paciente_id     INTEGER NOT NULL REFERENCES pacientes(id),
    terapeuta_id    INTEGER NOT NULL REFERENCES terapeutas(id),
    sala_id         INTEGER NOT NULL REFERENCES salas(id),
    data_hora       TIMESTAMP NOT NULL,
    duracao_minutos INTEGER NOT NULL DEFAULT 50,
    status          VARCHAR(20) NOT NULL DEFAULT 'agendada',
    valor           NUMERIC(10,2)
);

CREATE TABLE prontuarios (
    id        SERIAL PRIMARY KEY,
    sessao_id INTEGER NOT NULL REFERENCES sessoes(id),
    anotacoes TEXT
);

INSERT INTO convenios (nome) VALUES ('Unimed'), ('Bradesco Saúde');

INSERT INTO pacientes (nome, convenio_id) VALUES
    ('Ana',   1),
    ('Bruno', NULL),
    ('Carla', 2);

INSERT INTO terapeutas (nome) VALUES ('Dr. Lucas'), ('Dra. Marina');
INSERT INTO salas (nome) VALUES ('Sala 1'), ('Sala 2');

INSERT INTO sessoes (paciente_id, terapeuta_id, sala_id, data_hora, status, valor) VALUES
    (1, 1, 1, '2026-11-01 09:00', 'realizada', 150),
    (2, 1, 1, '2026-12-20 10:00', 'agendada',  150),
    (3, 2, 2, '2026-11-02 14:00', 'falta',     150),
    (1, 2, 2, '2026-11-03 15:00', 'cancelada', 150);

INSERT INTO prontuarios (sessao_id, anotacoes) VALUES (1, 'Primeira sessão.');