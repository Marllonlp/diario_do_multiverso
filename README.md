# Diário do Multiverso

Aplicativo Flutter para consultar personagens de *Rick and Morty* e manter um diário de fichas pessoais. Cada ficha associa um personagem a uma nota de 1 a 5 e a uma anotação do usuário.

## Capturas do aplicativo

| Explorar | Minhas fichas |
| --- | --- |
| ![Aba Explorar com os resultados da busca por Morty](./docs/imagens/explorar.png) | ![Aba Minhas fichas com Morty Smith, nota 4 de 5 e uma anotação](./docs/imagens/minhas-fichas.png) |
| Resultados da busca por `Morty` na API. | Ficha de exemplo salva no SQLite, com nota e anotação. |

## Problema e objetivo

Um catálogo facilita a consulta de personagens, mas o usuário pode querer guardar uma opinião que consiga consultar e revisar mais tarde. O objetivo do projeto é integrar a pesquisa em um catálogo público com o gerenciamento de fichas pessoais no próprio dispositivo.

## Metodologia

1. **Definição do escopo.** O aplicativo foi dividido em duas abas, **Explorar** e **Minhas fichas**, para atender aos requisitos de navegação, listagem, consumo da API e CRUD.
2. **Integração.** A camada de dados consulta a Rick and Morty API por HTTPS, converte o JSON em objetos Dart e usa a informação de paginação do servidor. O catálogo abre com a primeira página e permite buscar por nome ou carregar mais resultados.
3. **Persistência.** O SQLite armazena uma ficha por personagem, usando o identificador do catálogo como chave. A consulta ao catálogo usa a API. As operações de cadastro, leitura, edição e exclusão das fichas ocorrem no banco local.
4. **Verificação.** Os testes automatizados exercitam o fluxo da interface com respostas HTTP controladas e verificam a persistência com um arquivo SQLite real. O roteiro manual abaixo permite verificar o mesmo fluxo com a rede e o dispositivo.

## Arquitetura MVVM

| Camada | Responsabilidade | Código |
| --- | --- | --- |
| Model | Representar personagens e fichas, consultar a API e persistir os registros | [`lib/models`](lib/models), [`lib/data`](lib/data) |
| ViewModel | Gerenciar o estado da busca e das fichas com `ChangeNotifier`, disponibilizado por Provider | [`lib/view_models`](lib/view_models) |
| View | Exibir as abas, renderizar as listas com `ListView.builder` e coletar os dados com um formulário validado | [`lib/views`](lib/views) |

A API de catálogo é acessada por `GET /api/character/`. O parâmetro `name` filtra por nome e `page` identifica a página. A aba **Explorar** mostra estados de carregamento, erro e busca vazia. O formulário exige nota de 1 a 5, uma anotação de até 500 caracteres e rejeita anotações compostas apenas por espaços. A exclusão exige confirmação.

## Como executar

O projeto tem como alvo **Android** e foi desenvolvido com Flutter **3.50.2**. Use um emulador Android ou um aparelho com depuração USB habilitada. O catálogo e as imagens usam internet. As fichas armazenadas ficam disponíveis no dispositivo mesmo sem conexão.

Execute na raiz do repositório com o dispositivo conectado ou o emulador aberto.

```bash
flutter doctor
flutter pub get
flutter devices
flutter run
```

## Avaliação funcional

| Passo | Resultado esperado |
| --- | --- |
| Buscar `Morty` em **Explorar** | A lista exibe personagens que correspondem à busca. |
| Abrir um personagem e tentar salvar sem nota nem anotação | O formulário sinaliza os dois campos. |
| Preencher os campos e salvar | A ficha aparece em **Minhas fichas** com a nota e a anotação. |
| Abrir a ficha, alterar a anotação e salvar | A lista mostra a anotação atualizada. |
| Encerrar o processo do aplicativo e abri-lo novamente | A ficha reaparece com os dados editados. |
| Abrir a ficha, escolher excluir e confirmar | A ficha desaparece da lista. |

Os testes em [`test/`](test/) cobrem a busca na interface com uma resposta HTTP simulada, a validação do formulário, a criação, a edição e a exclusão. No teste de persistência, o banco é fechado e reaberto para conferir se a edição e a exclusão continuam registradas.

Na verificação local, os dois testes passaram e a análise estática terminou sem apontamentos. No emulador Android 11, a busca por `Morty` retornou personagens da API. A ficha criada apareceu na lista, a nota 5 persistiu após editar e reiniciar o aplicativo, e a exclusão deixou a lista vazia.

```bash
flutter analyze
flutter test
```

## Referências

- [Rick and Morty API — documentação de personagens](https://rickandmortyapi.com/documentation#character)
- [Flutter — guia de arquitetura](https://docs.flutter.dev/app-architecture/guide)
- [Provider — documentação](https://pub.dev/packages/provider)
- [sqflite — documentação](https://pub.dev/packages/sqflite)
