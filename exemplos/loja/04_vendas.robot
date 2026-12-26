Language: pt-BR

*** Settings ***
Documentation    Vendas: o carrinho, o total e o estoque.
...
...              Escrito no estilo comportamento: cada teste lê como uma frase.
Resource         loja.resource
Suite Setup      Abrir A Loja
Suite Teardown   Fechar A Loja
Test Setup       Começar Sem Login
Test Tags        vendas


*** Test Cases ***
O Carrinho Soma Os Itens
    Dado que a loja tem "10" cafés a "25" reais
    Quando a cliente põe "3" cafés no carrinho
    Então o carrinho soma "75" reais

Compra Concluída Baixa O Estoque
    Dado que a loja tem "10" cafés a "25" reais
    Quando a cliente põe "3" cafés no carrinho
    E conclui a compra
    Então o estoque fica com "7" cafés

Compra Cancelada Devolve O Estoque
    Dado que a loja tem "10" cafés a "25" reais
    Quando a cliente põe "3" cafés no carrinho
    E cancela a compra
    Então o estoque fica com "10" cafés

Não Vende Mais Do Que Tem
    Dado que a loja tem "2" cafés a "25" reais
    Quando a cliente tenta pôr "3" cafés no carrinho
    Então a loja avisa "Produto não possui quantidade suficiente"
    E o estoque fica com "2" cafés

Produto No Carrinho Não É Excluído
    Dado que a loja tem "10" cafés a "25" reais
    Quando a cliente põe "3" cafés no carrinho
    E a administradora tenta excluir o café
    Então a loja avisa "Não é permitido excluir produto que faz parte de carrinho"
    E o estoque fica com "7" cafés


*** Keywords ***
Que a loja tem "${quantidade: int}" cafés a "${preço: int}" reais
    Entrar Como Administradora
    ${café}=    Novo Produto    ${preço}    ${quantidade}
    Enviar      POST    /produtos    corpo=${café}    espera=201
    ${id}=      Ler Da Resposta    _id
    VAR    ${CAFÉ}    ${id}    scope=TEST

A cliente põe "${quantidade: int}" cafés no carrinho
    Entrar Como Cliente
    Pôr No Carrinho    ${quantidade}    espera=201
    ${id}=    Ler Da Resposta    _id
    VAR    ${CARRINHO}    ${id}    scope=TEST

A cliente tenta pôr "${quantidade: int}" cafés no carrinho
    Entrar Como Cliente
    Pôr No Carrinho    ${quantidade}    espera=400

Pôr No Carrinho
    [Arguments]    ${quantidade}    ${espera}
    VAR    &{item}       idProduto=${CAFÉ}    quantidade=${quantidade}
    VAR    @{itens}      ${item}
    VAR    &{pedido}     produtos=${itens}
    Enviar    POST    /carrinhos    corpo=${pedido}    espera=${espera}

Conclui a compra
    Enviar    DELETE    /carrinhos/concluir-compra    espera=200

Cancela a compra
    Enviar    DELETE    /carrinhos/cancelar-compra    espera=200

A administradora tenta excluir o café
    Entrar Como Administradora
    Enviar    DELETE    /produtos/${CAFÉ}    espera=400

O carrinho soma "${total: int}" reais
    Enviar               GET    /carrinhos/${CARRINHO}    espera=200
    Resposta Deve Ter    precoTotal=${total}

O estoque fica com "${quantidade: int}" cafés
    Enviar               GET    /produtos/${CAFÉ}    espera=200
    Resposta Deve Ter    quantidade=${quantidade}

A loja avisa "${texto}"
    Resposta Deve Ter    message=${texto}
