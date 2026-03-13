# Projeto ORM SQLAlchemy - Eduq

Projeto da disciplina Projeto de Banco de Dados usando **Python + SQLAlchemy** conectado ao PostgreSQL do sistema de quizzes.

## Objetivo

Este repositório implementa:

- mapeamento ORM completo (classes <-> tabelas)
- relacionamentos 1-N e N-N
- CRUD via ORM
- consultas com relacionamento (equivalente a JOIN)
- consulta com filtro + ordenação

## Estrutura do projeto

```text
eduquizz-com-sqlalchemy-python/
  assets/
    crud.png
    queries.png
  src/
    config.py
    database.py
    crud.py
    queries.py
    main.py
    models/
      base.py
      entities.py
  requirements.txt
  .env
  README.md
```

## Requisitos

- Python 3.11+
- PostgreSQL 13+

## 1) Como configurar

### 1.1 Criar ambiente virtual

Windows PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
```

Caso o script não carregar, porque a execução de scripts está desabilitada no seu sistema, execute o script abaixo como administrador no Windows PowerShell:

```powershell
Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Scope CurrentUser
```

### 1.2 Instalar dependências

```powershell
pip install -r requirements.txt
```

### 1.3 Configurar variáveis de ambiente

Crie um arquivo `.env` na raíz do projeto. Examplo:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=eduq
DB_USER=postgres
DB_PASSWORD=postgres
```

## 2) Como preparar o banco

### Execução do script SQL

Precisa que o banco da etapa anterior já esteja criado e populado.

## 3) Comandos de execução

Todos os comandos abaixo usam apenas ORM nas operações principais.

### 3.1 Testar conexão

```powershell
python -m src.main test-connection
```

### 3.2 Executar demonstração de CRUD

Implementa:

- CREATE: insere 3 registros em `temas`
- READ: lista `temas` com ordenação e paginação simples
- UPDATE: atualiza 1 registro em `temas`
- DELETE: remove 1 registro em `temas`

Comando:

```powershell
python -m src.main crud-demo
```

### 3.3 Executar consultas ORM

Comando:

```powershell
python -m src.main queries
```

Consultas implementadas:

1. Quizzes com professor e total de perguntas (JOIN/relacionamento)
2. Tentativas concluídas com aluno e quiz (JOIN/relacionamento)
3. Desempenho médio por tema (agregação com relacionamento)
4. Top tentativas concluídas (filtro + ordenação)

## 4) Mapeamento ORM (resumo)

Entidades mapeadas em `src/models/entities.py`:

- `Tema`
- `Usuario`
- `Pergunta`
- `Alternativa`
- `Quiz`
- `QuizPergunta` (tabela associativa N-N)
- `Tentativa`
- `RespostaTentativa`

Relacionamentos principais:

- 1-N: `Tema -> Pergunta`
- 1-N: `Quiz -> Tentativa`
- 1-N: `Usuario -> Quiz` (professor)
- N-N: `Quiz <-> Pergunta` via `quiz_perguntas`

## 5) Evidências de funcionamento

Ao executar os comandos `crud-demo` e `queries`, o terminal exibirá:

- registros criados/alterados/removidos
- listagem ordenada de dados
- resultados de consultas com relacionamento e agregação

- `python -m src.main crud-demo`
![Saida do comando crud-demo](assets/crud.png)

- `python -m src.main queries`
![Saida do comando queries](assets/queries.png)