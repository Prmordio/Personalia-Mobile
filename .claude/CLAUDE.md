# PersonaliA App - Agent Guidelines

## Idiomas da App
A app suporta **3 idiomas**:
- 🇧🇷 **PT** (Português Brasileiro)
- 🇺🇸 **EN** (English)
- 🇪🇸 **ES** (Español)

Localizações: `lib/l10n/app_localizations_*.dart`

---

## ✅ Checklist Obrigatório para TODO Commit

Antes de fazer commit de **qualquer alteração**, verificar:

### 1. **Código**
```bash
flutter analyze --no-fatal-infos   # 0 errors obrigatório
flutter test                       # todos os testes devem passar
```

### 2. **Version Bump**
- [ ] Aumentar versão em `pubspec.yaml` (patch ou minor)
- [ ] Formato: `X.Y.Z+BUILD` (ex: 3.6.2+51)

### 3. **Release Notes** 🚨 OBRIGATÓRIO
Adicionar release notes em **PT, EN e ES** em arquivos `.txt` separados.

**Padrão obrigatório:**
```
release-notes/X.Y.Z/
  ├── pt-BR.txt    (linhas com bullets simples)
  ├── en-US.txt    (tradução exata)
  └── es-ES.txt    (tradução exata)
```

**Formato em cada arquivo (.txt):**
```
- Melhorias no diagnóstico de notificações push no iOS
- Corrigido congelamento do checkout de pagamento
- Adicionados logs de debug via Crashlytics
```

**Exemplo:**
```bash
mkdir -p release-notes/3.6.2
# Criar os 3 arquivos de texto simples com bullets
```

### 4. **Código Sensível**
- [ ] ❌ **NUNCA** commitar: `.key`, `.p8`, `secrets`, certificados, credenciais
- [ ] ✅ Remover antes de fazer commit se criou durante testes

### 5. **Padrão de Commit Message**
```
feat(modulo): descrição breve

## Changes
- Detalhe 1
- Detalhe 2

## Testing
- Todos os testes passam ✅
- Descrição do teste manual se relevante

## Release Notes (PT/EN/ES)
[incluir aqui ou referenciar arquivo externo]

Version: X.Y.Z+BUILD
```

---

## Como Adicionar Release Notes (Passo a Passo)

1. **Identifique o módulo alterado**: push, payment, home, etc.
2. **Escreva em PT primeiro** (idioma nativo)
3. **Traduza para EN e ES** (use DeepL ou verificar consistência)
4. **Inclua no commit** (message ou arquivo)

---

## Exemplo Recente

✅ Commit `a8c9411`:
```
fix(ios): improve push notifications diagnostics and fix payment loop

## Release Notes

### 🇧🇷 Português
- Melhoria no diagnóstico de notificações push no iOS via Crashlytics
- Corrigido congelamento do checkout de pagamento (timeout SK2)
- Adicionados callbacks de APNs para debug

### 🇺🇸 English
- Improved push notification diagnostics on iOS with Crashlytics
- Fixed payment checkout freeze (SK2 timeout issue)
- Added APNs callbacks for debugging

### 🇪🇸 Español
- Diagnóstico mejorado de notificaciones push en iOS con Crashlytics
- Corregido congelamiento del checkout de pago (problema de timeout SK2)
- Se añadieron callbacks de APNs para depuración
```

---

## Dúvidas?
- Verificar commit anterior bem-sucedido para ver padrão
- Consultar `l10n/app_localizations_*.dart` para termos consistentes
- Usar DeepL para traduções consistentes
