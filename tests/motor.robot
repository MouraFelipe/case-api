*** Settings ***
Documentation    Prova que o CASE API reprova quando deve.
...
...              Um teste que nunca reprova não protege ninguém.
Resource         ../exemplos/loja/loja.resource
Suite Setup      Abrir A Loja
Suite Teardown   Fechar A Loja
Test Setup       Começar Sem Login
Test Tags        motor


*** Test Cases ***
Status Diferente Reprova
    VAR    &{nada}
    Run Keyword And Expect Error
    ...    POST /usuarios deveria responder 201, mas respondeu 400: *nome é obrigatório*
    ...    Enviar    POST    /usuarios    corpo=${nada}    espera=201

Campo Que Não Veio Reprova
    Enviar    GET    /version    espera=200
    Run Keyword And Expect Error
    ...    A resposta não tem o campo “nome”.
    ...    Resposta Deve Ter    nome=Ana

Valor Diferente Reprova
    Enviar    GET    /version    espera=200
    Run Keyword And Expect Error
    ...    O campo “version” veio diferente: * != 0.0.0
    ...    Resposta Deve Ter    version=0.0.0

Número Escrito Como Texto Reprova
    [Documentation]    O preço vem como número. Comparar com o texto "25" esconderia um erro da API.
    Entrar Como Administradora
    ${café}=    Novo Produto    preço=${25}
    Enviar      POST    /produtos    corpo=${café}    espera=201
    ${id}=      Ler Da Resposta    _id
    Enviar      GET    /produtos/${id}    espera=200
    Run Keyword And Expect Error
    ...    O campo “preco” veio diferente: 25 (integer) != 25 (string)
    ...    Resposta Deve Ter    preco=25

Lista Sem O Item Reprova
    Cadastrar Pessoa    Ana
    Enviar    GET    /usuarios    espera=200
    Lista Deve Ter    usuarios    nome=Ana
    Run Keyword And Expect Error
    ...    Nenhum item de “usuarios” tem {'nome': 'Ninguém Mesmo'}.
    ...    Lista Deve Ter    usuarios    nome=Ninguém Mesmo

Conferência Vazia Reprova
    Enviar    GET    /version    espera=200
    Run Keyword And Expect Error    Diga o que a resposta deve ter.    Resposta Deve Ter
    Run Keyword And Expect Error    Diga o que o item da lista deve ter.    Lista Deve Ter    usuarios

Página No Lugar Do JSON É Explicada
    Enviar    GET    /    espera=200
    Run Keyword And Expect Error
    ...    A resposta não é JSON. Ela começa com: <!doctype html>*
    ...    Resposta Deve Ter    nome=Ana

API Desligada É Explicada
    Abrir API    http://localhost:9
    Run Keyword And Expect Error
    ...    A API não respondeu a GET /usuarios. Ela está ligada?
    ...    Enviar    GET    /usuarios    espera=200
