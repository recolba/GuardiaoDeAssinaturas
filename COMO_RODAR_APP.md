# Como Rodar o App "Guardião de Assinaturas" no Android Studio

## Pré-requisitos

### 1. Instalar o Flutter 3

#### Opção A: Instalação Automática (Recomendado)
1. Abra o PowerShell como **Administrador**
2. Execute:
   ```powershell
   winget install --id Google.Flutter -e --source winget
   ```
3. Feche e reabra o PowerShell
4. Verifique a instalação:
   ```powershell
   flutter --version
   flutter doctor
   ```

#### Opção B: Usando o Script de Instalação
1. Abra o PowerShell como **Administrador**
2. Navegue até o diretório do usuário:
   ```powershell
   cd $env:USERPROFILE
   ```
3. Execute o script:
   ```powershell
   .\instalar_flutter.ps1
   ```

### 2. Instalar o Android Studio

1. Baixe o Android Studio em: https://developer.android.com/studio
2. Instale o Android Studio
3. Durante a instalação, certifique-se de instalar:
   - Android SDK
   - Android SDK Platform
   - Android Virtual Device (AVD)

### 3. Configurar o Android Studio para Flutter

1. Abra o Android Studio
2. Vá em **File > Settings** (ou **Android Studio > Preferences** no Mac)
3. Vá em **Plugins**
4. Procure por "Flutter" e instale o plugin
5. Ao instalar o Flutter, o plugin "Dart" será instalado automaticamente
6. Reinicie o Android Studio

## Passos para Rodar o App

### Passo 1: Abrir o Projeto no Android Studio

1. Abra o Android Studio
2. Clique em **Open** ou **File > Open**
3. Navegue até o diretório do projeto:
   ```
   C:\Users\Renato C Barbosa\guardiao_de_assinaturas
   ```
4. Selecione a pasta `guardiao_de_assinaturas` e clique em **OK**

### Passo 2: Instalar as Dependências

1. No terminal do Android Studio (na parte inferior) ou no PowerShell, navegue até o projeto:
   ```powershell
   cd "C:\Users\Renato C Barbosa\guardiao_de_assinaturas"
   ```
2. Execute:
   ```powershell
   flutter pub get
   ```
   Isso irá baixar e instalar todas as dependências necessárias.

### Passo 3: Verificar a Configuração do Flutter

1. No terminal, execute:
   ```powershell
   flutter doctor
   ```
2. Verifique se há problemas e resolva-os conforme necessário
3. Se o Android SDK não estiver configurado, execute:
   ```powershell
   flutter doctor --android-licenses
   ```
   Aceite todas as licenças pressionando `y` e Enter

### Passo 4: Criar um Emulador Android (se necessário)

1. No Android Studio, clique em **Tools > Device Manager**
2. Clique em **Create Device**
3. Selecione um dispositivo (ex: Pixel 5)
4. Selecione uma imagem do sistema (recomendado: API 33 ou superior)
5. Clique em **Next** e depois em **Finish**
6. Inicie o emulador clicando no botão de play ao lado do dispositivo

### Passo 5: Verificar Dispositivos Conectados

1. No terminal, execute:
   ```powershell
   flutter devices
   ```
2. Você deve ver seu emulador ou dispositivo físico listado

### Passo 6: Executar o App

#### Opção A: Pelo Android Studio
1. Selecione o dispositivo/emulador no menu dropdown no topo
2. Clique no botão **Run** (▶️) ou pressione `Shift + F10`
3. O app será compilado e instalado no dispositivo

#### Opção B: Pelo Terminal
1. No terminal, navegue até o projeto:
   ```powershell
   cd "C:\Users\Renato C Barbosa\guardiao_de_assinaturas"
   ```
2. Execute:
   ```powershell
   flutter run
   ```

## Solução de Problemas

### Erro: "Flutter não é reconhecido"
- Verifique se o Flutter está instalado: `flutter --version`
- Adicione o Flutter ao PATH do sistema
- Feche e reabra o terminal/Android Studio

### Erro: "Android SDK não encontrado"
- Abra o Android Studio
- Vá em **File > Settings > Appearance & Behavior > System Settings > Android SDK**
- Verifique se o Android SDK está instalado
- Anote o caminho do SDK e configure a variável de ambiente `ANDROID_HOME`

### Erro: "No devices found"
- Certifique-se de que um emulador está rodando OU
- Conecte um dispositivo físico via USB e habilite a depuração USB
- Verifique com: `flutter devices`

### Erro: "Pub get failed"
- Verifique sua conexão com a internet
- Execute: `flutter pub cache repair`
- Tente novamente: `flutter pub get`

### Erro de compilação
- Limpe o projeto: `flutter clean`
- Execute: `flutter pub get`
- Tente rodar novamente: `flutter run`

## Estrutura do Projeto

```
guardiao_de_assinaturas/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   └── assinatura_model.dart
│   └── screens/
│       ├── home_screen.dart
│       └── add_assinatura_screen.dart
├── pubspec.yaml
└── COMO_RODAR_APP.md (este arquivo)
```

## Comandos Úteis

```powershell
# Verificar versão do Flutter
flutter --version

# Verificar configuração
flutter doctor

# Listar dispositivos disponíveis
flutter devices

# Instalar dependências
flutter pub get

# Limpar projeto
flutter clean

# Rodar o app
flutter run

# Rodar em modo debug
flutter run --debug

# Rodar em modo release
flutter run --release
```

## Próximos Passos

Após conseguir rodar o app:
1. Teste a navegação entre as telas
2. Teste o formulário de adicionar assinatura
3. Implemente a persistência de dados (banco de dados local)
4. Implemente a listagem de assinaturas na tela principal



