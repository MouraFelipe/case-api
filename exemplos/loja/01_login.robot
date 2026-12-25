*** Settings ***
Documentation    Entrar na loja: quem tem cadastro entra, quem erra é recusado.
Resource         loja.resource
Suite Setup      Abrir A Loja
Suite Teardown   Fechar A Loja
Test Setup       Cadastrar A Ana
Test Tags        login


*** Test Cases ***
Senha Certa Entra
    [Documentation]    Estilo passo a passo: envia o login e confere a resposta.
    VAR                  &{login}    email=${ANA.email}    password=${ANA.password}
    Enviar               POST    /login    corpo=${login}    espera=200
    Resposta Deve Ter    message=Login realizado com sucesso

Login Errado É Recusado
    [Documentation]    Estilo tabela de dados: o mesmo teste, uma linha por caso.
    [Template]    Login Deve Ser Recusado
    # email                senha              espera    campo       aviso
    ${ANA.email}           errada             401       message     Email e/ou senha inválidos
    ${ANA.email}           CAFE123            401       message     Email e/ou senha inválidos
    ninguem@example.com    ${ANA.password}    401       message     Email e/ou senha inválidos
    ninguem                ${ANA.password}    400       email       email deve ser um email válido
    ${EMPTY}               ${ANA.password}    400       email       email não pode ficar em branco
    ${ANA.email}           ${EMPTY}           400       password    password não pode ficar em branco


*** Keywords ***
Cadastrar A Ana
    Começar Sem Login
    ${pessoa}=    Cadastrar Pessoa    Ana
    VAR    &{ANA}    &{pessoa}    scope=TEST

Login Deve Ser Recusado
    [Arguments]    ${email}    ${senha}    ${espera}    ${campo}    ${aviso}
    VAR                  &{login}    email=${email}    password=${senha}
    Enviar               POST    /login    corpo=${login}    espera=${espera}
    Resposta Deve Ter    ${campo}=${aviso}
