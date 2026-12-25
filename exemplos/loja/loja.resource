*** Settings ***
Documentation    O que os testes da loja têm em comum.
...
...              A loja é o ServeRest, uma API de código aberto feita para estudar testes.
Resource         ../../case_api/case_api.resource
Library          OperatingSystem
Library          Process


*** Variables ***
# Troque na hora de rodar: --variable AMBIENTE:nuvem
${AMBIENTE}      local
&{ENDEREÇO}      local=http://localhost:3100    nuvem=https://serverest.dev
${SERVEREST}     ${CURDIR}/../../node_modules/serverest/src


*** Keywords ***
Abrir A Loja
    [Documentation]    Liga a loja no seu computador, vazia. Na nuvem ela já está ligada.
    IF    $AMBIENTE == 'nuvem'    RETURN
    Remove File    ${SERVEREST}/data/*.db
    TRY
        Start Process    node    ${SERVEREST}/server.js    --nodoc    --porta    3100
        ...    stdout=${OUTPUT DIR}/loja.log    stderr=STDOUT
        Wait Until Keyword Succeeds    20s    250ms    A Loja Deve Responder
    EXCEPT
        Fail    A loja não ligou. Confira se o Node 22 ou mais novo está instalado e se você já rodou “npm ci”.
    END

Fechar A Loja
    [Documentation]    Desliga a loja que o teste ligou.
    Terminate All Processes

A Loja Deve Responder
    Começar Sem Login
    Enviar    GET    /version    espera=200

Começar Sem Login
    [Documentation]    Abre uma conversa nova com a loja, sem o login do teste anterior.
    Abrir API    ${ENDEREÇO}[${AMBIENTE}]

Cadastrar Pessoa
    [Documentation]    Cadastra ${nome} com um e-mail que ninguém usou e devolve a ficha dela.
    [Arguments]    ${nome}    ${administrador}=false
    ${único}=    Generate Random String    12    [LOWER][NUMBERS]
    VAR    &{pessoa}
    ...    nome=${nome}
    ...    email=${único}@example.com
    ...    password=cafe123
    ...    administrador=${administrador}
    Enviar    POST    /usuarios    corpo=${pessoa}    espera=201
    RETURN    ${pessoa}

Entrar Como
    [Documentation]    Faz o login de ${pessoa} e usa o token dela nas próximas requisições.
    [Arguments]    ${pessoa}
    VAR    &{login}    email=${pessoa.email}    password=${pessoa.password}
    Enviar    POST    /login    corpo=${login}    espera=200
    Usar Cabeçalho    Authorization=${RESPOSTA.json()}[authorization]

Entrar Como Administradora
    [Documentation]    Só quem administra a loja mexe em produtos.
    ${ana}=    Cadastrar Pessoa    Ana    administrador=true
    Entrar Como    ${ana}

Entrar Como Cliente
    ${bia}=    Cadastrar Pessoa    Bia
    Entrar Como    ${bia}

Novo Produto
    [Documentation]    Monta a ficha de um produto com um nome que ninguém usou. Não cadastra.
    [Arguments]    ${preço}=${25}    ${quantidade}=${10}
    ${único}=    Generate Random String    12    [LOWER][NUMBERS]
    VAR    &{produto}
    ...    nome=Café ${único}
    ...    preco=${preço}
    ...    descricao=Torrado e moído
    ...    quantidade=${quantidade}
    RETURN    ${produto}
