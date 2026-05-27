# Abasta — App Mobile (Flutter)

App de controle de gastos com combustível para empresas e frotas. Construído em
**Flutter** com **Clean Architecture**, fiel ao Abasta Design System.

Dois modos de uso:

- **Colaborador** (motorista) — vê só os próprios abastecimentos, registra notas,
  acompanha o gasto no mês.
- **Gestor** (admin) — vê toda a equipe, faz drill-in por colaborador e baixa
  relatórios.

---

## Fluxo de telas

Todas as telas estão ligadas via `go_router`. O perfil escolhido no login define
a *bottom tab bar* e a tela inicial.

```
Login ──┬─(Colaborador)─▶ Início ──▶ Registrar (Foto → Conferir → Pronto)
        │                   ├──▶ Histórico
        │                   ├──▶ Relatórios
        │                   └──▶ Perfil ──▶ (Sair → Login)
        │
        └─(Gestor)───────▶ Equipe ──▶ Detalhe do colaborador
                            ├──▶ Relatórios
                            ├──▶ Histórico da equipe
                            └──▶ Perfil ──▶ (Sair → Login)
```

| # | Tela | Rota | Modo |
|---|------|------|------|
| 01 | Login | `/login` | ambos |
| 02 | Início | `/dashboard` | colaborador |
| 03-05 | Registrar (foto → dados → pronto) | `/new` | colaborador |
| 06 | Histórico | `/history` | colaborador |
| 07 | Relatórios | `/reports` | colaborador |
| 08 | Perfil | `/settings` | colaborador |
| 09 | Equipe | `/team` | gestor |
| 10 | Detalhe do colaborador | `/team/member/:id` | gestor |
| 11 | Relatórios | `/reports` | gestor |
| 12 | Histórico da equipe | `/history` | gestor |
| 13 | Perfil do gestor | `/settings` | gestor |

> No login, qualquer e-mail/senha não-vazios entram (modo mock). Escolha
> **Colaborador** (João Silva) ou **Gestor** (Renata Lopes) no seletor.

---

## Arquitetura (Clean Architecture)

Organização **feature-first**, cada feature com três camadas independentes. As
dependências apontam sempre para dentro (presentation → domain ← data).

```
lib/
  core/                      # transversal, sem dependência de features
    config/                  # AppConfig (base URL, flag useMockData)
    domain/                  # value objects compartilhados (FuelType)
    error/                   # Failure, exceptions, Result<T> (Either-like)
    network/                 # ApiClient (Dio), ApiEndpoints
    mock/                    # AbastaSeed — JSON-shaped seed das datasources mock
    router/                  # go_router (AppRouter) + AppRoutes
    theme/                   # tokens do design system (cores, type, spacing…)
    utils/                   # Fmt — formatação BRL / litros / km (pt_BR)
    widgets/                 # componentes do DS (botão, card, badge, avatar…)
    di/                      # core_providers (ApiClient)

  features/
    auth/                    # login + sessão
    fueling/                 # colaborador: dashboard, registrar, histórico
    team/                    # gestor: equipe + detalhe do colaborador
    reports/                 # relatórios (escala por perfil)
    settings/                # perfil + preferências
    shell/                   # AppScaffold (bottom tabs por perfil)

      <feature>/
        domain/              # entities · repositories (interfaces) · usecases
        data/                # models (DTOs) · datasources · repository impl
        presentation/        # pages · widgets · controllers · providers
```

### Camada de dados — pronta para os endpoints

Cada feature tem **duas** implementações da datasource por trás de uma interface:

- `<feature>_mock_datasource.dart` — lê de `core/mock/AbastaSeed` (ativa hoje).
- `<feature>_remote_datasource.dart` — fala HTTP via `ApiClient` (Dio), com os
  endpoints já definidos em `core/network/api_endpoints.dart` e o parsing de
  DTOs pronto.

A troca é controlada por uma flag única:

```dart
// lib/core/config/app_config.dart
static const bool useMockData = true;  // ⟵ vire para false
```

Ou via `--dart-define`:

```bash
flutter run --dart-define=ABASTA_USE_MOCK=false \
            --dart-define=ABASTA_API_BASE_URL=https://api.suaempresa.com/v1
```

Quando `false`, **todos** os repositórios passam a usar as datasources HTTP —
nenhuma outra linha do app muda. Ajuste apenas os nomes de campos no
`fromJson`/`toJson` dos models e nas rotas de `ApiEndpoints` conforme o contrato
final da API.

### Tratamento de erro

Datasources lançam `*Exception` → repositories convertem em `Failure` e
devolvem `Result<T>` (`Ok`/`Err`) → controllers/providers mapeiam para estados de
UI (loading / dados / erro com "Tentar de novo").

---

## Stack

| Papel | Pacote |
|-------|--------|
| Estado + DI | `flutter_riverpod` |
| Navegação | `go_router` |
| HTTP | `dio` |
| Igualdade de valor | `equatable` |
| Tipografia (Plus Jakarta Sans) | `google_fonts` |
| Ícones (Lucide, outline) | `lucide_icons_flutter` |
| Logos SVG | `flutter_svg` |
| Formatação pt_BR | `intl` |

> Ícones: o set **Lucide** (especificado pelo design system) está centralizado em
> `core/theme/app_icons.dart` (`AppIcons.fuel`, `AppIcons.receipt`…), então trocar
> de pacote/ícone é feito num lugar só.

---

## Rodando

```bash
flutter pub get
flutter run            # com dados mock (padrão)
```

Build:

```bash
flutter build apk --debug
```
