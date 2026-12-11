# Carely — aplicativo do cuidador

Aplicativo Flutter para apoiar cuidadores no acompanhamento de pessoas monitoradas, câmeras e ocorrências. O protótipo usa Firebase Authentication, Cloud Firestore e Firebase Cloud Messaging (FCM). A interface e os dados do aplicativo funcionam separadamente da análise de vídeo executada pelo servidor local.

## Requisitos

- Flutter SDK compatível com Dart `^3.11.4` (consulte `pubspec.yaml`)
- Projeto Firebase configurado para as plataformas que serão executadas
- Android Studio, Xcode ou navegador, conforme a plataforma de destino

## Configuração

As dependências FlutterFire e o arquivo `lib/firebase_options.dart` já estão configurados para o projeto Firebase `app-carely`. Para usar outro projeto, configure o FlutterFire para as plataformas desejadas e regenere esse arquivo.

No console Firebase:

1. Habilite o provedor **Authentication > Email/Password**.
2. Crie o banco Cloud Firestore.
3. Publique as regras de `firestore.rules` e verifique-as para o seu ambiente.
4. Configure o FCM para cada plataforma. Web e iOS podem exigir credenciais adicionais, como chave VAPID e configuração APNs.

Não coloque chaves privadas de contas de serviço no aplicativo. O arquivo `firebase_options.dart` contém configuração de cliente; as regras do Firestore e as permissões do Firebase devem proteger os dados.

## Instalação e execução

Na pasta do projeto:

```powershell
flutter pub get
flutter run
```

Selecione um dispositivo Android, iOS ou Web reconhecido pelo Flutter. Para consultar os dispositivos disponíveis:

```powershell
flutter devices
```

## Dados usados pelo aplicativo

- `usuarios/{uid}`: perfil do cuidador e tokens FCM.
- `pessoas_monitoradas/{id}`: pessoas vinculadas ao cuidador por `cuidadorUid`.
- `cameras/{id}`: câmeras associadas à pessoa monitorada, com nome, endereço RTSP, ambiente e estado ativo.
- `eventos/{id}`: ocorrências recebidas e estado de verificação.
- `alertas/{id}`: estado de envio das notificações.

O aplicativo não grava usuário e senha da câmera no Firestore. Configure essas credenciais somente no servidor local.

## Integração com vídeo e limites

O app permite cadastrar e organizar câmeras, consultar pessoas e eventos e acompanhar o estado da integração. O servidor atual não expõe uma API ou transmissão de vídeo ao vivo; por isso, o aplicativo ainda não mostra stream da câmera nem testa a conexão RTSP. A classificação temporal de quedas avaliada com vídeos do GMDCSA-24 também não está integrada ao fluxo ativo do app. O Carely permanece um protótipo de pesquisa e não foi validado para uso doméstico.

## Organização do código

- `lib/app/`: inicialização e composição do aplicativo.
- `lib/core/`: tema e serviços compartilhados, incluindo notificações.
- `lib/features/`: autenticação, pessoas, câmeras, alertas, rotina e perfil.
- `lib/features/care/data/`: contratos e implementação do repositório Firestore.
- `lib/shared/`: componentes visuais reutilizáveis.
- `firestore.rules`: regras de acesso por cuidador.

O identificador Android é `br.com.diegolanca.app_cuidador_tcc`, associado à configuração Firebase atual. Se alterá-lo, atualize o registro do app no Firebase e regenere as opções FlutterFire.
