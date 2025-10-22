# App Registro de Ponto - Flutter + Firebase

Autor: Daniel Goes

Descrição
Aplicativo móvel simples para registro de ponto de funcionários, com:
- Autenticação (Firebase Authentication)
- Armazenamento de pontos (Firestore) com data/hora e geolocalização
- Histórico de pontos por usuário
- Arquitetura MVC
Tema: azul e branco

Principais funcionalidades
- Cadastro por email e senha
- Login/logout
- Registrar ponto com latitude, longitude e timestamp
- Visualizar histórico de pontos
- Feedback ao usuário e tratamento básico de erros

Requisitos mínimos
- Flutter compatível (recomendado: usar FVM com Flutter 3.35.6)
- Firebase (projeto criado, GoogleService-Info.plist / google-services.json)
- Permissões de localização (Android/iOS)

Dependências principais (ver pubspec.yaml)
- firebase_core
- firebase_auth
- cloud_firestore
- geolocator
- flutter_map / latlong2
- connectivity_plus
- image_picker

Como rodar (rápido)
1. Recomendo FVM (garante versão correta do Flutter):
   - dart pub global activate fvm
   - fvm install 3.35.6
   - fvm use 3.35.6 --force
   - fvm flutter pub get
   - fvm flutter run
2. Configurar Firebase:
   - Adicionar google-services.json (Android) e GoogleService-Info.plist (iOS)
   - Habilitar Authentication (Email/Password) e Firestore
3. Permissões:
   - Android: atualizar AndroidManifest.xml com ACCESS_FINE_LOCATION/ACCESS_COARSE_LOCATION
   - iOS: adicionar NSLocationWhenInUseUsageDescription em Info.plist
4. Testes rápidos:
   - Criar conta, fazer login, registrar ponto, verificar documento no Firestore

Estrutura do projeto (resumida)
- controllers/ — lógica (AuthController, PointController)
- models/ — UserModel, PointModel
- views/ — LoginView, RegisterView, HomeView, HistoryView
- services/ — Firebase, Geolocator, helpers

Checklist de verificação (rápida)
- [ ] firebase_core, firebase_auth, cloud_firestore no pubspec.yaml
- [ ] geolocator presente e permissão configurada
- [ ] Arquivos de configuração do Firebase no projeto
- [ ] Teste manual: criar usuário, login, registrar ponto, ver Firestore
- [ ] Tratamento de erro (try/catch) em controllers
- [ ] Responsividade / testes em diferentes tamanhos

Diagrams (autor: Daniel Goes)

1) Diagrama de Classes (MVC)
```mermaid
classDiagram
    class AuthController{
        +login(email, password)
        +register(email, password)
        +logout()
        +currentUser
    }

    class PointController{
        +registrarPonto(userId)
        +listarPontos(userId)
    }

    class UserModel{
        +uid
        +email
    }

    class PointModel{
        +id
        +userId
        +timestamp
        +latitude
        +longitude
    }

    class LoginView
    class RegisterView
    class HomeView
    class HistoryView

    AuthController --> LoginView
    AuthController --> RegisterView
    PointController --> HomeView
    PointController --> HistoryView
    UserModel --> AuthController
```

2) Use Case - Fluxo do Usuário
```mermaid
graph TD
    subgraph AppRegistroPonto
        UC1([Login])
        UC2([Registrar Conta])
        UC3([Bater Ponto])
        UC4([Ver Histórico])
    end

    Usuario([Usuário]) --> UC1
    Usuario --> UC2
    Usuario --> UC3
    Usuario --> UC4

    UC3 -.-> UC1
    UC4 -.-> UC1
```

3) Fluxo de telas
```mermaid
graph TD
    A[Início do App] --> B{Usuário logado?}
    B -- Não --> C[LoginView]
    B -- Sim --> D[HomeView]
    C --> E{Usuário cadastrado?}
    E -- Não --> F[RegisterView]
    E -- Sim --> D[HomeView]
    D --> G[Bater Ponto]
    D --> H[Ver Histórico]
    G --> D
    H --> D
```

Desafios e Soluções (claro e direto)

- Desafio: incompatibilidade de SDK / flutter pub get falha
  - Solução: usar FVM para fixar a versão do Flutter (3.35.6) ou ajustar environment no pubspec.yaml com cautela.

- Desafio: permissões de localização não solicitadas ou negadas
  - Solução: adicionar mensagens claras na UI, usar geolocator para verificar/solicitar permissões e mostrar instruções de habilitação se usuário negar.

- Desafio: coordenadas imprecisas ou sem permissão de GPS
  - Solução: solicitar alta precisão quando necessário, fornecer fallback para última posição conhecida e validar coordenadas antes de salvar.

- Desafio: falha na escrita no Firestore (regras/timeout)
  - Solução: validar regras do Firestore, usar IDs determinísticos (userId + timestamp) ou transações, implementar retry com backoff.

- Desafio: registro duplicado (multitap)
  - Solução: desabilitar botão enquanto grava, checar existência com ID determinístico ou validação no backend.

- Desafio: diferença de comportamento Android vs iOS
  - Solução: testar em ambos, tratar condicionais por plataforma e documentar diferenças.

- Desafio: consumo de bateria pela geolocalização
  - Solução: limitar leituras ao evento de "bater ponto", reduzir precisão quando possível, não usar geolocalização contínua.

Melhorias futuras (opcionais)
- Autenticação por biometria (local_auth)
- Sincronização offline avançada (queued writes)
- Relatórios exportáveis (CSV/PDF)
- Notificações e auditoria de ponto
- Testes unitários para controllers e integração com Firebase em CI

Notas finais
- Atualize as credenciais do Firebase antes de rodar.
- Use FVM para evitar problemas de versão.
- Caso queira, posso:
  - revisar pubspec.yaml e aplicar ajuste "environment"
  - abrir e revisar controllers/auth_controller.dart e controllers/point_controller.dart
  - gerar checklist de testes manuais detalhado

Contato do autor
Daniel Goes — substitua "danielgoesrosa07@gmail.com"