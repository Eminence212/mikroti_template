# 🚀 Guide de Déploiement - Portail Captif MikroTik Multilingue

Ce guide vous accompagne pour déployer le portail captif multilingue sur un routeur MikroTik en production.

## 📁 Structure du Projet

```
mikrotik-captive-portal/
├── 📁 mikrotik/                    # Fichiers adaptés pour MikroTik
│   ├── login.html                  # Page de connexion multilingue
│   ├── status.html                 # Page de statut multilingue
│   ├── logout.html                 # Page de déconnexion multilingue
│   └── error.html                  # Page d'erreur multilingue
├── 📁 locales/                     # Fichiers de traduction
│   ├── fr.json                     # Traductions françaises
│   └── en.json                     # Traductions anglaises
├── 📁 css/                         # Feuilles de style
│   └── style.css                   # Styles formatés et optimisés
├── 📁 img/                         # Images et icônes
│   ├── user.svg                    # Icône utilisateur
│   └── password.svg                # Icône mot de passe
├── 📄 deploy.sh                    # Script de déploiement automatique
├── 📄 test-deployment.sh           # Script de test de déploiement
├── 📄 mikrotik-config.rsc          # Configuration MikroTik prête à l'emploi
├── 📄 PRODUCTION_DEPLOYMENT.md     # Documentation complète
├── 📄 QUICK_DEPLOY.md              # Guide de déploiement rapide
└── 📄 INTERNATIONALIZATION.md      # Documentation i18n
```

## ⚡ Déploiement Rapide (5 minutes)

### 1. Déploiement Automatique

```bash
# Cloner le projet
git clone <votre-repo>
cd mikrotik-captive-portal

# Déploiement en une commande
./deploy.sh [adresse-ip] [utilisateur] [mot-de-passe]

# Exemples
./deploy.sh 192.168.1.1 admin
./deploy.sh 192.168.88.1 admin password123
```

### 2. Vérification

```bash
# Tester le déploiement
./test-deployment.sh [adresse-ip] [utilisateur]

# Exemple
./test-deployment.sh 192.168.1.1 admin
```

## 🔧 Déploiement Manuel

### 1. Préparation

```bash
# Se connecter au routeur
ssh admin@192.168.1.1

# Créer la structure de dossiers
mkdir -p /captive-portal/{css,img,locales,xml}
```

### 2. Upload des Fichiers

```bash
# Uploader les fichiers HTML
scp mikrotik/*.html admin@192.168.1.1:/captive-portal/

# Uploader les fichiers CSS
scp css/style.css admin@192.168.1.1:/captive-portal/css/

# Uploader les images
scp img/*.svg admin@192.168.1.1:/captive-portal/img/
scp favicon.ico admin@192.168.1.1:/captive-portal/

# Uploader les traductions
scp locales/*.json admin@192.168.1.1:/captive-portal/locales/

# Uploader les scripts
scp md5.js admin@192.168.1.1:/captive-portal/
```

### 3. Configuration MikroTik

```bash
# Exécuter la configuration
ssh admin@192.168.1.1 < mikrotik-config.rsc

# Ou copier-coller les commandes manuellement
```

## 🧪 Tests et Validation

### Tests Automatiques

```bash
# Test complet du déploiement
./test-deployment.sh 192.168.1.1 admin

# Résultat attendu :
# ✓ Connexion SSH au routeur
# ✓ Fichiers présents
# ✓ Configuration hotspot
# ✓ Utilisateurs créés
# ✓ Hotspot activé
# ✓ Pages accessibles
# ✓ Traductions fonctionnelles
```

### Tests Manuels

1. **Connexion Wi-Fi** → Redirection automatique
2. **Page de connexion** → Interface multilingue
3. **Authentification** → `admin/admin` ou `demo/demo`
4. **Changement de langue** → 🇫🇷/🇬🇧
5. **Page de statut** → Informations de session
6. **Déconnexion** → Retour à la page de connexion

## 🌍 Fonctionnalités Multilingues

### Langues Supportées

- **🇫🇷 Français** (langue par défaut)
- **🇬🇧 Anglais** (langue secondaire)

### Changement de Langue

- **Automatique** : Détection via `Accept-Language`
- **Manuel** : Clic sur les drapeaux 🇫🇷/🇬🇧
- **Persistant** : Sauvegardé dans un cookie

### Traductions Incluses

- Titres des pages
- Messages d'erreur
- Placeholders des champs
- Boutons d'action
- Informations de statut

## 🔒 Sécurité et Performance

### Configuration de Sécurité

```bash
# Limitation des sessions
/ip hotspot user profile set default session-timeout=1h

# Limitation de bande passante
/ip hotspot user profile set default rate-limit=1M/1M

# Timeout d'inactivité
/ip hotspot user profile set default idle-timeout=10m
```

### Optimisations

- **Cache** : En-têtes de cache optimisés
- **Compression** : Fichiers CSS minifiés
- **Images** : SVG optimisés
- **JavaScript** : Code minifié

## 📊 Monitoring

### Commandes de Surveillance

```bash
# Sessions actives
/ip hotspot active print

# Utilisateurs connectés
/ip hotspot active print detail

# Logs du hotspot
/log print where topics~"hotspot"

# Statistiques
/ip hotspot print stats
```

### Scripts de Maintenance

```bash
# Nettoyage des sessions expirées
:local expiredSessions [/ip hotspot active find where uptime > 24h]
:foreach session in=$expiredSessions do={
    /ip hotspot active remove $session
}

# Monitoring des ressources
:local users [/ip hotspot active print count-only]
:if ($users > 50) do={
    :log warning "Trop d'utilisateurs connectés: $users"
}
```

## 🔄 Mise à Jour

### Mise à Jour des Fichiers

```bash
# Sauvegarder la configuration
/system backup save name=hotspot-backup

# Uploader les nouveaux fichiers
scp mikrotik/*.html admin@192.168.1.1:/captive-portal/

# Redémarrer le hotspot
/ip hotspot disable hotspot1
/ip hotspot enable hotspot1
```

### Mise à Jour de la Configuration

```bash
# Sauvegarder avant modification
/system backup save name=before-update

# Appliquer les modifications
# ... commandes de configuration ...

# Tester la nouvelle configuration
/ip hotspot print detail
```

## 🚨 Dépannage

### Problèmes Courants

#### Page Ne S'Affiche Pas

```bash
# Vérifier la configuration
/ip hotspot profile print detail

# Vérifier les fichiers
/file print where name~"captive-portal"

# Redémarrer le hotspot
/ip hotspot disable hotspot1
/ip hotspot enable hotspot1
```

#### Erreurs de Traduction

```bash
# Vérifier les fichiers de traduction
/file print where name~"locales"

# Vérifier les permissions
/file print detail where name~"captive-portal"
```

#### Problèmes de Performance

```bash
# Vérifier les ressources
/system resource print

# Optimiser la configuration
/ip hotspot profile set captive-portal use-radius=no
```

### Logs de Débogage

```bash
# Activer les logs détaillés
/log print where topics~"hotspot"

# Surveiller en temps réel
/log follow where topics~"hotspot"
```

## 📚 Documentation Complète

- **`PRODUCTION_DEPLOYMENT.md`** : Guide complet de déploiement
- **`QUICK_DEPLOY.md`** : Guide de déploiement rapide
- **`INTERNATIONALIZATION.md`** : Documentation du système i18n
- **`DEVELOPMENT.md`** : Guide de développement local

## 🎯 Checklist de Déploiement

- [ ] **Prérequis** vérifiés (SSH, SCP)
- [ ] **Connexion** au routeur établie
- [ ] **Fichiers** uploadés correctement
- [ ] **Configuration** MikroTik appliquée
- [ ] **Hotspot** activé et fonctionnel
- [ ] **Utilisateurs** de test créés
- [ ] **Tests** automatiques passés
- [ ] **Tests** manuels validés
- [ ] **Monitoring** configuré
- [ ] **Sauvegarde** effectuée

## 🆘 Support

### Ressources

- **Documentation MikroTik** : https://wiki.mikrotik.com/
- **Forum MikroTik** : https://forum.mikrotik.com/
- **Community** : https://community.mikrotik.com/

### Commandes d'Urgence

```bash
# Désactiver le hotspot
/ip hotspot disable hotspot1

# Restaurer la configuration
/system backup load name=hotspot-backup

# Redémarrer le routeur
/system reboot
```

---

**🎉 Félicitations !** Votre portail captif multilingue est maintenant déployé et prêt à l'emploi !

**📱 Testez-le** en vous connectant au Wi-Fi du hotspot et en ouvrant un navigateur.
