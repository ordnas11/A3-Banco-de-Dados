# TDAH Data — Projeto acadêmico de Banco de Dados

## Objetivo
Banco relacional para fins acadêmicos, destinado a organizar dados demográficos anonimizados, registros simulados de diagnóstico, sintomas, modalidades de acompanhamento e resultados epidemiológicos publicados sobre TDAH.

## Tecnologias
- MySQL 8.0 ou superior
- MySQL Workbench (execução e visualização do DER)
- Mermaid (renderização do arquivo `04_DER.mmd`, se desejado)

## Conteúdo do pacote
1. `01_schema.sql` — criação do banco, tabelas, chaves, restrições e índices.
2. `02_dados.sql` — dados de referência, 500 pacientes simulados, diagnósticos, sintomas, tratamentos, acompanhamentos e estudos/resultados publicados.
3. `03_consultas.sql` — consultas SQL para análise e apresentação.
4. `04_DER.mmd` — diagrama entidade-relacionamento em Mermaid.

## Como executar
1. Abra o MySQL Workbench e conecte-se ao servidor MySQL 8.0+.
2. Abra e execute `01_schema.sql`.
3. Abra e execute `02_dados.sql`.
4. Abra e execute `03_consultas.sql`.
5. Para conferir a carga: `SELECT COUNT(*) FROM tdah_data.paciente;` — esperado: 500.

Os scripts de criação e carga podem ser executados novamente: o script de esquema recria as tabelas e a carga volta a inserir os dados.

## Modelo lógico resumido
- PACIENTE (`id_paciente` PK)
- PROFISSIONAL (`id_profissional` PK)
- DIAGNOSTICO (`id_diagnostico` PK, `id_paciente` FK, `id_profissional` FK)
- SINTOMA (`id_sintoma` PK)
- PACIENTE_SINTOMA (`id_paciente` PK/FK, `id_sintoma` PK/FK) — resolve o relacionamento N:N
- MODALIDADE_TRATAMENTO (`id_modalidade` PK)
- TRATAMENTO (`id_tratamento` PK, `id_paciente` FK, `id_modalidade` FK)
- ACOMPANHAMENTO (`id_acompanhamento` PK, `id_paciente` FK, `id_profissional` FK)
- ESTUDO_CIENTIFICO (`id_estudo` PK)
- RESULTADO_ESTUDO (`id_resultado` PK, `id_estudo` FK)

## DER e cardinalidades
- PACIENTE 1:N DIAGNOSTICO
- PROFISSIONAL 1:N DIAGNOSTICO
- PACIENTE N:N SINTOMA, resolvido por PACIENTE_SINTOMA
- PACIENTE 1:N TRATAMENTO
- MODALIDADE_TRATAMENTO 1:N TRATAMENTO
- PACIENTE 1:N ACOMPANHAMENTO
- PROFISSIONAL 1:N ACOMPANHAMENTO
- ESTUDO_CIENTIFICO 1:N RESULTADO_ESTUDO

## Dados simulados x dados reais
### Simulados
Todos os registros das tabelas `paciente`, `profissional`, `diagnostico`, `paciente_sintoma`, `tratamento` e `acompanhamento` são sintéticos. Os nomes dos profissionais são fictícios e os pacientes são identificados por códigos como `SIM-0001`. Não existem nomes civis, CPF, endereço, telefone ou qualquer identificador de pessoa real. Os dados não devem ser interpretados como prevalência, evidência clínica ou recomendação médica.

### Publicados em fontes reais
A tabela `estudo_cientifico` registra referências bibliográficas. A tabela `resultado_estudo` armazena percentuais publicados com população, indicador e definição da medida:
- Brasil: 8,6% em uma amostra escolar estudada; o próprio artigo ressalta a escassez de estudos brasileiros em amostras não clínicas. Não é estimativa nacional.
- EUA: 8,7% de prevalência ao longo da vida em adolescentes de 13–18 anos (NCS-A, 2001–2004).
- EUA: 4,4% de prevalência atual em adultos de 18–44 anos (NCS-R, 2001–2003).
- EUA: 11,4% já haviam recebido diagnóstico alguma vez e 10,5% tinham TDAH atual entre crianças de 3–17 anos (NSCH 2022; amostra analítica n=45.169).

**Não compare diretamente os percentuais** como se fossem medidos na mesma população ou com a mesma definição. A prevalência ao longo da vida, o diagnóstico alguma vez e a condição atual são indicadores diferentes.

## Fontes verificáveis
1. Vasconcelos et al. (2007), *Prevalência do transtorno do déficit de atenção e hiperatividade e suas comorbidades em uma amostra de escolares*. Arquivos de Neuro-Psiquiatria / SciELO. https://www.scielo.br/j/anp/a/CkT6pKfTVrpgXVhxw96zQ8k/?lang=pt
2. National Institute of Mental Health (NIMH), *Attention-Deficit/Hyperactivity Disorder (ADHD) Statistics*. https://www.nimh.nih.gov/health/statistics/attention-deficit-hyperactivity-disorder-adhd
3. Danielson et al. (2024), *ADHD Prevalence Among U.S. Children and Adolescents in 2022: Diagnosis, Severity, Co-Occurring Disorders, and Treatment*. Journal of Clinical Child & Adolescent Psychology. https://pmc.ncbi.nlm.nih.gov/articles/PMC11334226/

## Observações metodológicas e éticas
- TDAH é uma condição de saúde; não se deve inferir diagnóstico a partir de sintomas isolados.
- Os registros simulados não são prontuários nem representam pessoas reais.
- Dados de saúde são dados pessoais sensíveis segundo a LGPD. Em um sistema real, seriam necessários base legal adequada, minimização, controle de acesso, segurança, transparência e governança.
- O campo `percepcao_evolucao` é uma classificação fictícia para exercício de SQL, não um desfecho clínico validado.
- A modalidade “Tratamento farmacológico (categoria)” não informa medicamento, dose ou prescrição.

## Sugestão para apresentação
Demonstre:
1. Contagem dos 500 pacientes simulados.
2. Distribuição por idade, sexo e estado.
3. Sintomas mais registrados.
4. Modalidades de acompanhamento e status dos tratamentos.
5. Consulta separada aos indicadores epidemiológicos publicados.
6. Explique por que os dados simulados não podem ser usados para afirmar prevalência real.
