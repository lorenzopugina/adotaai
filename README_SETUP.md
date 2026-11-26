# Adota Aí — Setup e resumo do Trabalho 2

App Flutter de adoção de pets. Abrigos/ONGs cadastram animais; adotantes
navegam e demonstram interesse. Backend: **Firebase (plano gratuito Spark)**.

---

## 1. O que mudou em relação ao front-end do Trabalho 1

| Antes | Agora |
|---|---|
| `AppSession` (login fictício) e credenciais demo preenchidas | **Firebase Authentication** (e-mail/senha) de verdade |
| `mockPets` (lista fixa no código) | Animais no **Cloud Firestore**, lista em tempo real |
| Botões só visuais | Cadastrar, **editar**, **excluir**, mudar status, enviar/cancelar interesse |
| Sem foto real | Foto escolhida na galeria → reduzida → **base64 no Firestore** |
| — | Nova tela privada **Minha conta** (muda conforme o perfil) |

Mantidos: layout, tema, `NavigationDrawer`, bloqueio de botões por perfil
(abrigo não adota / adotante não cadastra animal).

---

## 2. Arquitetura em 3 camadas (exigência do enunciado)

```
lib/
├── screens/ widgets/ theme/   →  INTERFACE GRÁFICA  (só desenha e dispara eventos)
├── bloc/                      →  BLOC               (eventos, estados e regras)
│     auth_bloc.dart  pets_bloc.dart  interest_bloc.dart
├── data/                      →  DATA PROVIDER      (ÚNICO lugar que fala com o Firebase)
│     auth_provider.dart  pet_provider.dart  interest_provider.dart
├── models/                    →  classes de dados puras (AppUser, Pet, Interest)
├── main.dart                  →  monta as 3 camadas (RepositoryProvider → BlocProvider → MaterialApp)
└── firebase_options.dart      →  gerado pelo `flutterfire configure`
```

Fluxo de exemplo (cadastrar animal):
`RegisterPetScreen` → `PetsBloc.add(PetSaved(pet))` → `PetProvider.add()` → Firestore
→ o `watchAll()` (stream) avisa o `PetsBloc` → o `PetsBloc` emite novo estado → as listas se atualizam sozinhas.

> A tela **nunca** importa `cloud_firestore` / `firebase_auth`. Isso deixa a separação nítida na apresentação.

---

## 3. Como cada requisito do enunciado foi atendido

| Requisito | Onde |
|---|---|
| **Navegação** | `NavigationDrawer` + AppBar + botões; rotas nomeadas em `main.dart` |
| **Internet** | Firebase Auth + Cloud Firestore (nuvem). Envia: cadastro/login, animais, interesses. Recebe: lista de animais em tempo real, perfil do usuário |
| **Armazenamento** | Firestore, coleções `users`, `pets`, `interests` (persistente, visível no console web) |
| **Autenticação** | Firebase Auth. Telas privadas via `AuthGuard`: Cadastrar animal (só abrigo), Interesse (só adotante), Minha conta. Cada usuário vê coisas diferentes |
| **Listagem de dados** | `PetsListScreen` (`ListView.builder`) com foto do animal + busca e filtros. Também em Minha conta |
| **Imagens com sentido** | Foto real de cada animal; sem foto, mostra o emoji do **tipo** (🐶🐱🐰🐦) — nunca a mesma imagem para todos |
| **Três camadas** | Seção 2 |
| **Produto finalizado (CRUD)** | Animais: criar / listar / **editar** / **excluir** / mudar status. Interesses: criar / listar / **cancelar** |

Coleta de Informações e Interação com o Usuário (Trabalho 1) continuam: formulários com
TextFormField, Slider, Switch, Checkbox, cards de seleção, Dropdown; AlertDialog, BottomSheet e SnackBar.

---

## 4. Setup (≈15 min, uma vez só)

### 4.1 Pré-requisitos
- Flutter funcionando (você já tem).
- **Node.js** instalado (https://nodejs.org) — necessário para o Firebase CLI.
- Conta Google.

### 4.2 Criar o projeto no Firebase (grátis)
1. Acesse https://console.firebase.google.com → **Adicionar projeto** → nome `adotaai` → pode desativar o Google Analytics → Criar.
2. **Authentication** → *Vamos Começar* → aba *Método de login* → **E-mail/senha** → Ativar → Salvar.
3. **Firestore Database** → *Criar banco de dados* → escolha um local (ex.: `southamerica-east1`) → **Modo de produção** → Criar.
4. Ainda no Firestore, aba **Regras** → apague tudo → cole o conteúdo do arquivo **`firestore.rules`** deste projeto → **Publicar**.

### 4.3 Ligar o app ao Firebase
No terminal, na pasta do projeto:

```bash
npm install -g firebase-tools
dart pub global activate flutterfire_cli
firebase login
 - diz não pra tudo e loga com o mesmo login q vc logou e criou as coisas no firebase
dart pub global run flutterfire_cli:flutterfire configure
```
- escolha o projeto `adotaai` e marque as plataformas que você usa (**web** e **android** são as mais simples).
- Isso **gera/substitui `lib/firebase_options.dart`**.
- eu dei sim no override, espero q n de caca

### 4.4 Dependências e execução
```bash
flutter pub get
flutter run -d chrome        # mais simples para testar
# ou: flutter run            # emulador/celular Android
```

> O `pubspec.yaml` deste zip usa `any` nas dependências novas (`firebase_core`, `firebase_auth`,
> `cloud_firestore`, `flutter_bloc`, `image_picker`) para o Flutter escolher as versões
> compatíveis com o seu SDK. Se preferir fixar: `flutter pub add firebase_core firebase_auth cloud_firestore flutter_bloc image_picker`.

> Se seu projeto local não tem as pastas `android/` / `web/` (o zip enviado não tinha),
> rode `flutter create .` uma vez antes do `flutterfire configure`.

---

## 5. Roteiro de teste (e de demonstração)

1. **Criar conta de Abrigo/ONG** (Entrar → Criar conta → Abrigo/ONG).
2. **Cadastrar animal** (com foto e "Destacar na página inicial" ligado). Aparece a tela de confirmação.
3. Abra o **console do Firebase → Firestore**: mostre as coleções `users` e `pets` com o documento criado (**obrigatório na apresentação**).
4. **Minha conta → Meus animais**: edite o animal, mude o status, (opcional) exclua outro.
5. **Sair** e **criar conta de Adotante** (outro e-mail; em navegador, use janela anônima se quiser as duas logadas ao mesmo tempo).
6. Na lista, **Quero adotar** → preencha → confirme no BottomSheet. Mostre `interests` no console.
7. **Minha conta → Meus interesses**: veja o interesse e teste **Cancelar**.
8. Entre de novo como abrigo → aba **Interesses recebidos**: o interesse aparece com os dados do adotante.

---

## 6. Decisão sobre imagens (base64 no Firestore)

Usamos a sugestão do professor: ao escolher a foto, o `image_picker` já **reduz** (máx. 800 px, qualidade 60)
e convertemos para base64 no campo `photo` do documento do animal (~50–150 KB; limite do Firestore: 1 MB).
- ✔ Totalmente grátis e sem configuração extra.
- ✔ Não precisa de Firebase Storage (em projetos novos ele costuma exigir o plano pago Blaze).
- ✖ Não serve para muitas fotos grandes; para um trabalho acadêmico é adequado.
O app recusa imagens > 700 KB após a redução.

---

## 7. Problemas comuns

| Sintoma | Solução |
|---|---|
| Tela "Firebase não configurado" | Rode `flutterfire configure` (passo 4.3) e abra de novo |
| SnackBar "Sem permissão… regras do Firestore" | Publique o conteúdo de `firestore.rules` (passo 4.2-4) |
| "Perfil não encontrado" ao entrar | A conta foi criada antes das regras estarem publicadas: apague o usuário em *Authentication* e crie de novo |
| Android: erro de `minSdkVersion` | Em `android/app/build.gradle(.kts)` use `minSdk = 23` |
| Foto não aparece / "Imagem muito grande" | Escolha outra imagem (o app reduz automaticamente, mas fotos enormes ainda podem passar de 700 KB) |
| Windows desktop (`flutter run -d windows`) | Funciona, porém o primeiro build é lento; prefira Chrome ou Android |

---

## 8. Observações

- As estatísticas da Home (disponíveis / em processo / cadastrados) agora são **contadas do Firestore**, não números fixos.
- `assets/images/pipoca.jpg` e `luna.jpg` não são mais usados (eram dos dados fictícios). `hero.jpg` continua na Home.
- As regras de segurança garantem no servidor que só o abrigo dono edita/exclui o animal e só o adotante apaga o próprio interesse.
- A restrição "só abrigo cadastra animal" é feita na interface (`AuthGuard`); para impedir também no servidor, seria preciso consultar `users/{uid}.role` nas regras.
