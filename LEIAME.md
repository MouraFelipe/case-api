# CASE API

Testes automáticos de API, com **Robot Framework** e **RequestsLibrary**. Você escreve o teste em frases curtas, o CASE API envia a requisição e confere a resposta.

Os mesmos cenários também estão numa coleção do **Postman**.

## Como é um teste

```robotframework
Administradora Cadastra
    Entrar Como Administradora
    ${café}=             Novo Produto
    Enviar               POST    /produtos    corpo=${café}    espera=201
    ${id}=               Ler Da Resposta    _id
    Enviar               GET    /produtos/${id}    espera=200
    Resposta Deve Ter    &{café}
```

O teste cadastra e depois busca de novo. A mensagem de sucesso sozinha não prova que gravou.

## O que ele faz

- **Não deixa erro passar.** Toda requisição diz o status que espera. Se vier outro, o teste reprova.
- **Explica a falha:**
  - `POST /usuarios deveria responder 201, mas respondeu 400: {"message": "Este email já está sendo usado"}`
  - `O campo “preco” veio diferente: 25 (integer) != 25 (string)`
  - `A API não respondeu a GET /usuarios. Ela está ligada?`
- **Esconde senha e token** das requisições no log.
- **Liga a loja de exemplo sozinho**, vazia, a cada arquivo de teste.

## Rodar o exemplo

Você precisa de [Python 3.10 ou mais novo](https://www.python.org/downloads/) e [Node 22 ou mais novo](https://nodejs.org/).

No Windows, dê dois cliques em **`rodar.bat`**. Na primeira vez ele prepara tudo; depois, só roda e abre o resultado.

Ou pelo terminal:

```
pip install -r requisitos.txt
npm ci
robot --outputdir resultados exemplos
```

| Para rodar | Comando |
|---|---|
| só as vendas | `rodar.bat --include vendas` |
| só um teste | `rodar.bat --test "Não Vende Mais Do Que Tem"` |
| na loja da internet, sem Node | `rodar.bat --variable AMBIENTE:nuvem` |
| pelo celular | GitHub > Actions > Testes > Run workflow |

## O que já é testado

A loja de exemplo é o [ServeRest](https://github.com/ServeRest/ServeRest), uma API brasileira de código aberto, feita para estudar testes.

| Arquivo | O que confere |
|---|---|
| `01_login` | senha certa entra, senha errada não |
| `02_usuarios` | cadastrar, buscar, alterar, excluir e campos obrigatórios |
| `03_produtos` | cadastrar, alterar e excluir, e o que cada pessoa pode fazer |
| `04_vendas` | total do carrinho, estoque e produto preso em um carrinho |
| `tests/motor` | que o próprio CASE API reprova quando deve |

## A mesma loja no Postman

A pasta `postman` tem uma coleção de 45 requisições com os mesmos cenários: login, usuários, produtos e vendas. No fim, ela apaga o que criou.

1. Arraste os três arquivos da pasta para dentro do [Postman](https://www.postman.com/downloads/).
2. Escolha o ambiente **loja nuvem**, que é a loja da internet.
3. Rode a coleção.

O guia [POSTMAN.md](docs/POSTMAN.md) explica cada parte, compara com o Robot Framework e traz quatro exercícios.

A cada mudança, o GitHub roda os 29 testes no Linux, os da loja no Windows e a coleção do Postman.

## Testar a sua API

1. Copie a pasta `exemplos/loja` e troque o endereço em `loja.resource`.
2. Troque a rota de login e as fichas pelas da sua API.
3. Escreva os testes usando os da loja como modelo.

| Ação | Para que serve |
|---|---|
| `Enviar    POST    /rota    corpo=${ficha}    espera=201` | envia e confere o status |
| `Resposta Deve Ter    campo=valor` | confere campos da resposta |
| `Lista Deve Ter    usuarios    nome=Ana` | procura um item numa lista |
| `Ler Da Resposta    _id` | guarda um valor para o próximo passo |
| `Usar Cabeçalho    Authorization=...` | manda token ou chave em tudo |

Número se escreve `${25}`. Só `25` é texto, e o teste avisa a diferença.

## Como está organizado

```
case_api/case_api.resource   as ações, que servem para qualquer API
exemplos/loja/
  loja.resource              ligar a loja, cadastrar e entrar
  *.robot                    os testes
postman/                     a coleção do Postman e os ambientes local e nuvem
tests/motor.robot            prova que o CASE API reprova quando deve
docs/APRENDER.md             cada conceito de Robot Framework e onde ele aparece aqui
docs/POSTMAN.md              o mesmo para o Postman, com exercícios
```

## Limites de hoje

- Só respostas em JSON, com os campos na raiz. Lista na raiz e campo dentro de campo ainda não.
- Uma API por vez.
