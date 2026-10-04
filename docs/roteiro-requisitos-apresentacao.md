# Roteiro de apresentação dos requisitos

Este documento relaciona os requisitos da atividade às telas que devem ser
demonstradas ao professor no aplicativo **Adota Aí**.

## Ordem recomendada para a demonstração

1. Abrir a tela inicial.
2. Acessar **Ver todos os animais**.
3. Demonstrar a lista, a busca, os filtros e os detalhes de um animal.
4. Abrir **Quero adotar** em um animal disponível.
5. Demonstrar a tela de autenticação com o login fictício preenchido.
6. Abrir o formulário de interesse de adoção.
7. Demonstrar os campos, seletores, switches, slider, checkbox e envio.
8. Voltar à tela inicial pelo menu lateral.
9. Abrir **Cadastrar animal para adoção**.
10. Demonstrar o formulário de cadastro do animal e sua confirmação.

---

## 1. Coleta de Informações

### Tela principal a explicar

**Tela de interesse em adoção**

Arquivo:

- `lib/screens/adoption_interest_screen.dart`

Essa é a melhor tela para demonstrar o requisito porque coleta dados pessoais e
informações sobre a situação do possível adotante.

### Elementos que devem ser apresentados

- `TextFormField`:
  - nome completo;
  - telefone/WhatsApp;
  - endereço;
  - motivo para adotar.
- Seletor de tipo de moradia:
  - casa;
  - apartamento.
- `Switch`:
  - condomínio permite animais;
  - aceitar contato pelo WhatsApp.
- Seletor de resposta sim/não:
  - se a pessoa já teve outros animais.
- `Slider`:
  - quantidade de horas que a pessoa fica em casa.
- `Checkbox`:
  - aceite do termo de adoção responsável.
- `ElevatedButton`:
  - enviar interesse.
- `OutlinedButton` e `TextButton`:
  - revisar ou voltar.

### Como explicar ao professor

> Esta tela coleta informações do usuário para que o abrigo possa avaliar o
> interesse na adoção. Ela não usa somente campos de texto: também possui
> seletores, switches, slider, checkbox e botões de confirmação.

### Tela alternativa

Também pode ser demonstrada a tela de cadastro de animal:

- `lib/screens/register_pet_screen.dart`

Ela contém:

- campos de texto;
- seleção do tipo de animal;
- seleção de porte;
- slider de nível de energia;
- checkbox de animal vacinado;
- checkbox de animal castrado;
- switch para destacar o animal;
- botão de cadastro.

---

## 2. Interação com Usuários

### Telas principais a explicar

Podem ser demonstradas três formas de interação:

#### Autenticação

Arquivo:

- `lib/screens/auth_screen.dart`

Ao tentar entrar ou criar uma conta sem preencher corretamente os dados, a
interface exibe mensagens de validação. Ao enviar o formulário, exibe um
`SnackBar` informando:

- conta criada com sucesso; ou
- login realizado.

O botão de recuperação de senha também exibe um `SnackBar` demonstrativo.

#### Interesse de adoção

Arquivo:

- `lib/screens/adoption_interest_screen.dart`

Ao clicar em **Enviar interesse**, a tela mostra um `BottomSheet` de confirmação
antes de concluir o fluxo. Se dados obrigatórios não forem informados, a tela
exibe mensagens com `SnackBar`.

#### Cadastro de animal

Arquivo:

- `lib/screens/register_pet_screen.dart`

Ao clicar em **Cadastrar animal**, a aplicação exibe um `Dialog` perguntando se
o usuário deseja confirmar o cadastro. O usuário pode escolher entre:

- revisar;
- cadastrar.

### Como explicar ao professor

> A aplicação informa o usuário sobre eventos importantes usando SnackBars,
> BottomSheets e Dialogs. As mensagens aparecem em validações, confirmações de
> envio, login e cadastro.

### Evidências rápidas

| Evento | Componente | Tela |
|---|---|---|
| Login ou cadastro concluído | `SnackBar` | Autenticação |
| Senha esquecida | `SnackBar` | Autenticação |
| Interesse será enviado | `BottomSheet` | Interesse de adoção |
| Campo obrigatório ausente | `SnackBar` | Interesse/cadastro |
| Cadastro será concluído | `Dialog` | Cadastro de animal |
| Cadastro concluído | Tela de confirmação | Cadastro de animal |

---

## 3. Mostrando Dados ou Opções

### Tela obrigatória a explicar

**Tela de listagem de animais**

Arquivo:

- `lib/screens/pets_list_screen.dart`

Essa tela possui uma `ListView.builder` diretamente no `body` do `Scaffold`.
Portanto, a lista não está apenas dentro do `NavigationDrawer`.

### O que a lista apresenta

- cards de animais disponíveis;
- nome;
- raça;
- idade;
- porte;
- descrição;
- status de adoção;
- botão de adoção;
- imagem do animal;
- abertura dos detalhes em um `BottomSheet`.

### Opções interativas da tela

- busca por nome ou raça;
- filtro por tipo;
- filtro por porte;
- filtro por status;
- botão para limpar filtros;
- abertura dos detalhes de cada animal.

### Como explicar ao professor

> Esta tela usa uma ListView.builder para mostrar uma lista de animais. Cada
> item é um card clicável com dados do animal e ações. A tela também possui
> busca e filtros para alterar os elementos apresentados.

### Evidência no código

```dart
body: ListView.builder(
  itemCount: itemCount,
  itemBuilder: (context, index) {
    ...
    return PetCard(pet: pets[index - 1]);
  },
),
```

---

## 4. Navegação

### Mecanismo utilizado

**Navigation Drawer**

O menu lateral é implementado em:

- `lib/widgets/common.dart`

O componente reutilizável é `AppNavigationDrawer`.

### Opções do menu

- **Início**
  - abre a tela inicial.
- **Ver animais**
  - abre a lista de animais.
- **Quero adotar**
  - abre a autenticação no modo adotante.
- **Cadastrar animal**
  - abre a autenticação no modo abrigo/ONG.
- **Entrar / Criar conta**
  - abre a tela de autenticação sem papel pré-selecionado.

### Telas que disponibilizam o drawer

- tela inicial;
- lista de animais;
- autenticação;
- interesse de adoção;
- cadastro de animal;
- confirmação.

Nas telas que não possuem `AppBar`, o botão de menu é exibido por meio do
componente `AppMenuButton`.

### Como explicar ao professor

> A navegação principal da aplicação é feita por um NavigationDrawer. Ele está
> disponível nas telas principais e permite acessar as áreas de início, animais,
> autenticação, adoção e cadastro. As telas de formulário também possuem botão
> de voltar e podem ser acessadas pelo fluxo correspondente.

### Rotas principais

As rotas são centralizadas em:

- `lib/routes.dart`

Rotas disponíveis:

| Rota | Tela |
|---|---|
| `/` | Tela inicial |
| `/pets` | Lista de animais |
| `/auth` | Login e cadastro |
| `/interest` | Interesse em adoção |
| `/register-pet` | Cadastro de animal |
| `/confirmation` | Confirmação |

---

## Resumo para falar na apresentação

| Requisito | Tela principal | Evidência |
|---|---|---|
| Coleta de informações | Interesse de adoção | `TextFormField`, `Switch`, `Slider`, `Checkbox`, seletores e botões |
| Interação com usuários | Autenticação, adoção e cadastro | `SnackBar`, `BottomSheet`, `Dialog` e confirmação |
| Mostrando dados/opções | Lista de animais | `ListView.builder` com cards clicáveis, busca e filtros |
| Navegação | Todas as telas principais | `NavigationDrawer`, botão voltar e rotas nomeadas |

## Observação importante

Para demonstrar a coleta de informações, é melhor abrir o formulário de
interesse de adoção ou o formulário de cadastro de animal, e não apenas a tela
de login. Essas telas exibem a maior variedade de componentes exigida pela
atividade.
