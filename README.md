# Práticas de SQL com o banco Sakila (MySQL)

Exercícios que fiz para consolidar SQL em nível **júnior**, usando o banco de exemplo **Sakila** (locadora de DVDs) no MySQL 8. O script está organizado por pergunta ou tarefa, com comentários explicando o raciocínio de cada consulta.

> **Autor:** Ítalo Freire Rodrigues · [LinkedIn](https://www.linkedin.com/in/italofrodrigues/)
> Administrador com atuação em operações, indicadores e BI (Power BI, Power Query, DAX). Estou ampliando minha base em SQL e modelagem de dados.

## O que o script cobre

| Bloco | Tema | Pergunta ou tarefa | Conceitos |
|---|---|---|---|
| 1 | Exploração | Conhecer as tabelas `language`, `city` e `payment` | `SELECT`, `LIMIT` |
| 2 | Segurança | Fazer cópia da tabela antes de alterar dados | `CREATE TABLE ... AS SELECT` |
| 3 | Manipulação | Inserir, atualizar e remover registros | `INSERT`, `LAST_INSERT_ID()`, `UPDATE`, `DELETE` |
| 4 | Agregações | Qual a receita de julho/2005? Qual o resumo de vendas do funcionário 2? | `SUM`, `MAX`, `MIN`, `AVG`, `COUNT` |
| 5 | Agrupamento | Quais clientes gastaram ≥ 150 e fizeram ≥ 35 compras? | `JOIN ... USING`, `GROUP BY`, `HAVING`, `ORDER BY` |
| 6 | Subqueries | Pagamentos acima da média; maior pagamento de um cliente; média de compras por cliente; clientes acima da média | subquery em `WHERE`, `FROM` e `HAVING` |
| 7 | Função de janela | Mesma pergunta do bloco 6.5, sem repetir o agrupamento | `AVG(COUNT(*)) OVER ()` |

## Como executar

1. Instale o MySQL 8 ou superior e carregue o banco **Sakila** (disponível na documentação oficial do MySQL, em *Sakila Sample Database*). O banco não está incluído neste repositório.
2. Abra o arquivo `sakila_pratica.sql` no MySQL Workbench ou em outro cliente.
3. Rode os blocos **um a um**. Os blocos 2 e 3 alteram dados, então use uma instalação de estudo.

## Resultados

Capturas de tela da execução no **MySQL Workbench 8.0** (banco Sakila). Os nomes das colunas nos prints seguem a primeira versão dos exercícios. A versão final está no script, com nomes sem espaços nem acentos e com desempate no `ORDER BY`.

**1. Clientes com total gasto ≥ 150 e pelo menos 35 compras** (27 linhas retornadas)

![Clientes com total e compras](img/01_clientes_total_e_compras.png)

**2. Clientes com mais compras que a média** (subquery no `HAVING`)

![Clientes acima da média](img/02_clientes_acima_da_media.png)

**3. Pagamentos iguais ao maior pagamento do cliente 1** (de qualquer cliente: o resultado traz vários clientes com 9,99)

![Pagamentos iguais ao maior do cliente 1](img/03_pagamentos_igual_maior_cliente1.png)

## Boas práticas que apliquei

- **Cópia antes de alterar:** os testes de `UPDATE` e `DELETE` rodam na tabela `payments_backup`, preservando `payment`.
- **Conferir antes de apagar:** cada `DELETE` é precedido por um `SELECT` com a mesma condição.
- **Colunas explícitas no `INSERT`:** o comando não quebra se a tabela ganhar novas colunas.
- **Intervalos de data e hora:** usei `>= início` e `< início do mês seguinte` em vez de `BETWEEN`, que perde os registros do último dia quando a coluna tem horário.
- **`HAVING` com a expressão completa:** é mais portável entre bancos do que usar o alias da coluna.
- **Nomes de colunas simples:** sem espaços nem acentos, para evitar erros de aspas.

## Aprendizados

- A diferença entre `WHERE` (filtra linhas antes do agrupamento) e `HAVING` (filtra grupos depois).
- Uma subquery no `HAVING` resolve "acima da média", mas obriga a repetir o agrupamento. A função de janela entrega o mesmo resultado em uma única passada.
- O desafio de validar a lógica antes de rodar: erros de sintaxe e de intervalo de datas foram corrigidos na revisão deste script.

## Próximos passos

- CTEs (`WITH`) para deixar consultas longas mais legíveis.
- `CASE WHEN`, funções de data e tratamento de `NULL`.
- Mais de dois `JOIN`s e tipos de junção (`LEFT`, `RIGHT`).
- Índices e leitura de plano de execução (`EXPLAIN`).
- Aplicar os conceitos em um caso de **gestão de frota**: paralisações por veículo, horas excedentes por contrato e veículos inativos por período.

## Estrutura do repositório

```
sql-sakila-pratica/
├── sakila_pratica.sql
├── README.md
└── img/
    ├── 01_clientes_total_e_compras.png
    ├── 02_clientes_acima_da_media.png
    └── 03_pagamentos_igual_maior_cliente1.png
