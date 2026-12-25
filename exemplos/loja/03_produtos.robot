*** Settings ***
Documentation    Cadastro de produtos: cadastrar, alterar, excluir e o que cada pessoa pode fazer.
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

Administradora Altera
    [Documentation]    Muda o preço e busca de novo, para provar que gravou e que o resto da ficha não mudou.
    Cadastrar Um Café
    Set To Dictionary    ${CAFÉ}    preco=${30}
    Enviar               PUT    /produtos/${CAFÉ_ID}    corpo=${CAFÉ}    espera=200
    Resposta Deve Ter    message=Registro alterado com sucesso
    Enviar               GET    /produtos/${CAFÉ_ID}    espera=200
    Resposta Deve Ter    &{CAFÉ}

Administradora Exclui
    Cadastrar Um Café
    Enviar               DELETE    /produtos/${CAFÉ_ID}    espera=200
    Resposta Deve Ter    message=Registro excluído com sucesso
    Enviar               GET    /produtos/${CAFÉ_ID}    espera=400
    Resposta Deve Ter    message=Produto não encontrado

Cliente Não Altera Nem Exclui
    [Documentation]    Depois das duas recusas, o café tem que continuar igual.
    Cadastrar Um Café
    Entrar Como Cliente
    ${barato}=           Copy Dictionary    ${CAFÉ}
    Set To Dictionary    ${barato}    preco=${1}
    Enviar               PUT    /produtos/${CAFÉ_ID}    corpo=${barato}    espera=403
    Enviar               DELETE    /produtos/${CAFÉ_ID}    espera=403
    Enviar               GET    /produtos/${CAFÉ_ID}    espera=200
    Resposta Deve Ter    &{CAFÉ}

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
Cadastrar Um Café
    [Documentation]    Entra como administradora, cadastra um café e guarda a ficha e o código dele.
    Entrar Como Administradora
    ${ficha}=    Novo Produto
    Enviar       POST    /produtos    corpo=${ficha}    espera=201
    ${id}=       Ler Da Resposta    _id
    VAR    &{CAFÉ}       &{ficha}    scope=TEST
    VAR    ${CAFÉ_ID}    ${id}       scope=TEST

Preço Deve Ser Recusado
    [Arguments]    ${preço}    ${aviso}
    ${café}=             Novo Produto    preço=${preço}
    Enviar               POST    /produtos    corpo=${café}    espera=400
    Resposta Deve Ter    preco=${aviso}
