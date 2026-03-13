-- ============================================
-- SCRIPT DE CRIAÇÃO DO BANCO DE DADOS QUIZ
--
-- Curso Análise e Desenvolvimento de Sistemas
-- Disciplina: Projeto de Banco de Dados
-- Semestre: 2025.2
-- Professor: Jayr Alencar Pereira
-- Estudante: Cicero Ivanildo Borges Alves
-- Polo: Várzea Alegre
-- ============================================

-- ==========================================================
-- ETAPA 2 - PROJETO FINAL
-- ==========================================================

-- -- Extensão para UUID (necessária apenas para usuarios)
-- CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- -- Tabela de Temas
-- CREATE TABLE temas (
--     id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     nome_tema VARCHAR(100) NOT NULL UNIQUE
-- );

-- -- Tabela de Usuários (ÚNICA com UUID)
-- CREATE TABLE usuarios (
--     id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
--     nome VARCHAR(150) NOT NULL,
--     email VARCHAR(255) NOT NULL UNIQUE,
--     matricula VARCHAR(50) NOT NULL UNIQUE,
--     senha_hash TEXT NOT NULL,
--     tipo_usuario VARCHAR(20) NOT NULL
--         CHECK (tipo_usuario IN ('PROFESSOR', 'ALUNO')),
--     criado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
-- );

-- -- Tabela de Perguntas
-- CREATE TABLE perguntas (
--     id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     enunciado TEXT NOT NULL,
--     nivel_dificuldade VARCHAR(10) NOT NULL
--         CHECK (nivel_dificuldade IN ('FÁCIL', 'MÉDIO', 'DIFÍCIL')),
--     id_tema INT NOT NULL,
--     CONSTRAINT fk_tema
--         FOREIGN KEY (id_tema) REFERENCES temas(id) ON DELETE CASCADE,
--     CONSTRAINT uq_enunciado_tema UNIQUE (enunciado, id_tema)
-- );

-- -- Tabela de Alternativas
-- CREATE TABLE alternativas (
--     id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     id_pergunta INT NOT NULL,
--     texto_alternativa TEXT NOT NULL,
--     eh_correta BOOLEAN NOT NULL DEFAULT FALSE,
--     CONSTRAINT fk_pergunta
--         FOREIGN KEY (id_pergunta) REFERENCES perguntas(id) ON DELETE CASCADE
-- );

-- -- Tabela de Quiz
-- CREATE TABLE quiz (
--     id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     titulo VARCHAR(200) NOT NULL,
--     tempo_limite INT,
--     max_tentativas INT DEFAULT 1,
--     id_professor UUID NOT NULL,
--     criado_em TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     CONSTRAINT fk_professor
--         FOREIGN KEY (id_professor) REFERENCES usuarios(id)
-- );

-- -- Tabela Associativa Quiz_Perguntas
-- CREATE TABLE quiz_perguntas (
--     id_quiz INT NOT NULL,
--     id_pergunta INT NOT NULL,
--     PRIMARY KEY (id_quiz, id_pergunta),
--     CONSTRAINT fk_quiz
--         FOREIGN KEY (id_quiz) REFERENCES quiz(id) ON DELETE CASCADE,
--     CONSTRAINT fk_pergunta_quiz
--         FOREIGN KEY (id_pergunta) REFERENCES perguntas(id) ON DELETE CASCADE
-- );

-- -- Tabela de Tentativas
-- CREATE TABLE tentativas (
--     id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     id_quiz INT NOT NULL,
--     id_aluno UUID NOT NULL,
--     data_inicio_tentativa TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
--     data_fim_tentativa TIMESTAMPTZ,
--     pontuacao_total DECIMAL(5,2) DEFAULT 0.0,
--     status VARCHAR(20) DEFAULT 'EM_ANDAMENTO'
--         CHECK (status IN ('EM_ANDAMENTO', 'CONCLUIDO', 'EXPIRADO')),
--     CONSTRAINT fk_quiz_tentativa
--         FOREIGN KEY (id_quiz) REFERENCES quiz(id),
--     CONSTRAINT fk_aluno_tentativa
--         FOREIGN KEY (id_aluno) REFERENCES usuarios(id)
-- );

-- -- Tabela de Respostas da Tentativa
-- CREATE TABLE respostas_tentativa (
--     id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
--     id_tentativa INT NOT NULL,
--     id_pergunta INT NOT NULL,
--     id_alternativa INT NOT NULL,
--     CONSTRAINT fk_tentativa_origem
--         FOREIGN KEY (id_tentativa) REFERENCES tentativas(id) ON DELETE CASCADE,
--     CONSTRAINT fk_pergunta_resp
--         FOREIGN KEY (id_pergunta) REFERENCES perguntas(id),
--     CONSTRAINT fk_alternativa_resp
--         FOREIGN KEY (id_alternativa) REFERENCES alternativas(id)
-- );




-- ==========================================================
-- ETAPA 3 - PROJETO FINAL
-- Carga de dados (INSERTs)
-- ==========================================================

-- -- Inserindo Temas
-- INSERT INTO temas (nome_tema) VALUES
-- ('Banco de Dados'),
-- ('Programação'),
-- ('Engenharia de Software');

-- -- Inserindo Usuários (Professores e Alunos)
-- INSERT INTO usuarios (nome, email, matricula, senha_hash, tipo_usuario) VALUES
-- ('Jayr Alencar', 'jayr.alencar@ufca.edu.br', '20260001', 'hash_prof_01', 'PROFESSOR'),
-- ('Walmara Daiana', 'walmara.daiana@ufca.edu.br', '20260002', 'hash_prof_02', 'PROFESSOR'),
-- ('Ivanildo Borges', 'cicero.ivanildo@aluno.ufca.edu.br', '20260003', 'hash_aluno_01', 'ALUNO'),
-- ('Ana Paula', 'ana.paula@aluno.ufca.edu.br', '20260004', 'hash_aluno_02', 'ALUNO'),
-- ('Pedro Gustavo', 'pedro.gustavo@aluno.ufca.edu.br', '20260005', 'hash_aluno_03', 'ALUNO');

-- -- Inserindo Perguntas
-- INSERT INTO perguntas (enunciado, nivel_dificuldade, id_tema) VALUES
-- ('O que é uma chave primária?', 'FÁCIL', 1),
-- ('Explique o conceito de JOIN em SQL.', 'MÉDIO', 1),
-- ('O que é encapsulamento?', 'FÁCIL', 2);

-- -- Inserindo Alternativas
-- INSERT INTO alternativas (id_pergunta, texto_alternativa, eh_correta) VALUES
-- (1, 'Identifica unicamente um registro', TRUE),
-- (1, 'Permite dados duplicados', FALSE),
-- (1, 'É opcional em uma tabela', FALSE),
-- (2, 'Relaciona dados entre tabelas', TRUE),
-- (2, 'Remove registros duplicados', FALSE),
-- (2, 'Cria tabelas automaticamente', FALSE),
-- (3, 'Ocultação de detalhes internos', TRUE),
-- (3, 'Herança múltipla', FALSE),
-- (3, 'Uso exclusivo de interfaces', FALSE);

-- -- Inserindo Quiz
-- INSERT INTO quiz (titulo, tempo_limite, max_tentativas, id_professor) VALUES
-- ('Quiz de BD', 30, 2, (SELECT id FROM usuarios WHERE matricula = '20260001')),
-- ('Quiz de Dev', 25, 1, (SELECT id FROM usuarios WHERE matricula = '20260001')),
-- ('Quiz Eng. Soft', 35, 3, (SELECT id FROM usuarios WHERE matricula = '20260002'));

-- -- Relacionando Quiz e Perguntas
-- INSERT INTO quiz_perguntas (id_quiz, id_pergunta) VALUES
-- (1, 1),
-- (1, 2),
-- (2, 3);

-- -- Inserindo Tentativas
-- INSERT INTO tentativas (id_quiz, id_aluno, status, pontuacao_total) VALUES
-- (1, (SELECT id FROM usuarios WHERE matricula = '20260003'), 'CONCLUIDO', 8.0),
-- (1, (SELECT id FROM usuarios WHERE matricula = '20260004'), 'EM_ANDAMENTO', 0.0),
-- (2, (SELECT id FROM usuarios WHERE matricula = '20260005'), 'CONCLUIDO', 7.5);


-- -- ===============================
-- -- Consultas (SELECT)
-- -- ===============================

-- -- Consulta 1: Listar perguntas com seus respectivos temas
-- SELECT 
--     p.id AS id_pergunta,
--     p.enunciado,
--     p.nivel_dificuldade,
--     t.nome_tema
-- FROM perguntas p
-- JOIN temas t ON p.id_tema = t.id;

-- -- Consulta 2: Listar quizzes e o nome do professor responsável
-- SELECT 
--     q.titulo AS quiz,
--     u.nome AS professor,
--     q.tempo_limite,
--     q.max_tentativas
-- FROM quiz q
-- JOIN usuarios u ON q.id_professor = u.id
-- WHERE u.tipo_usuario = 'PROFESSOR';

-- -- Consulta 3: Exibir tentativas concluídas com aluno e quiz
-- SELECT
--     u.nome AS aluno,
--     q.titulo AS quiz,
--     t.status,
--     t.pontuacao_total
-- FROM tentativas t
-- JOIN usuarios u ON t.id_aluno = u.id
-- JOIN quiz q ON t.id_quiz = q.id
-- WHERE t.status = 'CONCLUIDO';

-- -- Consulta 4: Listar quizzes e suas perguntas associadas
-- SELECT
--     q.titulo AS quiz,
--     p.enunciado AS pergunta
-- FROM quiz_perguntas qp
-- JOIN quiz q ON qp.id_quiz = q.id
-- JOIN perguntas p ON qp.id_pergunta = p.id
-- ORDER BY q.titulo;

-- -- Consulta 5: Listar alunos com ou sem tentativas (LEFT JOIN)
-- SELECT
--     u.nome AS aluno,
--     q.titulo AS quiz,
--     t.status
-- FROM usuarios u
-- LEFT JOIN tentativas t ON u.id = t.id_aluno
-- LEFT JOIN quiz q ON t.id_quiz = q.id
-- WHERE u.tipo_usuario = 'ALUNO'
-- ORDER BY u.nome;


-- ==========================================================
-- ETAPA 4 - PROJETO FINAL 
-- Aplicação de Constraints e Regras de Integridade
-- ==========================================================

-- CHECK CONSTRAINTS

-- -- Impedir tempo_limite menor ou igual a zero
-- ALTER TABLE quiz
-- ADD CONSTRAINT ck_quiz_tempo_limite
-- CHECK (tempo_limite > 0);

-- -- Impedir número máximo de tentativas menor que 1
-- ALTER TABLE quiz
-- ADD CONSTRAINT ck_quiz_max_tentativas
-- CHECK (max_tentativas >= 1);

-- -- Impedir pontuação negativa
-- ALTER TABLE tentativas
-- ADD CONSTRAINT ck_tentativas_pontuacao
-- CHECK (pontuacao_total >= 0);

-- -- Garantir que data_fim não seja anterior à data_inicio
-- ALTER TABLE tentativas
-- ADD CONSTRAINT ck_tentativas_datas
-- CHECK (
--     data_fim_tentativa IS NULL
--     OR data_fim_tentativa >= data_inicio_tentativa
-- );


-- -- UNIQUE CONSTRAINTS

-- -- Impedir alternativas duplicadas dentro da mesma pergunta
-- ALTER TABLE alternativas
-- ADD CONSTRAINT uq_alternativa_por_pergunta
-- UNIQUE (id_pergunta, texto_alternativa);


-- -- DEFAULT VALUES

-- -- Garantir valor padrão FALSE para alternativa correta
-- ALTER TABLE alternativas
-- ALTER COLUMN eh_correta SET DEFAULT FALSE;

-- -- Garantir status padrão como EM_ANDAMENTO
-- ALTER TABLE tentativas
-- ALTER COLUMN status SET DEFAULT 'EM_ANDAMENTO';


-- -- REGRAS ON DELETE / ON UPDATE

-- -- QUIZ -> PROFESSOR
-- -- Impede excluir professor com quiz cadastrado
-- ALTER TABLE quiz
-- DROP CONSTRAINT IF EXISTS fk_professor;

-- ALTER TABLE quiz
-- ADD CONSTRAINT fk_professor
-- FOREIGN KEY (id_professor)
-- REFERENCES usuarios(id)
-- ON DELETE RESTRICT;

-- -- TENTATIVAS -> QUIZ
-- -- Exclui tentativas automaticamente se quiz for removido
-- ALTER TABLE tentativas
-- DROP CONSTRAINT IF EXISTS fk_quiz_tentativa;

-- ALTER TABLE tentativas
-- ADD CONSTRAINT fk_quiz_tentativa
-- FOREIGN KEY (id_quiz)
-- REFERENCES quiz(id)
-- ON DELETE CASCADE;

-- -- TENTATIVAS -> ALUNO
-- -- Impede excluir aluno que já possui tentativas
-- ALTER TABLE tentativas
-- DROP CONSTRAINT IF EXISTS fk_aluno_tentativa;

-- ALTER TABLE tentativas
-- ADD CONSTRAINT fk_aluno_tentativa
-- FOREIGN KEY (id_aluno)
-- REFERENCES usuarios(id)
-- ON DELETE RESTRICT;

-- -- RESPOSTAS_TENTATIVA -> ALTERNATIVAS
-- -- Remove respostas automaticamente se alternativa for excluída
-- ALTER TABLE respostas_tentativa
-- DROP CONSTRAINT IF EXISTS fk_alternativa_resp;

-- ALTER TABLE respostas_tentativa
-- ADD CONSTRAINT fk_alternativa_resp
-- FOREIGN KEY (id_alternativa)
-- REFERENCES alternativas(id)
-- ON DELETE CASCADE;


-- ==========================================================
-- ETAPA 5 - PROJETO FINAL 
-- Views, Triggers e Procedures
-- ==========================================================

-- VIEW

-- -- facilita consulta detalhada de tentativas, unindo dados de alunos, quizzes e status
-- CREATE VIEW vw_tentativas_detalhadas AS
-- SELECT
-- 	t.id AS id_tentativa,
-- 	u.nome AS aluno,
-- 	q.titulo AS quiz,
-- 	t.status,
-- 	t.pontuacao_total,
-- 	t.data_inicio_tentativa,
-- 	t.data_fim_tentativa
-- FROM tentativas t
-- JOIN usuarios u ON u.id = t.id_aluno
-- JOIN quiz q ON q.id = t.id_quiz;

-- -- facilita consulta de desempenho por tema, agregando pontuação média dos alunos por tema
-- CREATE VIEW vw_desempenho_por_tema AS
-- SELECT
--     t.id AS id_tentativa,
--     u.nome AS aluno,
--     te.nome_tema,
--     t.pontuacao_total
-- FROM tentativas t
-- JOIN usuarios u ON u.id = t.id_aluno
-- JOIN quiz q ON q.id = t.id_quiz
-- JOIN quiz_perguntas qp ON qp.id_quiz = q.id
-- JOIN perguntas p ON p.id = qp.id_pergunta
-- JOIN temas te ON te.id = p.id_tema;


-- -- VIEW MATERIALIZADA

-- -- facilita consulta de resumo de desempenho por quiz, 
-- -- agregando total de tentativas, concluídas e média de pontuação.
-- -- OBS: para manter dados atualizados, é necessário executar 
-- -- REFRESH MATERIALIZED VIEW mv_resumo_desempenho_quiz após 
-- -- alterações relevantes nas tabelas de tentativas ou quiz.
-- CREATE MATERIALIZED VIEW mv_resumo_desempenho_quiz AS
-- SELECT
-- 	q.id AS id_quiz,
-- 	q.titulo,
-- 	COUNT(t.id) AS total_tentativas,
-- 	COUNT(*) FILTER (WHERE t.status = 'CONCLUIDO') AS tentativas_concluidas,
-- 	COALESCE(ROUND(AVG(t.pontuacao_total), 2), 0.00) AS media_pontuacao
-- FROM quiz q
-- LEFT JOIN tentativas t ON t.id_quiz = q.id
-- GROUP BY q.id, q.titulo;


-- -- TRIGGERS e FUNCTIONS

-- -- Trigger BEFORE
-- -- facilita o ajuste e validação de dados da tentativa antes
-- -- de inserir/atualizar (coerencia entre status e data_fim).
-- CREATE FUNCTION fn_tentativas_before_iu()
-- RETURNS TRIGGER
-- LANGUAGE plpgsql
-- AS $$
-- BEGIN
-- 	-- Se a tentativa estiver em andamento, data_fim deve permanecer nula.
-- 	IF NEW.status = 'EM_ANDAMENTO' THEN
-- 		NEW.data_fim_tentativa := NULL;
-- 	END IF;

-- 	-- Ao concluir/expirar sem data_fim informada, registra timestamp atual.
-- 	IF NEW.status IN ('CONCLUIDO', 'EXPIRADO') AND NEW.data_fim_tentativa IS NULL THEN
-- 		NEW.data_fim_tentativa := CURRENT_TIMESTAMP;
-- 	END IF;

-- 	-- Valida coerencia temporal.
-- 	IF NEW.data_fim_tentativa IS NOT NULL
-- 	   AND NEW.data_fim_tentativa < NEW.data_inicio_tentativa THEN
-- 		RAISE EXCEPTION 'data_fim_tentativa não pode ser anterior a data_inicio_tentativa';
-- 	END IF;

-- 	RETURN NEW;
-- END;
-- $$;

-- CREATE TRIGGER trg_tentativas_before_iu
-- BEFORE INSERT OR UPDATE ON tentativas
-- FOR EACH ROW
-- EXECUTE FUNCTION fn_tentativas_before_iu();


-- -- Trigger AFTER
-- -- facilita recalcular automaticamente a pontuacao total
-- -- da tentativa após inserir/alterar/remover resposta.
-- CREATE FUNCTION fn_recalcular_pontuacao_tentativa()
-- RETURNS TRIGGER
-- LANGUAGE plpgsql
-- AS $$
-- DECLARE
-- 	v_id_tentativa INT;
-- 	v_id_quiz INT;
-- 	v_total_perguntas INT;
-- 	v_total_acertos INT;
-- BEGIN
-- 	v_id_tentativa := COALESCE(NEW.id_tentativa, OLD.id_tentativa);

-- 	SELECT id_quiz
-- 	INTO v_id_quiz
-- 	FROM tentativas
-- 	WHERE id = v_id_tentativa;

-- 	IF v_id_quiz IS NULL THEN
-- 		RETURN NULL;
-- 	END IF;

-- 	SELECT COUNT(*)
-- 	INTO v_total_perguntas
-- 	FROM quiz_perguntas
-- 	WHERE id_quiz = v_id_quiz;

-- 	SELECT COUNT(DISTINCT CASE WHEN a.eh_correta THEN rt.id_pergunta END)
-- 	INTO v_total_acertos
-- 	FROM respostas_tentativa rt
-- 	JOIN alternativas a ON a.id = rt.id_alternativa
-- 	WHERE rt.id_tentativa = v_id_tentativa;

-- 	UPDATE tentativas
-- 	SET pontuacao_total = CASE
-- 		WHEN v_total_perguntas > 0
-- 			THEN ROUND((v_total_acertos::NUMERIC * 10.0) / v_total_perguntas, 2)
-- 		ELSE 0.00
-- 	END
-- 	WHERE id = v_id_tentativa;

-- 	RETURN NULL;
-- END;
-- $$;

-- CREATE TRIGGER trg_respostas_after_iud
-- AFTER INSERT OR UPDATE OR DELETE ON respostas_tentativa
-- FOR EACH ROW
-- EXECUTE FUNCTION fn_recalcular_pontuacao_tentativa();


-- -- PROCEDURE

-- -- facilita rotina administrativa para expirar tentativas
-- -- em andamento que ultrapassaram o tempo limite do quiz.
-- -- Execucao: CALL pr_expirar_tentativas();
-- CREATE PROCEDURE pr_expirar_tentativas()
-- LANGUAGE plpgsql
-- AS $$
-- BEGIN
-- 	UPDATE tentativas t
-- 	SET
-- 		status = 'EXPIRADO',
-- 		data_fim_tentativa = CURRENT_TIMESTAMP
-- 	FROM quiz q
-- 	WHERE q.id = t.id_quiz
-- 	  AND t.status = 'EM_ANDAMENTO'
-- 	  AND q.tempo_limite IS NOT NULL
-- 	  AND CURRENT_TIMESTAMP > t.data_inicio_tentativa + make_interval(mins => q.tempo_limite);
-- END;
-- $$;