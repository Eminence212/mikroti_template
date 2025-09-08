# 🚀 Guide de Développement Local - Portail Captif MikroTik

Ce guide vous explique comment lancer et développer le portail captif MikroTik en local avec Node.js, Express et Nodemon.

## 📋 Prérequis

- **Node.js** >= 14.0.0
- **npm** >= 6.0.0
- **Git** (optionnel)

## 🛠️ Installation

1. **Cloner le projet** (si ce n'est pas déjà fait) :

   ```bash
   git clone <votre-repo>
   cd mikrotik-captive-portal
   ```

2. **Installer les dépendances** :
   ```bash
   npm install
   ```

## 🚀 Lancement du Serveur

### Mode Développement (Recommandé)

```bash
npm run dev
```

- Utilise Nodemon pour le rechargement automatique
- Surveille les changements dans les fichiers HTML, CSS, JS
- Redémarre automatiquement le serveur lors des modifications

### Mode Production

```bash
npm start
```

- Lance le serveur en mode production
- Pas de rechargement automatique

## 🌐 Accès à l'Interface

Une fois le serveur démarré, vous pouvez accéder à :

- **Interface principale** : http://localhost:3000
- **Page de connexion** : http://localhost:3000/login
- **API JSON** : http://localhost:3000/api.json
- **Page de statut** : http://localhost:3000/status
- **Page de déconnexion** : http://localhost:3000/logout

## 🔑 Comptes de Test

Le serveur de développement inclut des comptes de test :

| Utilisateur | Mot de passe | Type                |
| ----------- | ------------ | ------------------- |
| `admin`     | `admin`      | Utilisateur normal  |
| `demo`      | `demo`       | Utilisateur d'essai |

## 🎨 Personnalisation

### Modifier le Design

1. Éditez `css/style.css` pour les styles
2. Modifiez les fichiers HTML pour le contenu
3. Le serveur se recharge automatiquement

### Ajouter des Variables MikroTik

Éditez l'objet `mikrotikVars` dans `server.js` :

```javascript
const mikrotikVars = {
  username: "votre_utilisateur",
  ip: "192.168.1.100",
  // ... autres variables
};
```

### Simuler des Conditions

Le serveur simule les conditions MikroTik :

- `$(if logged-in == 'yes')` - Utilisateur connecté
- `$(if trial == 'yes')` - Mode essai
- `$(if error)` - Affichage d'erreurs

## 🔧 Configuration

### Variables d'Environnement

```bash
PORT=3000                    # Port du serveur
NODE_ENV=development         # Mode développement/production
```

### Configuration Nodemon

Le fichier `nodemon.json` configure :

- Fichiers à surveiller
- Extensions à ignorer
- Délai de rechargement

## 📁 Structure du Projet

```
mikrotik-captive-portal/
├── server.js              # Serveur Express principal
├── package.json           # Dépendances et scripts
├── nodemon.json          # Configuration Nodemon
├── .gitignore            # Fichiers à ignorer
├── DEVELOPMENT.md        # Ce guide
├── login.html            # Page de connexion
├── status.html           # Page de statut
├── logout.html           # Page de déconnexion
├── error.html            # Page d'erreur
├── css/
│   └── style.css         # Styles CSS
├── img/                  # Images et icônes
└── xml/                  # Fichiers XML (MikroTik)
```

## 🐛 Débogage

### Logs du Serveur

Le serveur affiche :

- Requêtes HTTP (morgan)
- Erreurs de serveur
- Informations de démarrage

### Erreurs Courantes

1. **Port déjà utilisé** : Changez le PORT dans les variables d'environnement
2. **Fichiers manquants** : Vérifiez que tous les fichiers HTML sont présents
3. **Variables non remplacées** : Vérifiez la syntaxe des variables MikroTik

## 🚀 Déploiement

### Préparation pour la Production

1. Testez avec `npm start`
2. Vérifiez que toutes les fonctionnalités marchent
3. Optimisez les images et CSS si nécessaire

### Upload vers MikroTik

1. Arrêtez le serveur local
2. Uploadez les fichiers vers le routeur MikroTik
3. Configurez le profil hotspot

## 📚 Ressources

- [Documentation Express.js](https://expressjs.com/)
- [Documentation Nodemon](https://nodemon.io/)
- [Documentation MikroTik Hotspot](https://wiki.mikrotik.com/wiki/Manual:IP/Hotspot)

## 🤝 Contribution

1. Forkez le projet
2. Créez une branche feature
3. Committez vos changements
4. Poussez vers la branche
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier LICENSE pour plus de détails.
