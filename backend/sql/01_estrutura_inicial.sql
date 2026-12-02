-- ===========================================================
-- FITCORE - SCRIPT COMPLETO PARA BANCO JA EXISTENTE (AV2)
-- Estrutura baseada no projeto Flutter enviado.
-- Execute no MySQL Workbench, conectado ao MySQL Server.
-- Usa o banco fitcore_db ja existente.
-- Nao apaga tabelas nem dados existentes.
-- IMPORTANTE: selecione TODO o texto (Ctrl+A) ao executar.
-- ===========================================================

USE fitcore;

-- 1) Contas dos usuarios do FitCore.
-- IMPORTANTE: senha_hash recebe apenas hash produzido no Flask
-- (ex.: generate_password_hash do Werkzeug), nunca senha em texto puro.
CREATE TABLE IF NOT EXISTS usuarios (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome_completo VARCHAR(120) NOT NULL,
  email VARCHAR(191) NOT NULL,
  senha_hash VARCHAR(255) NOT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_usuarios_email (email)
) ENGINE=InnoDB;

-- 2) Treinos cadastrados por um usuario.
CREATE TABLE IF NOT EXISTS treinos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  nome VARCHAR(120) NOT NULL,
  descricao TEXT NULL,
  duracao_estimada_minutos SMALLINT UNSIGNED NULL,
  data_planejada DATE NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_treinos_usuario (usuario_id),
  CONSTRAINT fk_treinos_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- 3) Catalogo de exercicios padrao ou criados pelo usuario.
-- criado_por_usuario_id = NULL indica exercicio padrao do app.
CREATE TABLE IF NOT EXISTS exercicios (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  grupo_muscular VARCHAR(50) NOT NULL,
  descricao TEXT NULL,
  criado_por_usuario_id BIGINT UNSIGNED NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_exercicios_criador (criado_por_usuario_id),
  CONSTRAINT fk_exercicios_criador
    FOREIGN KEY (criado_por_usuario_id) REFERENCES usuarios(id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- 4) Associacao de exercicios aos treinos (relacao muitos-para-muitos).
-- Guarda os detalhes especificos de cada exercicio dentro do treino.
CREATE TABLE IF NOT EXISTS treino_exercicios (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  treino_id BIGINT UNSIGNED NOT NULL,
  exercicio_id BIGINT UNSIGNED NOT NULL,
  ordem SMALLINT UNSIGNED NOT NULL,
  series TINYINT UNSIGNED NOT NULL,
  repeticoes VARCHAR(30) NOT NULL,
  descanso_segundos SMALLINT UNSIGNED NOT NULL DEFAULT 60,
  carga_kg DECIMAL(6,2) NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_treino_exercicio (treino_id, exercicio_id),
  UNIQUE KEY uq_treino_ordem (treino_id, ordem),
  KEY idx_treino_exercicios_exercicio (exercicio_id),
  CONSTRAINT fk_treino_exercicios_treino
    FOREIGN KEY (treino_id) REFERENCES treinos(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_treino_exercicios_exercicio
    FOREIGN KEY (exercicio_id) REFERENCES exercicios(id)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5) Registro de cada treino concluido.
-- O nome do treino fica preservado mesmo se o treino for excluido.
CREATE TABLE IF NOT EXISTS historico_treinos (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  treino_id BIGINT UNSIGNED NULL,
  nome_treino VARCHAR(120) NOT NULL,
  concluido_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  duracao_real_minutos SMALLINT UNSIGNED NULL,
  observacoes TEXT NULL,
  PRIMARY KEY (id),
  KEY idx_historico_usuario_data (usuario_id, concluido_em),
  KEY idx_historico_treino (treino_id),
  CONSTRAINT fk_historico_usuario
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_historico_treino
    FOREIGN KEY (treino_id) REFERENCES treinos(id)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- Exercicios iniciais que combinam com as atividades exibidas no ZIP.
-- A condicao NOT EXISTS impede duplicar os exercicios se rodar de novo.
INSERT INTO exercicios (nome, grupo_muscular, descricao)
SELECT d.nome, d.grupo_muscular, d.descricao
FROM (
  SELECT 'Supino' AS nome, 'Peito' AS grupo_muscular, 'Exercicio de peito.' AS descricao
  UNION ALL SELECT 'Crucifixo', 'Peito', 'Exercicio de peito.'
  UNION ALL SELECT 'Tríceps na polia', 'Tríceps', 'Exercicio de triceps.'
  UNION ALL SELECT 'Puxada', 'Costas', 'Exercicio de costas.'
  UNION ALL SELECT 'Remada', 'Costas', 'Exercicio de costas.'
  UNION ALL SELECT 'Rosca direta', 'Bíceps', 'Exercicio de biceps.'
  UNION ALL SELECT 'Agachamento', 'Pernas', 'Exercicio de pernas.'
  UNION ALL SELECT 'Leg Press', 'Pernas', 'Exercicio de pernas.'
  UNION ALL SELECT 'Extensora', 'Pernas', 'Exercicio de pernas.'
  UNION ALL SELECT 'Elevação lateral', 'Ombros', 'Exercicio de ombros.'
  UNION ALL SELECT 'Prancha abdominal', 'Abdômen', 'Exercicio de abdomen.'
) AS d
WHERE NOT EXISTS (
  SELECT 1 FROM exercicios e
  WHERE e.nome = d.nome
    AND e.grupo_muscular = d.grupo_muscular
    AND e.criado_por_usuario_id IS NULL
);

-- Verificacoes iniciais para o Workbench.
SHOW TABLES;
SELECT id, nome, grupo_muscular FROM exercicios ORDER BY id;
