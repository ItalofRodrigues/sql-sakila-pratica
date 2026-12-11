/* ============================================================
   PRÁTICAS DE SQL | Banco de dados de exemplo Sakila (MySQL 8+)
   Autor: Ítalo Freire Rodrigues
   ------------------------------------------------------------
   Organização: cada bloco responde a uma pergunta ou tarefa.
   Blocos 2 e 3 alteram dados: rode somente em uma instalação
   de estudo do Sakila, nunca em um banco real.
   ============================================================ */

USE sakila;


/* ------------------------------------------------------------
   1. EXPLORAÇÃO DAS TABELAS
   ------------------------------------------------------------ */
SELECT * FROM language LIMIT 10;
SELECT * FROM city     LIMIT 10;
SELECT * FROM payment  LIMIT 10;


/* ------------------------------------------------------------
   2. CÓPIA DE SEGURANÇA ANTES DE ALTERAR DADOS
   As alterações de UPDATE e DELETE são feitas na cópia,
   preservando a tabela original.
   ------------------------------------------------------------ */
CREATE TABLE payments_backup AS
SELECT *
FROM payment;


/* ------------------------------------------------------------
   3. MANIPULAÇÃO DE DADOS (INSERT, UPDATE, DELETE)
   ------------------------------------------------------------ */

-- 3.1 Inserir novos idiomas (colunas informadas explicitamente;
--     language_id e last_update são preenchidos pelo banco)
INSERT INTO language (name)
VALUES
    ('Portuguese'),
    ('Spanish'),
    ('Polish');

-- 3.2 Inserir um país e uma cidade ligada a ele.
--     LAST_INSERT_ID() devolve o id gerado no INSERT anterior.
INSERT INTO country (country)
VALUES ('Canaa');

INSERT INTO city (city, country_id)
VALUES ('Jesus', LAST_INSERT_ID());

SELECT *
FROM city
WHERE city = 'Jesus';

-- 3.3 Atualizar um valor (na cópia)
UPDATE payments_backup
SET amount = 15.99
WHERE payment_id = 1;

-- 3.4 Remover um registro: primeiro confira o que será apagado
SELECT *
FROM payments_backup
WHERE payment_id BETWEEN 16000 AND 16051;

DELETE FROM payments_backup
WHERE payment_id = 16041;

-- Remover a tabela de cópia ao terminar os testes:
-- DROP TABLE payments_backup;

-- Atenção: para apagar um banco inteiro seria DROP DATABASE <nome>;
-- deixe sempre comentado.


/* ------------------------------------------------------------
   4. FUNÇÕES DE AGREGAÇÃO
   ------------------------------------------------------------ */

-- 4.1 Receita de julho/2005.
--     A coluna payment_date tem data e hora: usar "< 1º dia do mês seguinte"
--     evita perder os pagamentos do último dia (BETWEEN '...-31' pararia à meia-noite).
SELECT SUM(amount) AS receita_jul_2005
FROM payment
WHERE payment_date >= '2005-07-01'
  AND payment_date <  '2005-08-01';

-- 4.2 Resumo de vendas do funcionário 2
SELECT
    MAX(amount) AS maior_valor,
    MIN(amount) AS menor_valor,
    AVG(amount) AS media_valores,
    SUM(amount) AS total_vendas,
    COUNT(*)    AS qtd_vendas
FROM payment
WHERE staff_id = 2;


/* ------------------------------------------------------------
   5. JOIN, GROUP BY, HAVING E ORDER BY
   Pergunta: quais clientes gastaram pelo menos 150 e fizeram
   pelo menos 35 compras?
   ------------------------------------------------------------ */
SELECT
    cus.customer_id AS id_cliente,
    cus.first_name  AS nome,
    cus.last_name   AS sobrenome,
    SUM(pay.amount) AS total_gasto,
    COUNT(*)        AS qtd_compras
FROM payment pay
JOIN customer cus USING (customer_id)
GROUP BY cus.customer_id, cus.first_name, cus.last_name
HAVING SUM(pay.amount) >= 150
   AND COUNT(*) >= 35
-- id_cliente como desempate: sem ele, clientes com o mesmo total
-- (ex.: 194,61) podem aparecer em ordem diferente a cada execução
ORDER BY total_gasto DESC, id_cliente;


/* ------------------------------------------------------------
   6. SUBQUERIES
   ------------------------------------------------------------ */

-- 6.1 Pagamentos acima do valor médio
SELECT *
FROM payment
WHERE amount > (SELECT AVG(amount) FROM payment);

-- 6.2 Pagamentos do cliente 1 que são iguais ao maior pagamento dele,
--     com os dados do cliente
SELECT
    cus.customer_id AS id_cliente,
    pay.payment_id  AS id_pagamento,
    pay.amount      AS valor,
    cus.first_name  AS nome,
    cus.last_name   AS sobrenome,
    cus.email
FROM payment pay
JOIN customer cus USING (customer_id)
WHERE pay.customer_id = 1
  AND pay.amount = (
        SELECT MAX(amount)
        FROM payment
        WHERE customer_id = 1
  );

-- 6.3 Pagamentos de qualquer cliente que igualam o maior pagamento do cliente 1
SELECT
    cus.customer_id AS id_cliente,
    pay.payment_id  AS id_pagamento,
    pay.amount      AS valor,
    cus.first_name  AS nome,
    cus.last_name   AS sobrenome,
    cus.email
FROM payment pay
JOIN customer cus USING (customer_id)
WHERE pay.amount = (
        SELECT MAX(amount)
        FROM payment
        WHERE customer_id = 1
  );

-- 6.4 Média de compras por cliente (subquery na cláusula FROM)
SELECT AVG(resultado.qtd_compras) AS media_compras_por_cliente
FROM (
    SELECT
        customer_id,
        COUNT(*) AS qtd_compras
    FROM payment
    GROUP BY customer_id
) AS resultado;

-- 6.5 Clientes com mais compras que a média (subquery no HAVING)
SELECT
    cus.customer_id AS id_cliente,
    cus.first_name  AS nome,
    COUNT(*)        AS qtd_compras
FROM payment pay
JOIN customer cus USING (customer_id)
GROUP BY cus.customer_id, cus.first_name
HAVING COUNT(*) > (
    SELECT AVG(resultado.qtd_compras)
    FROM (
        SELECT
            customer_id,
            COUNT(*) AS qtd_compras
        FROM payment
        GROUP BY customer_id
    ) AS resultado
)
ORDER BY qtd_compras DESC, id_cliente;


/* ------------------------------------------------------------
   7. FUNÇÃO DE JANELA (MySQL 8+)
   Mesma pergunta do 6.5, sem repetir a consulta de agrupamento:
   AVG(COUNT(*)) OVER () calcula a média global em cada linha.
   ------------------------------------------------------------ */
SELECT
    id_cliente,
    nome,
    qtd_compras,
    media_global
FROM (
    SELECT
        cus.customer_id AS id_cliente,
        cus.first_name  AS nome,
        COUNT(*)        AS qtd_compras,
        AVG(COUNT(*)) OVER () AS media_global
    FROM payment pay
    JOIN customer cus USING (customer_id)
    GROUP BY cus.customer_id, cus.first_name
) AS resumo
WHERE qtd_compras > media_global
ORDER BY qtd_compras DESC, id_cliente;
