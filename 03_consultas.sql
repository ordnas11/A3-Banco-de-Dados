-- TDAH Data | Consultas SQL para apresentação
USE tdah_data;

-- 1. Total de pacientes simulados
SELECT COUNT(*) AS total_pacientes
FROM paciente
WHERE origem_dado = 'SIMULADO';

-- 2. Distribuição por sexo
SELECT sexo, COUNT(*) AS quantidade
FROM paciente
GROUP BY sexo
ORDER BY quantidade DESC;

-- 3. Distribuição por estado
SELECT estado, COUNT(*) AS quantidade
FROM paciente
GROUP BY estado
ORDER BY quantidade DESC;

-- 4. Faixas etárias (idade calculada a partir da data de nascimento)
SELECT
  CASE
    WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) < 12 THEN 'Até 11 anos'
    WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) BETWEEN 12 AND 17 THEN '12 a 17 anos'
    WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) BETWEEN 18 AND 29 THEN '18 a 29 anos'
    WHEN TIMESTAMPDIFF(YEAR, data_nascimento, CURDATE()) BETWEEN 30 AND 44 THEN '30 a 44 anos'
    ELSE '45 anos ou mais'
  END AS faixa_etaria,
  COUNT(*) AS quantidade
FROM paciente
GROUP BY faixa_etaria
ORDER BY quantidade DESC;

-- 5. Distribuição da apresentação do TDAH
SELECT apresentacao, COUNT(*) AS quantidade
FROM diagnostico
GROUP BY apresentacao
ORDER BY quantidade DESC;

-- 6. Sintomas mais registrados
SELECT s.nome, s.categoria, COUNT(*) AS ocorrencias
FROM paciente_sintoma ps
JOIN sintoma s ON s.id_sintoma = ps.id_sintoma
GROUP BY s.id_sintoma, s.nome, s.categoria
ORDER BY ocorrencias DESC;

-- 7. Intensidade dos sintomas por categoria
SELECT s.categoria, ps.intensidade, COUNT(*) AS quantidade
FROM paciente_sintoma ps
JOIN sintoma s ON s.id_sintoma = ps.id_sintoma
GROUP BY s.categoria, ps.intensidade
ORDER BY s.categoria, ps.intensidade;

-- 8. Tratamentos por modalidade
SELECT mt.nome, mt.categoria, COUNT(t.id_tratamento) AS registros
FROM modalidade_tratamento mt
LEFT JOIN tratamento t ON t.id_modalidade = mt.id_modalidade
GROUP BY mt.id_modalidade, mt.nome, mt.categoria
ORDER BY registros DESC;

-- 9. Status dos tratamentos
SELECT status, COUNT(*) AS quantidade
FROM tratamento
GROUP BY status;

-- 10. Acompanhamentos por tipo
SELECT tipo_atendimento, COUNT(*) AS quantidade
FROM acompanhamento
GROUP BY tipo_atendimento
ORDER BY quantidade DESC;

-- 11. Percepção de evolução registrada (dado simulado, não desfecho clínico validado)
SELECT percepcao_evolucao, COUNT(*) AS quantidade
FROM acompanhamento
GROUP BY percepcao_evolucao
ORDER BY quantidade DESC;

-- 12. Pacientes com mais de uma modalidade de tratamento
SELECT p.codigo_anonimo, COUNT(DISTINCT t.id_modalidade) AS modalidades
FROM paciente p
JOIN tratamento t ON t.id_paciente = p.id_paciente
GROUP BY p.id_paciente, p.codigo_anonimo
HAVING COUNT(DISTINCT t.id_modalidade) > 1
ORDER BY modalidades DESC;

-- 13. Estudos reais e seus resultados (não misturar com pacientes simulados)
SELECT e.pais, e.ano_publicacao, e.titulo, r.populacao,
       r.indicador, r.percentual, r.definicao_medida, e.url_fonte
FROM estudo_cientifico e
JOIN resultado_estudo r ON r.id_estudo = e.id_estudo
ORDER BY e.pais, e.ano_publicacao;

-- 14. Comparação ilustrativa de percentuais publicados.
-- Atenção: populações, períodos e definições são diferentes; não é ranking comparável.
SELECT e.pais, e.ano_publicacao, r.populacao, r.indicador, r.percentual
FROM estudo_cientifico e
JOIN resultado_estudo r ON r.id_estudo = e.id_estudo
WHERE r.indicador IN ('Prevalência de TDAH',
                      'Prevalência ao longo da vida',
                      'Prevalência atual',
                      'Já receberam diagnóstico alguma vez',
                      'TDAH atual');

-- 15. View de resumo para painel
CREATE OR REPLACE VIEW vw_resumo_pacientes AS
SELECT p.id_paciente, p.codigo_anonimo, p.sexo, p.estado, p.municipio,
       TIMESTAMPDIFF(YEAR, p.data_nascimento, CURDATE()) AS idade,
       d.apresentacao
FROM paciente p
LEFT JOIN diagnostico d ON d.id_paciente = p.id_paciente;

SELECT * FROM vw_resumo_pacientes LIMIT 20;

-- 16. View de sintomas frequentes
CREATE OR REPLACE VIEW vw_sintomas_frequentes AS
SELECT s.nome, s.categoria, COUNT(*) AS ocorrencias
FROM paciente_sintoma ps
JOIN sintoma s ON s.id_sintoma = ps.id_sintoma
GROUP BY s.id_sintoma, s.nome, s.categoria;

SELECT * FROM vw_sintomas_frequentes ORDER BY ocorrencias DESC;

-- 17. View de tratamentos por modalidade
CREATE OR REPLACE VIEW vw_tratamentos_por_modalidade AS
SELECT mt.nome, mt.categoria, COUNT(t.id_tratamento) AS total_registros
FROM modalidade_tratamento mt
LEFT JOIN tratamento t ON t.id_modalidade = mt.id_modalidade
GROUP BY mt.id_modalidade, mt.nome, mt.categoria;

SELECT * FROM vw_tratamentos_por_modalidade ORDER BY total_registros DESC;
