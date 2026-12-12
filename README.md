# Calcly

Calculadora com histórico (Flutter + SQLite). Plano completo em `plano-calculadora-flutter.md`.

## Comandos
```
flutter analyze
flutter test
flutter run
```

## Assinatura de release (fazer uma única vez)
1. Criar o keystore (guarde o arquivo **e as senhas** em dois lugares; sem ele não há como atualizar o app):
   ```
   keytool -genkey -v -keystore %USERPROFILE%\calcly-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Criar `android/key.properties` (já está no .gitignore):
   ```
   storePassword=SUA_SENHA
   keyPassword=SUA_SENHA
   keyAlias=upload
   storeFile=C:/Users/SEU_USUARIO/calcly-upload.jks
   ```
3. `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`
4. No Play Console, ativar o **Play App Signing** ao enviar o primeiro `.aab`.

Sem `key.properties` o build cai na chave de debug, e o Play Console recusa esse pacote.

## Build nesta máquina (erro de SSL no Gradle)
O Java não confia no certificado da rede. Exportar os certificados do Windows para um truststore temporário:
```
keytool -importkeystore -srckeystore NONE -srcstoretype Windows-ROOT -destkeystore truststore.p12 -deststoretype PKCS12 -deststorepass changeit -noprompt
export JAVA_TOOL_OPTIONS="-Djavax.net.ssl.trustStore=/caminho/truststore.p12 -Djavax.net.ssl.trustStoreType=PKCS12 -Djavax.net.ssl.trustStorePassword=changeit"
flutter build appbundle --release
```
(use o `keytool` do JDK da Microsoft, não o do Android Studio.)

## Antes de publicar
- [ ] Trocar `privacyPolicyUrl` em `lib/core/constants.dart` e o e-mail em `docs/privacidade.html`.
- [ ] Publicar `docs/privacidade.html` no GitHub Pages.
- [ ] Testar o APK de release num celular real (`flutter build apk --release`).
- [ ] Trocar as capturas de rascunho por capturas reais.
