# Contoso Retail Intelligence

Projeto de **Business Intelligence e Análise de Dados** desenvolvido para analisar o desempenho comercial, a rentabilidade dos produtos, o perfil dos clientes e a eficiência operacional de uma operação de varejo.

A solução integra **Python, Pandas, SQL Server e Power BI**, combinando preparação de dados, consultas SQL, processos de ETL, auditoria de qualidade, modelagem de dados e indicadores analíticos para transformar dados em informações relevantes para a tomada de decisão.

## Objetivo do Projeto

Desenvolver uma solução de Business Intelligence capaz de oferecer uma visão integrada do negócio, permitindo acompanhar indicadores estratégicos, analisar resultados comerciais e identificar oportunidades de melhoria.

## Tecnologias Utilizadas

| Tecnologia | Aplicação no projeto |
|---|---|
| Python | Automação e execução do pipeline de dados |
| Pandas | Transformação, validação e análise dos dados |
| SQL Server | Armazenamento, consultas e agregações |
| SQL | Consultas analíticas e exploração dos dados |
| SQLAlchemy | Integração entre Python e SQL Server |
| PyODBC | Conexão com o banco de dados |
| Power BI | Modelagem e visualização dos dados |
| DAX | Criação de medidas e indicadores analíticos |

## Arquitetura e Fluxo dos Dados

O projeto utiliza um fluxo integrado de preparação, processamento e análise dos dados:

1. **Extração:** consulta às views disponibilizadas no SQL Server.
2. **Processamento:** utilização de consultas SQL para realizar agregações diretamente no banco de dados.
3. **Transformação:** utilização de Pandas para cálculos, organização e validação dos resultados.
4. **Auditoria:** execução de verificações de qualidade, incluindo valores nulos, duplicidades dentro dos lotes e valores financeiros negativos.
5. **Modelagem:** organização das tabelas e relacionamentos para análise no Power BI.
6. **Visualização:** desenvolvimento de dashboards interativos e indicadores utilizando DAX.

## Dashboards Desenvolvidos

### 1. Visão Executiva

Análise dos principais indicadores comerciais, incluindo faturamento, lucro, margem de lucro, quantidade vendida, desempenho mensal, canais de venda, categorias e regiões geográficas.

![Visão Executiva](imagens/visao-executiva.png)

### 2. Análise de Produtos

Análise de rentabilidade por categoria, subcategoria e produto, permitindo identificar os produtos e categorias com maiores resultados financeiros.

![Análise de Produtos](imagens/analise-produtos.png)

### 3. Análise de Clientes

Avaliação do perfil demográfico e da distribuição dos clientes por faixa de renda, faixa etária, gênero, continente e país.

![Análise de Clientes](imagens/analise-clientes.png)

### 4. Operações e Canais

Análise do desempenho dos canais de venda, faturamento por marca, valores devolvidos, descontos e eficiência comercial por loja.

![Operações e Canais](imagens/operacoes-e-canais.png)

## Principais Indicadores

- Faturamento.
- Lucro.
- Margem de lucro.
- Faturamento em relação ao ano anterior (YoY).
- Quantidade de vendas.
- Quantidade vendida.
- Valor de devoluções.
- Valor de descontos.
- Rentabilidade por produto e categoria.
- Distribuição e perfil demográfico dos clientes.
- Desempenho por canal de venda.
- Desempenho comercial por loja.

## Pipeline e Engenharia de Dados

Foi desenvolvido um pipeline em Python integrado ao SQL Server, utilizando SQLAlchemy e PyODBC.

O processamento realiza agregações mensais diretamente no SQL Server, reduzindo o volume de dados transferidos para o Pandas.

O pipeline contempla:

- Conexão com SQL Server.
- Extração de dados da view de vendas online.
- Agregação mensal de indicadores.
- Cálculo de margem, variação mensal (MoM) e variação anual (YoY).
- Validação de consistência dos resultados.
- Exportação de dados para CSV.
- Registro da execução por meio de logs.

## Auditoria de Qualidade dos Dados

Foi desenvolvido um script independente em Python para analisar as 13 views disponíveis no banco de dados.

A auditoria contemplou:

- Contagem de registros.
- Identificação de valores nulos por coluna.
- Verificação de duplicidades dentro dos lotes processados.
- Identificação de valores financeiros negativos nas colunas selecionadas.
- Processamento em lotes de até 50.000 registros.
- Exportação dos resultados para CSV.

**Resultados da auditoria:**

- 13 de 13 views encontradas.
- Mais de 24 milhões de registros nas três principais views de estoque e vendas.
- Nenhum valor nulo nas colunas auditadas das views de vendas em loja e vendas online.
- Nenhum valor financeiro negativo identificado nas colunas verificadas dessas duas views.
- Identificação de campos nulos em determinadas dimensões, incluindo clientes, produtos, lojas e geografia.

**Observação:** a verificação de duplicidades foi realizada dentro de cada lote, não representando uma confirmação de unicidade global entre todos os lotes. Os valores nulos identificados foram mantidos para investigação, sem exclusão automática dos registros.

## Estrutura do Repositório

```text
contoso-retail-intelligence/
│
├── dados/
│   ├── relatorio_qualidade_contoso.csv
│   └── vendas_mensais_contoso.csv
│
├── imagens/
│   ├── visao-executiva.png
│   ├── analise-produtos.png
│   ├── analise-clientes.png
│   └── operacoes-e-canais.png
│
├── python/
│   ├── pipeline_contoso_profissional.py
│   └── auditoria_qualidade_contoso.py
│
├── sql/
│   ├── 01_criacao_views/
│   └── 02_consultas_analiticas/
│
├── README.md
└── requirements.txt
```

## Como Executar

1. Clone o repositório.
2. Instale as dependências:

```bash
pip install -r requirements.txt
```

3. Configure as variáveis de ambiente para conexão com o SQL Server:

```text
SQL_SERVER
SQL_DATABASE
SQL_DRIVER
```

4. Verifique a instalação do driver ODBC compatível.
5. Execute os scripts Python a partir da raiz do projeto:

```bash
python python/pipeline_contoso_profissional.py
```

Para executar a auditoria:

```bash
python python/auditoria_qualidade_contoso.py
```

É necessário ter acesso ao banco de dados Contoso e às views utilizadas pelos scripts. As credenciais e configurações locais não são incluídas no repositório.

## Resultados e Aprendizados

O desenvolvimento do projeto proporcionou a aplicação prática de conceitos de análise de dados, engenharia de dados e Business Intelligence.

Entre os principais conhecimentos aplicados estão:

- Manipulação e transformação de dados com Python e Pandas.
- Consultas, agregações e exploração de dados com SQL Server.
- Integração entre Python e bancos de dados relacionais.
- Desenvolvimento de pipelines de dados.
- Auditoria e validação da qualidade dos dados.
- Modelagem de dados e relacionamentos.
- Desenvolvimento de indicadores com DAX.
- Construção de dashboards e visualizações interativas.
- Análise de desempenho comercial e apoio à tomada de decisão.

## Conclusão

O **Contoso Retail Intelligence** demonstra a aplicação integrada de ferramentas de análise de dados e Business Intelligence, abrangendo desde a extração e preparação das informações até a construção de dashboards e indicadores estratégicos.

O projeto consolida conhecimentos em Python, SQL Server, Pandas e Power BI, representando uma aplicação prática de competências relevantes para atuação na área de Dados e Business Intelligence.
