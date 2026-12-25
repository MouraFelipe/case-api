*** Settings ***
Documentation    Cadastro de pessoas: cadastrar, buscar, alterar e excluir.
...
...              Depois de gravar, o teste sempre busca de novo. A mensagem de sucesso sozinha
...              não prova que gravou.
Resource         loja.resource
Suite Setup      Abrir A Loja
Suite Teardown   Fechar A Loja
Test Setup       Cadastrar A Carla
Test Tags        usuarios


*** Test Cases ***
Cadastro Fica Gravado
    [Documentation]    A preparação já cadastrou a Carla. Aqui o teste busca e confere a ficha inteira.
    Enviar               GET    /usuarios/${CARLA_ID}    espera=200
    Resposta Deve Ter    &{CARLA}

Buscar Pelo E-mail
    Enviar               GET    /usuarios?email=${CARLA.email}    espera=200
    Resposta Deve Ter    quantidade=${1}
    Lista Deve Ter       usuarios    _id=${CARLA_ID}    nome=Carla

Alterar
    Set To Dictionary    ${CARLA}    nome=Carla Souza
    Enviar               PUT    /usuarios/${CARLA_ID}    corpo=${CARLA}    espera=200
    Resposta Deve Ter    message=Registro alterado com sucesso
    Enviar               GET    /usuarios/${CARLA_ID}    espera=200
    Resposta Deve Ter    nome=Carla Souza

Excluir
    Enviar               DELETE    /usuarios/${CARLA_ID}    espera=200
    Resposta Deve Ter    message=Registro excluído com sucesso
    Enviar               GET    /usuarios/${CARLA_ID}    espera=400
    Resposta Deve Ter    message=Usuário não encontrado

E-mail Repetido É Recusado
    Enviar               POST    /usuarios    corpo=${CARLA}    espera=400
    Resposta Deve Ter    message=Este email já está sendo usado

Campo Obrigatório
    [Documentation]    Tira um campo de cada vez e confere o aviso.
    [Template]    Cadastro Sem O Campo É Recusado
    nome
    email
    password
    administrador


*** Keywords ***
Cadastrar A Carla
    [Documentation]    Cada teste ganha uma pessoa nova, para um não depender do outro.
    Começar Sem Login
    ${pessoa}=    Cadastrar Pessoa    Carla
    ${id}=        Ler Da Resposta    _id
    VAR    &{CARLA}       &{pessoa}    scope=TEST
    VAR    ${CARLA_ID}    ${id}        scope=TEST

Cadastro Sem O Campo É Recusado
    [Arguments]    ${campo}
    ${ficha}=    Copy Dictionary    ${CARLA}
    Remove From Dictionary    ${ficha}    ${campo}
    Enviar               POST    /usuarios    corpo=${ficha}    espera=400
    Resposta Deve Ter    ${campo}=${campo} é obrigatório
