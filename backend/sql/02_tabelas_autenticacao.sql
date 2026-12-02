-- FITCORE AV2: adiciona somente tabelas de sessao e recuperacao.
-- Execute APOS as 5 tabelas do fitcore_db ja estarem criadas.
-- Nao remove nem substitui dados existentes.
USE fitcore;

CREATE TABLE IF NOT EXISTS sessoes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expira_em DATETIME NOT NULL,
  revogado_em DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_sessoes_token (token_hash),
  KEY idx_sessoes_usuario (usuario_id),
  CONSTRAINT fk_sessoes_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuarios(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS recuperacoes_senha (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  usuario_id BIGINT UNSIGNED NOT NULL,
  codigo_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  reset_token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expira_em DATETIME NOT NULL,
  tentativas TINYINT UNSIGNED NOT NULL DEFAULT 0,
  verificado_em DATETIME NULL,
  utilizado_em DATETIME NULL,
  PRIMARY KEY (id),
  KEY idx_recuperacoes_usuario (usuario_id, criado_em),
  CONSTRAINT fk_recuperacoes_usuario FOREIGN KEY (usuario_id)
    REFERENCES usuarios(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

SHOW TABLES;
