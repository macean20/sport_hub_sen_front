# SportHub Frontend

Application mobile et web admin — Flutter

## Prérequis
- Flutter 3.x installé → https://docs.flutter.dev/get-started/install
- Git installé
- VS Code avec l'extension Flutter

## Installation

```bash
git clone https://github.com/sporthub-2026/sporthub-frontend.git
cd sporthub-frontend
git checkout develop
```

## Lancer l'app mobile

```bash
cd apps/mobile
flutter pub get
flutter run
```

## Lancer l'admin web

```bash
cd apps/web_admin
flutter pub get
flutter run -d chrome
```

## Branches
- `main` → version stable uniquement
- `develop` → branche de travail quotidien
- `feature/nom-de-la-tache` → une branche par tâche

## Règle Git
1. Tu pars toujours de develop : `git checkout develop`
2. Tu crées ta branche : `git checkout -b feature/ma-tache`
3. Tu codes, tu commites, tu push
4. Tu fais une Pull Request vers develop sur GitHub
