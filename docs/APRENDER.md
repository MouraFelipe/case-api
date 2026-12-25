# Robot Framework aprendido com este projeto

Cada linha aponta para um lugar do código onde o conceito está em uso. Abra o arquivo ao lado e procure pelo nome.

A ordem segue os capítulos do [programa da RFCP](https://robotframework.org/robotframework-RFCP-syllabus/), a certificação do Robot Framework. O que está com **\*** é útil no dia a dia, mas não cai na prova.

## Como um arquivo é montado (capítulo 2)

| Conceito | Onde ver | O que reparar |
|---|---|---|
| Seções do arquivo | `01_login.robot` | `Settings`, `Test Cases` e `Keywords` |
| Importar um resource | `Resource    loja.resource` | traz as keywords escritas em Robot Framework |
| Importar uma biblioteca | `Library    RequestsLibrary` em `case_api.resource` | traz as keywords escritas em Python |
| Continuar na linha de baixo | `Cadastrar Pessoa` em `loja.resource` | os três pontos `...` |

## Variáveis e keywords (capítulo 3)

| Conceito | Onde ver | O que reparar |
|---|---|---|
| Variável trocada na hora de rodar **\*** | `${AMBIENTE}` em `loja.resource` | `--variable AMBIENTE:nuvem` vale mais que o arquivo |
| Dicionário | `VAR    &{pessoa}` em `loja.resource` | a ficha vira o JSON da requisição |
| Número e texto **\*** | `quantidade=${1}` em `02_usuarios.robot` | `${1}` é número, `1` é texto |
| Argumento com valor padrão | `Novo Produto` | `${preço}=${25}` |
| Argumento só pelo nome | `Enviar` | tudo depois de `@{}` precisa de `nome=valor` |
| Argumentos com nome livre | `Resposta Deve Ter` | `&{esperado}` aceita qualquer campo |
| Keyword que devolve um valor | `Ler Da Resposta` | termina em `RETURN` |
| Texto dentro do nome da keyword | `a cliente põe "${quantidade: int}" cafés no carrinho` | o `int` transforma o texto em número |

## Organizar a execução (capítulo 4)

| Conceito | Onde ver | O que reparar |
|---|---|---|
| Preparação e limpeza do arquivo | `Suite Setup` e `Suite Teardown` | liga a loja uma vez e desliga no fim |
| Preparação de cada teste | `Test Setup` em `02_usuarios.robot` | cada teste ganha uma Carla nova |
| Trocar a preparação de um teste | `Preço Inválido É Recusado` | `[Setup]` vale no lugar do `Test Setup` |
| Tags | `Test Tags` | rode só um grupo com `--include vendas` |

## Controle (capítulo 5)

| Conceito | Onde ver | O que reparar |
|---|---|---|
| Repetição | `FOR` em `Resposta Deve Ter` | percorre os campos do dicionário |
| Decisão | `IF` em `Abrir A Loja` | na nuvem, sai com `RETURN` |
| Tratar erro **\*** | `TRY` em `Enviar` | troca o erro técnico por uma frase, e o `FINALLY` sempre roda |
| Esperar sem `Sleep` | `Wait Until Keyword Succeeds` em `Abrir A Loja` | tenta de novo até a loja responder |
| Alcance da variável | `scope=TEST` em `Enviar` | a resposta vale até o fim do teste |

## A RequestsLibrary

A prova não cobra nenhuma biblioteca de API. Esta parte é para o trabalho.

| Keyword | Onde ver | Para que serve |
|---|---|---|
| `Create Session` | `Abrir API` | guarda o endereço, para o teste só dizer a rota |
| `Update Session` | `Usar Cabeçalho` | manda o token em todas as próximas requisições |
| `GET On Session`, `POST On Session`... | `Enviar` | fazem a requisição |
| `expected_status=any` | `Enviar` | deixa a conferência do status com o CASE API |

## Para experimentar

1. Em `01_login.robot`, acrescente uma linha na tabela de `Login Errado É Recusado`.
2. Em `04_vendas.robot`, troque o `7` por `8` e rode. Veja o que a mensagem diz.
3. Em `03_produtos.robot`, escreva os testes de alterar e excluir produto. Use `02_usuarios.robot` como modelo.
4. A loja não deixa excluir um produto que está num carrinho. Escreva esse teste.
