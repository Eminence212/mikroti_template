# 🚀 Déploiement en Production - Portail Captif MikroTik

Ce guide détaille le déploiement du portail captif multilingue sur un routeur MikroTik en production.

## 📋 Prérequis

### Matériel Requis

- **Routeur MikroTik** avec RouterOS 6.0+ (recommandé 7.0+)
- **Mémoire** : Minimum 64MB de RAM libre
- **Stockage** : 10MB d'espace libre
- **Connexion** : Accès SSH/SCP ou Winbox

### Logiciels Requis

- **Winbox** (recommandé) ou **SSH client**
- **FTP/SCP client** (FileZilla, WinSCP, etc.)
- **Terminal MikroTik** (optionnel)

## 🔧 Préparation du Routeur MikroTik

### 1. Configuration de Base

```bash
# Se connecter au routeur via SSH ou Winbox
# Activer le service FTP
/ip service set ftp disabled=no

# Activer le service hotspot
/ip hotspot setup
# Suivre l'assistant de configuration
```

### 2. Configuration du Hotspot

```bash
# Créer un profil hotspot personnalisé
/ip hotspot profile add name=captive-portal html-directory=captive-portal

# Configurer le hotspot
/ip hotspot add name=hotspot1 profile=captive-portal interface=ether2

# Activer le hotspot
/ip hotspot enable hotspot1
```

### 3. Configuration des Utilisateurs

```bash
# Créer des utilisateurs de test
/ip hotspot user add name=admin password=admin profile=default
/ip hotspot user add name=demo password=demo profile=default

# Ou utiliser User Manager (recommandé pour la production)
/ip hotspot user-manager setup
```

## 📦 Préparation des Fichiers

### 1. Structure des Fichiers

```
captive-portal/
├── index.html              # Page de redirection
├── login.html              # Page de connexion
├── status.html             # Page de statut
├── logout.html             # Page de déconnexion
├── error.html              # Page d'erreur
├── alogin.html             # Page de connexion alternative
├── rlogin.html             # Page de reconnexion
├── radvert.html            # Page de publicité
├── redirect.html           # Page de redirection
├── api.json                # API JSON
├── md5.js                  # Script MD5
├── favicon.ico             # Icône du site
├── css/
│   └── style.css           # Feuille de style
├── img/
│   ├── user.svg            # Icône utilisateur
│   └── password.svg        # Icône mot de passe
├── locales/
│   ├── fr.json             # Traductions françaises
│   └── en.json             # Traductions anglaises
└── xml/
    ├── WISPAccessGatewayParam.xsd
    └── [autres fichiers XML]
```

### 2. Adaptation pour MikroTik

#### Supprimer le Serveur Node.js

Les fichiers HTML doivent être adaptés pour fonctionner directement sur MikroTik :

```html
<!-- Remplacer les clés de traduction par des variables MikroTik -->
<title>
  $(if lang == 'en')Internet hotspot - Log in$(else)Portail captif Internet -
  Connexion$(endif)
</title>

<!-- Utiliser les variables MikroTik natives -->
<input
  placeholder="$(if lang == 'en')Username$(else)Nom d'utilisateur$(endif)"
/>
```

#### Créer un Système de Langue Simple

```html
<!-- Dans login.html -->
<script>
  // Détection de la langue
  var lang = getCookie("lang") || "fr";
  if (lang === "en") {
    document.title = "Internet hotspot - Log in";
    document.querySelector('[data-key="welcome"]').textContent =
      "Please log in to use the internet hotspot service";
    document.querySelector('[data-key="username"]').placeholder = "Username";
    document.querySelector('[data-key="password"]').placeholder = "Password";
    document.querySelector('[data-key="connect"]').value = "Connect";
  } else {
    document.title = "Portail captif Internet - Connexion";
    document.querySelector('[data-key="welcome"]').textContent =
      "Veuillez vous connecter pour utiliser le service hotspot Internet";
    document.querySelector('[data-key="username"]').placeholder =
      "Nom d'utilisateur";
    document.querySelector('[data-key="password"]').placeholder =
      "Mot de passe";
    document.querySelector('[data-key="connect"]').value = "Se connecter";
  }

  function getCookie(name) {
    var value = "; " + document.cookie;
    var parts = value.split("; " + name + "=");
    if (parts.length == 2) return parts.pop().split(";").shift();
  }

  function setLanguage(lang) {
    document.cookie = "lang=" + lang + "; path=/; max-age=31536000";
    location.reload();
  }
</script>
```

## 🚀 Déploiement

### Méthode 1 : Via Winbox (Recommandée)

1. **Ouvrir Winbox** et se connecter au routeur
2. **Aller dans Files** → **Upload**
3. **Créer le dossier** `captive-portal` dans `/`
4. **Uploader tous les fichiers** un par un
5. **Vérifier les permissions** (lecture pour tous)

### Méthode 2 : Via FTP

```bash
# Se connecter via FTP
ftp [adresse-ip-du-routeur]

# Créer le dossier
mkdir captive-portal
cd captive-portal

# Uploader les fichiers
put login.html
put status.html
put logout.html
put error.html
put css/style.css
put locales/fr.json
put locales/en.json
# ... etc
```

### Méthode 3 : Via SCP

```bash
# Uploader le dossier complet
scp -r captive-portal/ admin@[adresse-ip]:/

# Ou fichier par fichier
scp login.html admin@[adresse-ip]:/captive-portal/
scp css/style.css admin@[adresse-ip]:/captive-portal/css/
```

## ⚙️ Configuration du Hotspot

### 1. Configuration du Profil

```bash
# Configurer le profil hotspot
/ip hotspot profile set captive-portal \
    html-directory=captive-portal \
    http-proxy=0.0.0.0:0 \
    use-radius=no \
    nas-port-type=wireless-802.11

# Configurer les pages
/ip hotspot profile set captive-portal \
    login-by=http-chap,http-pap \
    use-radius=no \
    nas-port-type=wireless-802.11
```

### 2. Configuration du Serveur

```bash
# Configurer le serveur hotspot
/ip hotspot set hotspot1 \
    profile=captive-portal \
    interface=ether2 \
    address-pool=hotspot-pool \
    dhcp-server=hotspot-dhcp

# Activer le hotspot
/ip hotspot enable hotspot1
```

### 3. Configuration du Pool d'Adresses

```bash
# Créer un pool d'adresses pour le hotspot
/ip pool add name=hotspot-pool ranges=192.168.1.10-192.168.1.100

# Configurer le serveur DHCP
/ip dhcp-server add name=hotspot-dhcp interface=ether2 address-pool=hotspot-pool disabled=no
```

## 🌐 Configuration du DNS

### 1. Configuration DNS

```bash
# Configurer le DNS pour le hotspot
/ip dns set allow-remote-requests=yes

# Ajouter des entrées DNS personnalisées si nécessaire
/ip dns static add name=hotspot.local address=192.168.1.1
```

### 2. Configuration des Redirections

```bash
# Rediriger le trafic vers le portail captif
/ip firewall nat add chain=srcnat action=masquerade out-interface=ether1

# Rediriger le port 80 vers le hotspot
/ip firewall nat add chain=dstnat action=redirect to-ports=80 protocol=tcp dst-port=80
```

## 🔒 Sécurité et Optimisation

### 1. Configuration de Sécurité

```bash
# Limiter les connexions simultanées
/ip hotspot user profile set default session-timeout=1h

# Configurer la limitation de bande passante
/ip hotspot user profile set default rate-limit=1M/1M

# Activer les logs
/ip hotspot set hotspot1 use-radius=no
```

### 2. Optimisation des Performances

```bash
# Configurer le cache
/ip hotspot profile set captive-portal \
    http-proxy=0.0.0.0:0 \
    use-radius=no

# Optimiser les timeouts
/ip hotspot user profile set default \
    session-timeout=1h \
    idle-timeout=10m
```

## 🧪 Tests et Validation

### 1. Tests de Base

```bash
# Vérifier que le hotspot fonctionne
/ip hotspot print

# Vérifier les utilisateurs
/ip hotspot user print

# Vérifier les sessions actives
/ip hotspot active print
```

### 2. Tests de Connexion

1. **Se connecter au Wi-Fi** du hotspot
2. **Ouvrir un navigateur** → Redirection automatique
3. **Tester la connexion** avec `admin/admin`
4. **Tester le changement de langue** 🇫🇷/🇬🇧
5. **Vérifier la page de statut**
6. **Tester la déconnexion**

### 3. Tests de Performance

```bash
# Surveiller les ressources
/system resource print

# Vérifier les logs
/log print where topics~"hotspot"

# Surveiller les connexions
/ip hotspot active print
```

## 📊 Monitoring et Maintenance

### 1. Surveillance

```bash
# Script de monitoring (à exécuter périodiquement)
:local users [/ip hotspot active print count-only]
:local maxUsers 50
:if ($users > $maxUsers) do={
    :log warning "Hotspot: Trop d'utilisateurs connectés ($users/$maxUsers)"
}

# Vérifier l'espace disque
:local freeSpace [/system resource print as-value where name="free-memory"]
:if ($freeSpace < 10000000) do={
    :log warning "Hotspot: Espace disque faible"
}
```

### 2. Maintenance

```bash
# Nettoyer les sessions expirées
/ip hotspot active remove [find where uptime > 24h]

# Sauvegarder la configuration
/system backup save name=hotspot-backup

# Vérifier les logs d'erreur
/log print where topics~"error" and message~"hotspot"
```

## 🚨 Dépannage

### Problèmes Courants

#### 1. Page de Connexion Ne S'Affiche Pas

```bash
# Vérifier la configuration du profil
/ip hotspot profile print detail

# Vérifier que les fichiers existent
/file print where name~"captive-portal"

# Redémarrer le hotspot
/ip hotspot disable hotspot1
/ip hotspot enable hotspot1
```

#### 2. Erreurs de Traduction

```bash
# Vérifier les fichiers de traduction
/file print where name~"locales"

# Vérifier les permissions
/file print detail where name~"captive-portal"
```

#### 3. Problèmes de Performance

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

## 📈 Optimisations Avancées

### 1. Cache et Performance

```html
<!-- Ajouter des en-têtes de cache dans les fichiers HTML -->
<meta http-equiv="Cache-Control" content="max-age=3600" />
<meta http-equiv="Expires" content="3600" />
```

### 2. Compression

```bash
# Activer la compression (RouterOS 7.0+)
/ip hotspot profile set captive-portal \
    http-proxy=0.0.0.0:0 \
    use-radius=no
```

### 3. CDN et Ressources Externes

```html
<!-- Utiliser des CDN pour les ressources statiques -->
<link
  rel="stylesheet"
  href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css"
/>
```

## 🔄 Mise à Jour

### Processus de Mise à Jour

1. **Sauvegarder** la configuration actuelle
2. **Télécharger** les nouveaux fichiers
3. **Remplacer** les fichiers modifiés
4. **Tester** la nouvelle version
5. **Redémarrer** le hotspot si nécessaire

```bash
# Script de mise à jour
:local backupName "hotspot-backup-$([/system clock get date])"
/system backup save name=$backupName
:log info "Sauvegarde créée: $backupName"
```

## 📚 Ressources Supplémentaires

### Documentation MikroTik

- [Hotspot Configuration](https://wiki.mikrotik.com/wiki/Manual:IP/Hotspot)
- [User Manager](https://wiki.mikrotik.com/wiki/Manual:IP/Hotspot/User_Manager)
- [Radius Integration](https://wiki.mikrotik.com/wiki/Manual:IP/Hotspot/Radius)

### Outils Utiles

- **Winbox** : Interface graphique MikroTik
- **MikroTik App** : Application mobile
- **The Dude** : Monitoring réseau

### Support

- **Forum MikroTik** : https://forum.mikrotik.com/
- **Documentation** : https://help.mikrotik.com/
- **Community** : https://community.mikrotik.com/

---

**Note :** Ce guide est conçu pour RouterOS 6.0+. Pour les versions antérieures, certaines commandes peuvent différer. Toujours tester en environnement de développement avant la production.
