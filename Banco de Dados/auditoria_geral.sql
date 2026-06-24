-- Tabela que Monitora tudo
CREATE TABLE IF NOT EXISTS auditoria_geral (
	id SERIAL PRIMARY KEY,
	tabela TEXT, -- Tabela Monitorada
	operacao TEXT, -- Monitora as operações, como Inserts, Deletes, Updates e etc
	usuario TEXT, -- Usuario que fez a operação
	data_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Pega o horário EXATO da operação, inclusive o Fuso horário
	dados_antigos JSONB, -- Orgazina os Dados antigos no formato JSON
	dados_novos JSONB -- Orgazina os Dados novos no formato JSON
);




-- Criando Função
CREATE OR REPLACE FUNCTION fn_auditoria_geral() -- Função sem parametros
	RETURNS TRIGGER AS $$ -- Retorna um Trigger 
		BEGIN -- Começo
			IF TG_OP = 'INSERT' THEN -- TG_OP monitora qualquer operação feita por algum usuario
				INSERT INTO auditoria_geral(tabela, operacao, usuario, dados_novos)
				VALUES (TG_TABLE_NAME, TG_OP, CURRENT_USER, ROW_TO_JSON(NEW)); -- TG_TABLE_NAME pega o nome da tabela onde a operação foi realizada, -- CURRENT_USER pega o usuario que realizou a operação, ROW_TO_JSON(NEW) transforma a linha em JSON e diz que ele é NOVO
			RETURN NEW;


			ELSIF TG_OP = 'UPDATE' THEN 
				INSERT INTO auditoria_geral(tabela, operacao, usuario, dados_antigos, dados_novos)
				VALUES (TG_TABLE_NAME, TG_OP, CURRENT_USER, ROW_TO_JSON(OLD), ROW_TO_JSON(NEW)); 
			RETURN NEW;


			ELSIF TG_OP = 'DELETE' THEN 
				INSERT INTO auditoria_geral(tabela, operacao, usuario, dados_antigos)
				VALUES (TG_TABLE_NAME, TG_OP, CURRENT_USER, ROW_TO_JSON(OLD)); 
			RETURN OLD;

			END IF; -- Fecha o IF
			
		END; -- Fim
	$$ LANGUAGE plpgsql; -- Define a linguagem




-- Trigger para tabela empregado
CREATE TRIGGER trg_adit_empregado -- Crie um Trigger
	AFTER INSERT OR UPDATE OR DELETE ON empregado -- Depois de inserir, atualizar ou deletar na tabela empregado
		FOR EACH ROW -- Para cada linha
			EXECUTE FUNCTION fn_auditoria_geral(); -- Execute a função

------------------------------------------------------

-- Testando o Insert do Trigger empregado
INSERT INTO empregado (nome, salario, num_depto) VALUES
('Caique Breno', 4000, 2)

-- Testando o Update do Trigger empregado
UPDATE empregado SET nome = 'João Greg' WHERE matricula = 192

-- Testando o Delete do Trigger empregado
DELETE FROM empregado WHERE matricula = 192

-- Consultando Auditoria_geral
SELECT * FROM auditoria_geral


