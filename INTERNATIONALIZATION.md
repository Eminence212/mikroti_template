# 🌍 Internationalisation - Portail Captif MikroTik

Ce document explique le système d'internationalisation (i18n) implémenté dans le portail captif MikroTik.

## 📋 Langues Supportées

- **Français (fr)** - Langue par défaut
- **Anglais (en)** - Langue secondaire

## 🏗️ Architecture

### Structure des Fichiers

```
mikrotik-captive-portal/
├── locales/
│   ├── fr.json          # Traductions françaises
│   └── en.json          # Traductions anglaises
├── server.js            # Serveur avec support i18n
└── *.html              # Templates avec clés de traduction
```

### Système de Traduction

Le système utilise des clés de traduction au format `{{section.key}}` dans les templates HTML.

**Exemple :**

```html
<title>{{common.title}}</title>
<input placeholder="{{login.usernamePlaceholder}}" />
```

## 🔧 Fonctionnement

### 1. Détection de la Langue

Le serveur détecte la langue dans cet ordre de priorité :

1. **Paramètre URL** : `?lang=fr` ou `?lang=en`
2. **Cookie** : `lang=fr` ou `lang=en`
3. **En-tête Accept-Language** : Détection automatique du navigateur
4. **Langue par défaut** : Français (fr)

### 2. Changement de Langue

**URLs de changement :**

- Français : `http://localhost:3000/lang/fr`
- Anglais : `http://localhost:3000/lang/en`

**Sélecteur dans l'interface :**

```html
<a href="/lang/fr">🇫🇷 Français</a> <a href="/lang/en">🇬🇧 English</a>
```

### 3. Persistance

La langue choisie est sauvegardée dans un cookie valide 1 an.

## 📝 Ajout de Nouvelles Langues

### 1. Créer le Fichier de Traduction

Créer `locales/[code].json` :

```json
{
  "common": {
    "title": "Internet hotspot - Log in",
    "connect": "Connect",
    "logout": "Log out"
  },
  "login": {
    "welcome": "Please log in to use the internet hotspot service",
    "usernamePlaceholder": "Username",
    "passwordPlaceholder": "Password"
  }
}
```

### 2. Mettre à Jour le Serveur

Dans `server.js` :

```javascript
// Ajouter la langue dans la liste
const supportedLanguages = ["fr", "en", "es"]; // Nouvelle langue

// Charger les traductions
const translations = {
  fr: JSON.parse(
    fs.readFileSync(path.join(__dirname, "locales", "fr.json"), "utf8")
  ),
  en: JSON.parse(
    fs.readFileSync(path.join(__dirname, "locales", "en.json"), "utf8")
  ),
  es: JSON.parse(
    fs.readFileSync(path.join(__dirname, "locales", "es.json"), "utf8")
  ), // Nouvelle langue
};
```

### 3. Ajouter le Sélecteur

Dans les templates HTML :

```html
<a href="/lang/fr">🇫🇷 Français</a>
<a href="/lang/en">🇬🇧 English</a>
<a href="/lang/es">🇪🇸 Español</a>
```

## 🎨 Utilisation dans les Templates

### Clés de Traduction

**Format :** `{{section.key}}`

**Exemples :**

- `{{common.title}}` → "Portail captif Internet - Connexion"
- `{{login.welcome}}` → "Veuillez vous connecter..."
- `{{status.welcome}}` → "Bonjour, $(username) !"

### Variables Dynamiques

Les traductions supportent les variables MikroTik :

```json
{
  "status": {
    "welcome": "Bonjour, $(username) !"
  }
}
```

### Conditions

Les traductions peuvent inclure des conditions :

```html
$(if error == ""){{login.welcome}}$(endif)
```

## 📊 Sections de Traduction

### `common`

Éléments communs à toutes les pages :

- `title`, `titleStatus`, `titleLogout`, `titleError`
- `connect`, `logout`, `username`, `password`
- `ipAddress`, `macAddress`, `sessionTime`
- `poweredBy`

### `login`

Page de connexion :

- `welcome`, `trialAvailable`
- `invalidCredentials`
- `usernamePlaceholder`, `passwordPlaceholder`

### `status`

Page de statut :

- `welcome`, `welcomeTrial`
- `advertisementRequired`, `statusRefresh`

### `logout`

Page de déconnexion :

- `loggedOut`, `loginAgain`

### `error`

Pages d'erreur :

- `hotspotError`, `loginPage`
- `loginPageLoad`, `statusPageLoad`, etc.

### `api`

API JSON :

- `captive`, `userPortalUrl`
- `secondsRemaining`, `bytesRemaining`

## 🧪 Test des Langues

### Test Manuel

1. **Français :** `http://localhost:3000/login?lang=fr`
2. **Anglais :** `http://localhost:3000/login?lang=en`
3. **Changement :** Cliquer sur les liens 🇫🇷/🇬🇧

### Test Automatique

```bash
# Test français
curl -s "http://localhost:3000/login?lang=fr" | grep "Portail captif"

# Test anglais
curl -s "http://localhost:3000/login?lang=en" | grep "Internet hotspot"
```

## 🔍 Dépannage

### Problèmes Courants

1. **Traduction manquante** : Vérifier que la clé existe dans le fichier JSON
2. **Langue non détectée** : Vérifier l'ordre de priorité dans `getLanguage()`
3. **Cookie non sauvegardé** : Vérifier la configuration du cookie

### Debug

Activer les logs dans `server.js` :

```javascript
console.log("Langue détectée:", lang);
console.log("Clé de traduction:", key);
console.log("Valeur:", translate(key, lang));
```

## 📚 Bonnes Pratiques

1. **Clés cohérentes** : Utiliser une nomenclature claire (`section.element`)
2. **Traductions complètes** : S'assurer que toutes les clés existent dans toutes les langues
3. **Variables** : Utiliser `$(variable)` pour les variables MikroTik
4. **Tests** : Tester toutes les langues après chaque modification
5. **Fallback** : Le système retourne la clé si la traduction n'existe pas

## 🚀 Déploiement

### Variables d'Environnement

```bash
DEFAULT_LANGUAGE=fr
SUPPORTED_LANGUAGES=fr,en
```

### Configuration MikroTik

Le système fonctionne avec les variables MikroTik existantes. Aucune configuration supplémentaire n'est requise sur le routeur.

---

**Note :** Ce système d'internationalisation est compatible avec tous les navigateurs modernes et fonctionne avec ou sans JavaScript.
