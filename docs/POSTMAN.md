# Postman aprendido com este projeto

A coleção testa a mesma loja e os mesmos cenários dos testes em Robot Framework, com menos variações de dados. Quem já conhece uma das ferramentas pode usá-la para entender a outra.

## Primeira vez

1. Abra o [Postman](https://www.postman.com/downloads/) e arraste os três arquivos da pasta `postman` para dentro da janela.
2. No canto superior direito, escolha o ambiente **loja nuvem**. É a loja da internet, então não precisa instalar mais nada.
3. Na pasta `0. Preparar`, abra as quatro requisições, na ordem, e clique em **Send** em cada uma.
4. Faça o mesmo na pasta `4. Vendas`. Ela conta uma história inteira: cadastra o café, põe no carrinho, cancela e compra.
5. Selecione a coleção e clique em **Run**, para rodar as 45 requisições de uma vez.

Em cada requisição, olhe três lugares:

| Onde | O que mostra |
|---|---|
| **Body** | o que vai ser enviado |
| **Scripts > Post-response** | o que o teste confere |
| **Test Results**, na resposta | o que passou e o que reprovou |

**Apareceu 401 onde não devia?** O login vale por 10 minutos e deixa de valer depois que a pasta `5. Limpar` apaga as pessoas. Rode a `0. Preparar` de novo.

**Use só dados inventados.** Na loja da internet, qualquer pessoa vê o que está cadastrado, até a senha.

## O mesmo conceito nas duas ferramentas

| Para | No Postman | No Robot Framework |
|---|---|---|
| escolher a loja | ambiente `loja local` ou `loja nuvem` | `--variable AMBIENTE:nuvem` |
| preparar antes | pasta `0. Preparar` e **Scripts > Pre-request** | `Suite Setup` e `Test Setup` |
| conferir o status | `pm.response.to.have.status(201)` | `espera=201`, em `Enviar` |
| conferir a resposta | `pm.test` com `pm.expect` | `Resposta Deve Ter` |
| conferir os campos e os tipos de uma lista | `jsonSchema`, em `Buscar pelo e-mail` | não tem neste projeto |
| criar um dado que ninguém usou | `{{$guid}}` | `Generate Random String` |
| guardar um valor para depois | `pm.collectionVariables.set` | `Ler Da Resposta` |
| usar o valor guardado | `{{idCarla}}` | `${CARLA_ID}` |
| mandar o token | **Authorization** da pasta `3. Produtos` | `Usar Cabeçalho` |
| valer para todas as requisições | **Scripts** da coleção | a keyword `Enviar` |
| testar vários dados | arquivo CSV (exercício 4) | `[Template]` |
| limpar no fim | pasta `5. Limpar` | a loja local começa vazia a cada arquivo |

## Quando usar cada uma

- **Postman:** conhecer uma API nova, reproduzir um erro e passar a requisição pronta para outra pessoa.
- **Robot Framework:** regressão. Cada teste cria os próprios dados, então dá para rodar um só, em qualquer ordem. Na coleção, uma requisição depende da anterior: se o cadastro falha, as seguintes falham junto.

## Rodar no terminal

O [Newman](https://github.com/postmanlabs/newman) é o Postman sem a janela. É com ele que a coleção roda no GitHub a cada mudança.

| Para rodar | Comando |
|---|---|
| na loja da internet | `npm run postman:nuvem` |
| na loja do seu computador | `npm run postman:local`, com `npm run loja` aberto em outro terminal |

A loja do seu computador precisa do `npm ci` uma vez. O ambiente **loja local** do Postman usa essa mesma loja.

## Para experimentar

Rode a pasta `0. Preparar` antes de cada exercício.

1. **Veja uma falha.** Em `O carrinho soma R$ 75`, troque o `75` do script por `76` e rode a pasta `4. Vendas`. Leia a mensagem em **Test Results** e depois desfaça.
2. **Tempo de resposta.** Nos **Scripts** da coleção, crie um teste que reprova se a resposta demorar mais de 2 segundos. O tempo está em `pm.response.responseTime`.
3. **Um carrinho por pessoa.** Duplique `Cliente põe 3 no carrinho` e deixe a cópia logo depois da original. A loja tem que responder 400, com o aviso `Não é permitido ter mais de 1 carrinho`. Apague da cópia a linha que guarda o `idCarrinho`, senão ela estraga a requisição seguinte. É o exercício 6 do [APRENDER.md](APRENDER.md), agora no Postman.
4. **Vários dados, um teste.** Em `Senha errada é recusada`, troque `errada` por `{{senhaErrada}}`. Crie um arquivo CSV com a coluna `senhaErrada` e uma senha por linha, e rode a pasta `1. Login` com ele. É o mesmo que a tabela de `Login Errado É Recusado` faz no Robot Framework.

Para guardar no projeto o que você mudou, exporte a coleção do Postman por cima de `postman/loja.postman_collection.json`.
