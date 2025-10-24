# README

## Setup
- Colocar as variaveis de ambiente no `.env.example`
- Para ligar o postgresql só usar o comando `docker compose up -d`
- Rodar o comando de `rails db:reset` para setar o banco de dados e linkar
- Colocar alguns dados de placeholder com `rails db:seed`
- Ligar o servidor com `rails s`

## Features

- [x] Autenticação com email e senha
- [x] Definição de tipos de materiais
- [x] Endpoint de busca com paginação
- [x] Permissões de acesso e modificação
- [x] Implementação de status de material
- [x] Colocar uuid
- [ ] Implementar endpoints com filtros


## Tests

- [ ] Teste de validação de autenticação
- [ ] Validação de dados
- [x] Funcionalidades de buscas
- [x] Consumo de api externa(OpenLibrary na criação de Books)
- [x] testar a api de video, articles, books e authors


## Docs

- [x] Documentar a API(Rotas, autenticação e exemplos de uso)
- [x] Ajeitar doc(principalmente permissões)

#### Obs
Adicionei o arquivo de json do insomnia que tava usando para testar apenas para referência, está com o nome de `Insomnia_2025-10-23.har` e adicionei o pdf com a especifiação
