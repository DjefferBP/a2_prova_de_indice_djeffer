# A2_prova_de_indice_djeffer

Prova A2 de índice (Paraná)

## Antes de começar a avaliar

Antes de começar a realmente avaliar, instalando o APK e importando o projeto veja esse README.md

 - O aplicativo contém somente os jsons que estavam localmente, então está o usuário padrão da plataforma **(operador)** e um cadastrado por mim **(djeffer)**. Para verificar senha, olhe o arquivo users.json, localizado em **assets/data/users.json**. Para realizar um cadastro de usuário novo, somente existe duas alternativas

### 1 - Cadastrar na sua base de dados, para que o aplicativo consiga acessar a API com os dados novos, assim conseguindo sempre ter os usuários atuais.
### 2 - Abrir a pasta localmente, e editar o arquivo users.json, com um novo usuário. Depois rodando o projeto localmente ou criando um APK atualizado, para as informações novas persistirem.

# PONTOS IMPORTANTES
- Ao fazer um cadastro de um usuário, seja na sua base de dados, ou localmente, tenha a certeza de manter a consistência de cadastro. Pois o App utiliza **TODAS AS CHAVES RELACIONADAS AO USUÁRIO**, portanto a ausência de uma sequer, **RESULTARÁ NO CRASH DO APP**.

#### Segue o exemplo que deve estar cadastrado:

  {
      "username": "seu_nome",
      "password": "sua_senha",
      "displayName": "seu_display"
  },

  - Este é o modelo, substitua as informações de exemplo pelas suas. Display name é o nome que o aplicativo **EXIBE**, portanto, pode haver nomes como por exemplo "Pedro Henrique", e o username, é a **CHAVE PARA REALIZAR O LOGIN**.
