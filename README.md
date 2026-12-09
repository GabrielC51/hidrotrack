# HydroTrack

Aplicativo Flutter (Android) para acompanhar o consumo diário de água.
Projeto da disciplina MATC89, Aplicações para Dispositivos Móveis.

## Funcionalidades

| Aba / tela | O que faz |
|---|---|
| Hoje | Total do dia, quanto falta, registro rápido e registros de hoje |
| Ajustar meta | Meta manual ou estimada por peso e exercício |
| Histórico | Registros agrupados por dia, com correção e exclusão |
| Lembretes | Criar, listar, editar, ativar/desativar e excluir |
| Dicas | Dicas fixas, situação do push e cópia do token do aparelho |

Os dados ficam salvos no próprio celular (`shared_preferences`, em JSON).

Estimativa da meta: 35 ml por kg, mais 0 / 350 / 700 / 1000 ml (sedentário,
leve, moderado, intenso). Não substitui orientação profissional.

## Só usar o app (sem instalar ferramentas)

É preciso um celular com **Android 7 ou mais novo** e o arquivo
`app-release.apk`, enviado por alguém do grupo ou na aba de [realeses](https://github.com/GabrielC51/hidrotrack/releases) do github.

1. Receba o APK no celular e toque nele.
2. Autorize a **instalação de fontes desconhecidas** quando o Android pedir.
3. Abra o HydroTrack e **permita as notificações**.

## Preparar o ambiente para compilar (uma vez)

Reserve cerca de 10 GB livres.

1. Instale o [Git](https://git-scm.com/downloads).
2. Instale o [Flutter](https://docs.flutter.dev/get-started/install), de
   preferência a versão **3.38.5** (usada no projeto), e adicione-o ao PATH.
3. Instale o **Android SDK** por um dos dois caminhos abaixo. O que o app
   precisa é do SDK; o Android Studio é apenas a forma mais fácil de obtê-lo.
4. Confira com `flutter doctor`. Avisos sobre Android Studio ausente, Windows
   ou Visual Studio não importam para este app.
5. Ligue o celular com a **depuração USB** ativada, ou crie um emulador com
   imagem **Google Play** (necessária para o push).

### Caminho A: com Android Studio (mais fácil)

1. Instale o [Android Studio](https://developer.android.com/studio) e, na
   primeira abertura, conclua o assistente.
2. Em *SDK Manager > SDK Tools*, marque **Android SDK Command-line Tools**.
3. Aceite as licenças: `flutter doctor --android-licenses`.

### Caminho B: só as ferramentas de linha de comando (mais leve, Windows)

1. Instale o Java (JDK) 17 ou mais novo.
2. Na [página de download](https://developer.android.com/studio), baixe
   **Command line tools only**.
3. Extraia de modo que exista o arquivo
   `C:\android-sdk\cmdline-tools\latest\bin\sdkmanager.bat` (o conteúdo da pasta
   `cmdline-tools` do zip vai dentro de `latest`).
4. Execute, um comando por vez, aceitando as licenças:

```powershell
C:\android-sdk\cmdline-tools\latest\bin\sdkmanager.bat --licenses
```

```powershell
C:\android-sdk\cmdline-tools\latest\bin\sdkmanager.bat "platform-tools" "platforms;android-36" "build-tools;35.0.0"
```

```powershell
flutter config --android-sdk C:\android-sdk
```

## Executar

Extraia o zip e abra o terminal na pasta do projeto. A primeira compilação
demora, pois baixa as dependências.

Se o celular já tiver o HydroTrack compilado em outro computador, desinstale-o
antes: cada computador assina o app com uma chave diferente.

```powershell
flutter pub get
```

```powershell
flutter run
```

Para gerar o APK (fica em `build/app/outputs/flutter-apk/`):

```powershell
flutter build apk --release
```

## Configurar o Firebase (push)

**Se o arquivo `android/app/google-services.json` já está no projeto, não é
preciso fazer nada aqui.** Para enviar dicas, peça ao dono do projeto para
adicionar você em *Configurações do projeto > Usuários e permissões*.

Os passos abaixo servem para ligar o app a outro projeto do Firebase. Sem o
arquivo, o app funciona, mas a aba Dicas informa que o Firebase não está
configurado.

1. No [Console do Firebase](https://console.firebase.google.com), crie um
   projeto.
2. Adicione um app **Android** com o nome de pacote
   `br.ufba.matc89.hidraja`.
3. Baixe o `google-services.json` e coloque em `android/app/`.
4. Pare o app e execute `flutter run` de novo.
5. Na aba **Dicas** deve aparecer "Pronto para receber dicas".

### Enviar uma dica

1. Abra o app uma vez, permita as notificações e volte para a tela inicial do
   celular (**app em segundo plano**).
2. No Console, abra **Messaging** e crie uma campanha de **notificação**.
3. Preencha título e texto.
4. Para testar na hora, use **Enviar mensagem de teste** com o token copiado na
   aba Dicas. Para enviar a todos, escolha como destino o tópico `dicas` (ou o
   app) e publique. Campanhas podem levar alguns minutos.

Com o app aberto na tela, o Android não exibe a notificação; isso é esperado.
Um app encerrado com "Forçar parada" também não recebe até ser aberto de novo.

Dicas para escolher na hora do envio:

| Estação | Texto |
|---|---|
| Verão | Calor forte: beba água com mais frequência e evite o sol do meio-dia. |
| Outono | O tempo seco chegou: mantenha sua garrafa por perto. |
| Inverno | No frio a sede diminui, mas o corpo continua precisando de água. |
| Primavera | Aproveite as frutas da estação para ajudar na hidratação. |

## Roteiro de demonstração

1. **Registros:** use "+300 ml", toque no registro para corrigir e depois
   exclua. Feche e reabra o app para mostrar que os dados continuam salvos.
2. **Meta:** em "Ajustar meta", calcule a estimativa, ajuste e salve.
3. **Lembretes:** crie um para dali a 2 minutos, edite, desative e reative.
4. **Notificação local:** saia do app e espere o horário.
5. **Push:** com o app em segundo plano, envie uma dica pelo Console.

Se um lembrete não aparecer, confira a permissão de notificações e se a
economia de bateria do fabricante não está restringindo o app.

## Estrutura

```
lib/
  main.dart, app.dart     inicialização
  app_state.dart          estado e armazenamento (CRUD)
  models/                 registro, lembrete, estimativa da meta
  services/               notificações locais e Firebase
  screens/                telas
  widgets/                formulário de registro e confirmação
test/                     testes (flutter test)
```
