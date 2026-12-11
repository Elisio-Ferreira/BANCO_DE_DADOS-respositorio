
-- 1° - QUESTAO --------------------------------------------------------------

CREATE OR REPLACE FUNCTION fn_impedir_cancelar_realizada()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.status = 'realizada' AND NEW.status = 'cancelada' THEN
        RAISE EXCEPTION
            'Não é possível cancelar a sessão %: ela já foi realizada', OLD.id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_impedir_cancelar_realizada
BEFORE UPDATE ON sessoes
FOR EACH ROW
EXECUTE FUNCTION fn_impedir_cancelar_realizada();



-- 2° QUESTAO ----------------------------------------------------------------

CREATE TABLE log_trocas_convenio (
    id                SERIAL PRIMARY KEY,
    paciente_id       INTEGER NOT NULL,
    convenio_anterior INTEGER,          -- NULL = particular
    convenio_novo     INTEGER,          -- NULL = particular
    data_troca        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION fn_log_troca_convenio()
RETURNS TRIGGER AS $$
BEGIN
    -- IS DISTINCT FROM TRATA NULL CORRETAMENTE
    IF OLD.convenio_id IS DISTINCT FROM NEW.convenio_id THEN
        INSERT INTO log_trocas_convenio
            (paciente_id, convenio_anterior, convenio_novo, data_troca)
        VALUES
            (NEW.id, OLD.convenio_id, NEW.convenio_id, CURRENT_TIMESTAMP);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_troca_convenio
AFTER UPDATE ON pacientes
FOR EACH ROW
EXECUTE FUNCTION fn_log_troca_convenio();


-- 3° QUESTAO ---------------------------------------------------------------

CREATE TABLE log_sessoes_deletadas (
    id            SERIAL PRIMARY KEY,
    sessao_id     INTEGER NOT NULL,
    paciente_id   INTEGER NOT NULL,
    terapeuta_id  INTEGER NOT NULL,
    data_hora     TIMESTAMP NOT NULL,
    valor         NUMERIC(10,2),
    status        VARCHAR(20),
    data_exclusao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION fn_log_sessao_deletada()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO log_sessoes_deletadas
        (sessao_id, paciente_id, terapeuta_id, data_hora, valor, status, data_exclusao)
    VALUES
        (OLD.id, OLD.paciente_id, OLD.terapeuta_id, OLD.data_hora, OLD.valor, OLD.status, CURRENT_TIMESTAMP);

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_sessao_deletada
AFTER DELETE ON sessoes
FOR EACH ROW
EXECUTE FUNCTION fn_log_sessao_deletada();