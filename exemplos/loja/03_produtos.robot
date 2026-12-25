*** Settings ***
Documentation    Cadastro de produtos: o que cada pessoa pode fazer.
Resource         loja.resource
Suite Setup      Abrir A Loja
Suite Teardown   Fechar A Loja
Test Setup       Começar Sem Login
Test Tags        produtos


*** Test Cases ***
Administradora Cadastra
    Entrar Como Administradora
    ${café}=             Novo Produto
    Enviar               POST    /produtos    corpo=${café}    espera=201
    ${id}=               Ler Da Resposta    _id
    Enviar               GET    /produtos/${id}    espera=200
    Resposta Deve Ter    &{café}

Sem Login Não Cadastra
    ${café}=             Novo Produto
    Enviar               POST    /produtos    corpo=${café}    espera=401
    Resposta Deve Ter    message=Token de acesso ausente, inválido, expirado ou usuário do token não existe mais

Cliente Não Cadastra
    Entrar Como Cliente
    ${café}=             Novo Produto
    Enviar               POST    /produtos    corpo=${café}    espera=403
    Resposta Deve Ter    message=Rota exclusiva para administradores

Nome Repetido É Recusado
    Entrar Como Administradora
    ${café}=             Novo Produto
    Enviar               POST    /produtos    corpo=${café}    espera=201
    Enviar               POST    /produtos    corpo=${café}    espera=400
    Resposta Deve Ter    message=Já existe produto com esse nome

Preço Inválido É Recusado
    [Documentation]    Um teste, vários dados: cada linha é um preço.
    [Setup]       Run Keywords    Começar Sem Login    AND    Entrar Como Administradora
    [Template]    Preço Deve Ser Recusado
    # preço      aviso
    ${0}         preco deve ser um número positivo
    ${-5}        preco deve ser um número positivo
    ${25.9}      preco deve ser um inteiro
    ${EMPTY}     preco deve ser um número


*** Keywords ***
Preço Deve Ser Recusado
    [Arguments]    ${preço}    ${aviso}
    ${café}=             Novo Produto    preço=${preço}
    Enviar               POST    /produtos    corpo=${café}    espera=400
    Resposta Deve Ter    preco=${aviso}
