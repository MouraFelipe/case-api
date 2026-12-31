# CASE API

API tests with **Robot Framework**, **RequestsLibrary** and **Postman**.

- **Robot Framework:** 29 tests. 21 check an online store, and 8 check that the tool itself fails when it should.
- **Postman:** a collection of 45 requests that covers the same store scenarios.

[![Tests](https://github.com/MouraFelipe/case-api/actions/workflows/testes.yml/badge.svg)](https://github.com/MouraFelipe/case-api/actions/workflows/testes.yml)

🇧🇷 [Leia em português](LEIAME.md)

## What a test looks like

```robotframework
Administradora Cadastra
    Entrar Como Administradora
    ${café}=             Novo Produto
    Enviar               POST    /produtos    corpo=${café}    espera=201
    ${id}=               Ler Da Resposta    _id
    Enviar               GET    /produtos/${id}    espera=200
    Resposta Deve Ter    &{café}
```

The administrator logs in, creates a product (`POST`, expects 201) and reads it back (`GET`, expects 200). The last line compares every field. A success message alone does not prove that the product was saved.

Test names are in Portuguese because the store, [ServeRest](https://github.com/ServeRest/ServeRest), is a Brazilian open source API made for practice.

## What is tested

| File | What it checks |
|---|---|
| `exemplos/loja/01_login.robot` | the right password works, wrong ones are refused |
| `exemplos/loja/02_usuarios.robot` | create, find, change and delete users, and required fields |
| `exemplos/loja/03_produtos.robot` | create, change and delete products, and what each user is allowed to do |
| `exemplos/loja/04_vendas.robot` | cart total, stock, and a product that is already in a cart |
| `tests/motor.robot` | the tool fails when it should |

## Three ways to write a test

| Style | Where to look |
|---|---|
| Step by step (keyword-driven) | `Senha Certa Entra` in `01_login.robot` |
| One test, many rows (data-driven) | `Login Errado É Recusado` in `01_login.robot` |
| Behaviour (Given, When, Then) | all of `04_vendas.robot` |

## The same store in Postman

The collection in [`postman/`](postman) logs in, creates, changes and deletes users and products, and follows a sale from the cart to the stock. At the end it deletes what it created.

To try it, you only need Postman:

1. Drag the three files in `postman/` into Postman.
2. Choose the `loja nuvem` environment, which is the public ServeRest server.
3. Run the collection.

**Why both?** Postman is good for exploring an API and for sharing a request. Robot Framework is better for regression: each test creates its own data, so it can run alone. In the collection, each request depends on the ones before it.

## How it helps

- **No error goes unnoticed.** Every request says which status it expects. Any other status fails the test.
- **Failures are easy to read.** For example: `POST /usuarios deveria responder 201, mas respondeu 400`.
- **Passwords and tokens stay out of the log.** A check on GitHub confirms it on every run.
- **Tests do not depend on each other.** Each file starts with an empty store, and each test creates its own data.

## Run it

You need [Python 3.10+](https://www.python.org/downloads/) and [Node 22+](https://nodejs.org/).

```
pip install -r requisitos.txt
npm ci
robot --outputdir resultados exemplos tests
```

On Windows you can double-click `rodar.bat`, which runs the 21 store tests.

To run the Postman collection without the Postman app, keep the store running in one terminal and use [Newman](https://github.com/postmanlabs/newman) in another:

```
npm run loja
npm run postman:local
```

On every change, GitHub runs all 29 Robot Framework tests on Linux, the store tests on Windows, and the Postman collection.

## Limits

The Robot Framework part only reads JSON answers with the fields at the top level, and it tests one API at a time.
