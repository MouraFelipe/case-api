*** Settings ***
Documentation    As ações do CASE API: enviar uma requisição e conferir a resposta.
...
...              Servem para qualquer API que responda em JSON. A última resposta fica
...              guardada em ${RESPOSTA}, e as conferências olham sempre para ela.
Library          Collections
Library          RequestsLibrary
Library          String


*** Variables ***
# Campos que viram *** no log das requisições. Separe com |
${SEGREDOS}      password|senha|token|authorization|secret|api_key


*** Keywords ***
Abrir API
    [Documentation]    Guarda o endereço da API e começa sem login. As rotas são somadas a ele.
    [Arguments]    ${endereço}
    Create Session    api    ${endereço}    timeout=10    max_retries=0    verify=${True}

Usar Cabeçalho
    [Documentation]    Manda ${cabeçalhos} em todas as próximas requisições. Serve para token e chave de API.
    [Arguments]    &{cabeçalhos}
    Update Session    api    headers=${cabeçalhos}

Enviar
    [Documentation]    Envia ${método} ${rota} e confere se a API respondeu ${espera}.
    ...
    ...    O ``espera`` é obrigatório: assim, um erro da API nunca passa despercebido.
    [Arguments]    ${método}    ${rota}    @{}    ${espera: int}    ${corpo}=${None}
    # A RequestsLibrary escreve senha e token no log. Por isso ele fica desligado neste trecho.
    ${nível}=    Set Log Level    NONE
    TRY
        ${resposta}=    Run Keyword    ${método} On Session    api    ${rota}    json=${corpo}    expected_status=any
        ${enviado}=     Evaluate    json.dumps($corpo, ensure_ascii=False, indent=2) if $corpo is not None else ''
        ${enviado}=     Esconder Segredos    ${enviado}
        ${recebido}=    Esconder Segredos    ${resposta.text}
    EXCEPT    ConnectionError:*    ConnectTimeout:*    ReadTimeout:*    type=GLOB
        Fail    A API não respondeu a ${método} ${rota}. Ela está ligada?
    FINALLY
        Set Log Level    ${nível}
    END
    Log    ${método} ${resposta.url}\n${enviado}
    Log    Respondeu ${resposta.status_code}\n${recebido}
    VAR    ${RESPOSTA}    ${resposta}    scope=TEST
    IF    $resposta.status_code != $espera
        Fail    ${método} ${rota} deveria responder ${espera}, mas respondeu ${resposta.status_code}: ${recebido}
    END

Resposta Deve Ter
    [Documentation]    Confere se a resposta tem ${esperado}. Campo a mais não atrapalha.
    [Arguments]    &{esperado}
    Should Not Be Empty    ${esperado}    Diga o que a resposta deve ter.
    FOR    ${campo}    ${valor}    IN    &{esperado}
        Campo Deve Existir    ${campo}
        Should Be Equal    ${RESPOSTA.json()}[${campo}]    ${valor}    O campo “${campo}” veio diferente
    END

Lista Deve Ter
    [Documentation]    Confere se algum item da lista ${lista} tem ${esperado}.
    [Arguments]    ${lista}    &{esperado}
    Should Not Be Empty    ${esperado}    Diga o que o item da lista deve ter.
    Campo Deve Existir    ${lista}
    FOR    ${item}    IN    @{RESPOSTA.json()}[${lista}]
        IF    $esperado.items() <= $item.items()    RETURN
    END
    Fail    Nenhum item de “${lista}” tem ${esperado}.

Ler Da Resposta
    [Documentation]    Devolve o valor de ${campo}, para usar no próximo passo.
    ...
    ...    O valor aparece no log. Para token, use ``Usar Cabeçalho``.
    [Arguments]    ${campo}
    Campo Deve Existir    ${campo}
    RETURN    ${RESPOSTA.json()}[${campo}]

Campo Deve Existir
    [Tags]    robot:private
    [Arguments]    ${campo}
    TRY
        Evaluate    $RESPOSTA.json()
    EXCEPT
        Fail    A resposta não é JSON. Ela começa com: ${RESPOSTA.text}[:60]
    END
    Dictionary Should Contain Key    ${RESPOSTA.json()}    ${campo}    A resposta não tem o campo “${campo}”.

Esconder Segredos
    [Tags]    robot:private
    [Arguments]    ${texto}
    ${texto}=    Replace String Using Regexp    ${texto}
    ...    ("(?:${SEGREDOS})"\\s*:\\s*)"[^"]*"    \\1"***"    flags=IGNORECASE
    RETURN    ${texto}
