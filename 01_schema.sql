-- TDAH Data | Projeto acadêmico de Banco de Dados
-- SGBD: MySQL 8.0+
-- AVISO: todos os registros da tabela paciente e tabelas clínicas relacionadas
-- são SIMULADOS. Não representam pessoas reais nem prontuários.
-- Dados epidemiológicos reais estão isolados em estudo_cientifico e resultado_estudo.

CREATE DATABASE IF NOT EXISTS tdah_data
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tdah_data;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS vw_resumo_pacientes;
DROP VIEW IF EXISTS vw_sintomas_frequentes;
DROP VIEW IF EXISTS vw_tratamentos_por_modalidade;
DROP TABLE IF EXISTS resultado_estudo;
DROP TABLE IF EXISTS estudo_cientifico;
DROP TABLE IF EXISTS acompanhamento;
DROP TABLE IF EXISTS tratamento;
DROP TABLE IF EXISTS modalidade_tratamento;
DROP TABLE IF EXISTS paciente_sintoma;
DROP TABLE IF EXISTS sintoma;
DROP TABLE IF EXISTS diagnostico;
DROP TABLE IF EXISTS profissional;
DROP TABLE IF EXISTS paciente;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE paciente (
    id_paciente INT AUTO_INCREMENT PRIMARY KEY,
    codigo_anonimo VARCHAR(20) NOT NULL UNIQUE,
    data_nascimento DATE NOT NULL,
    sexo ENUM('Feminino','Masculino','Outro','Não informado') NOT NULL,
    escolaridade VARCHAR(60),
    estado CHAR(2) NOT NULL,
    municipio VARCHAR(100) NOT NULL,
    origem_dado ENUM('SIMULADO') NOT NULL DEFAULT 'SIMULADO',
    data_cadastro DATE NOT NULL,
    CONSTRAINT chk_paciente_estado CHECK (CHAR_LENGTH(estado) = 2)
) ENGINE=InnoDB;

CREATE TABLE profissional (
    id_profissional INT AUTO_INCREMENT PRIMARY KEY,
    nome_ficticio VARCHAR(120) NOT NULL,
    especialidade ENUM('Psiquiatria','Neurologia','Psicologia','Pediatria','Terapia ocupacional') NOT NULL,
    registro_ficticio VARCHAR(30) NOT NULL UNIQUE,
    origem_dado ENUM('SIMULADO') NOT NULL DEFAULT 'SIMULADO'
) ENGINE=InnoDB;

CREATE TABLE diagnostico (
    id_diagnostico INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_profissional INT NOT NULL,
    data_diagnostico DATE NOT NULL,
    apresentacao ENUM('Predominantemente desatenta','Predominantemente hiperativa/impulsiva','Combinada','Não especificada') NOT NULL,
    criterio_referencia VARCHAR(40) DEFAULT 'DSM-5 (registro simulado)',
    observacao VARCHAR(255),
    CONSTRAINT fk_diag_paciente FOREIGN KEY (id_paciente) REFERENCES paciente(id_paciente),
    CONSTRAINT fk_diag_profissional FOREIGN KEY (id_profissional) REFERENCES profissional(id_profissional),
    INDEX idx_diagnostico_data (data_diagnostico),
    INDEX idx_diagnostico_apresentacao (apresentacao)
) ENGINE=InnoDB;

CREATE TABLE sintoma (
    id_sintoma INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    categoria ENUM('Desatenção','Hiperatividade/impulsividade') NOT NULL,
    descricao VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE paciente_sintoma (
    id_paciente INT NOT NULL,
    id_sintoma INT NOT NULL,
    intensidade ENUM('Leve','Moderada','Alta') NOT NULL,
    registrado_em DATE NOT NULL,
    PRIMARY KEY (id_paciente, id_sintoma),
    CONSTRAINT fk_ps_paciente FOREIGN KEY (id_paciente) REFERENCES paciente(id_paciente),
    CONSTRAINT fk_ps_sintoma FOREIGN KEY (id_sintoma) REFERENCES sintoma(id_sintoma)
) ENGINE=InnoDB;

CREATE TABLE modalidade_tratamento (
    id_modalidade INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE,
    categoria ENUM('Farmacológico','Psicossocial','Educacional','Multidisciplinar') NOT NULL,
    descricao VARCHAR(255)
) ENGINE=InnoDB;

CREATE TABLE tratamento (
    id_tratamento INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_modalidade INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NULL,
    status ENUM('Em andamento','Concluído','Interrompido') NOT NULL,
    observacao VARCHAR(255),
    CONSTRAINT fk_trat_paciente FOREIGN KEY (id_paciente) REFERENCES paciente(id_paciente),
    CONSTRAINT fk_trat_modalidade FOREIGN KEY (id_modalidade) REFERENCES modalidade_tratamento(id_modalidade),
    INDEX idx_tratamento_status (status)
) ENGINE=InnoDB;

CREATE TABLE acompanhamento (
    id_acompanhamento INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_profissional INT NOT NULL,
    data_atendimento DATE NOT NULL,
    tipo_atendimento ENUM('Consulta','Psicoterapia','Avaliação','Retorno','Orientação escolar') NOT NULL,
    percepcao_evolucao ENUM('Melhora','Sem alteração','Dificuldade','Não avaliada') NOT NULL,
    observacao VARCHAR(255),
    CONSTRAINT fk_acomp_paciente FOREIGN KEY (id_paciente) REFERENCES paciente(id_paciente),
    CONSTRAINT fk_acomp_profissional FOREIGN KEY (id_profissional) REFERENCES profissional(id_profissional),
    INDEX idx_acomp_data (data_atendimento)
) ENGINE=InnoDB;

-- Fontes publicadas: estes registros NÃO são pacientes e NÃO devem ser somados
-- aos 500 registros simulados. Cada resultado conserva a população e definição.
CREATE TABLE estudo_cientifico (
    id_estudo INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(300) NOT NULL,
    pais VARCHAR(100) NOT NULL,
    ano_publicacao SMALLINT NOT NULL,
    periodo_coleta VARCHAR(100),
    instituicao VARCHAR(180),
    desenho_metodologico VARCHAR(255),
    url_fonte VARCHAR(600) NOT NULL,
    observacao_metodologica TEXT
) ENGINE=InnoDB;

CREATE TABLE resultado_estudo (
    id_resultado INT AUTO_INCREMENT PRIMARY KEY,
    id_estudo INT NOT NULL,
    populacao VARCHAR(180) NOT NULL,
    indicador VARCHAR(180) NOT NULL,
    percentual DECIMAL(5,2) NOT NULL,
    tamanho_amostra INT NULL,
    definicao_medida VARCHAR(255) NOT NULL,
    CONSTRAINT fk_resultado_estudo FOREIGN KEY (id_estudo) REFERENCES estudo_cientifico(id_estudo),
    CONSTRAINT chk_percentual CHECK (percentual >= 0 AND percentual <= 100),
    INDEX idx_resultado_populacao (populacao)
) ENGINE=InnoDB;

