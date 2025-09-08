# ⚡ Déploiement Rapide - Portail Captif MikroTik

Guide de déploiement rapide pour mettre en production le portail captif multilingue.

## 🚀 Déploiement Automatique

### 1. Prérequis

```bash
# Vérifier que SSH est installé
ssh --version

# Vérifier que SCP est installé
scp --help
```

### 2. Déploiement en Une Commande

```bash
# Déploiement automatique
./deploy.sh [adresse-ip] [utilisateur] [mot-de-passe]

# Exemples
./deploy.sh 192.168.1.1 admin
./deploy.sh 192.168.88.1 admin password123
./deploy.sh 10.0.0.1 admin
```

### 3. Vérification

```bash
# Vérifier que le hotspot fonctionne
ssh admin@192.168.1.1 "/ip hotspot print"

# Voir les sessions actives
ssh admin@192.168.1.1 "/ip hotspot active print"
```

## 🔧 Déploiement Manuel

### 1. Préparation des Fichiers

```bash
# Créer la structure sur le routeur
ssh admin@192.168.1.1 "mkdir -p /captive-portal/{css,img,locales,xml}"

# Uploader les fichiers
scp mikrotik/*.html admin@192.168.1.1:/captive-portal/
scp css/style.css admin@192.168.1.1:/captive-portal/css/
scp img/*.svg admin@192.168.1.1:/captive-portal/img/
scp locales/*.json admin@192.168.1.1:/captive-portal/locales/
scp md5.js favicon.ico admin@192.168.1.1:/captive-portal/
```

### 2. Configuration MikroTik

```bash
# Se connecter au routeur
ssh admin@192.168.1.1

# Créer le profil hotspot
/ip hotspot profile add name=captive-portal html-directory=captive-portal

# Créer le pool d'adresses
/ip pool add name=hotspot-pool ranges=192.168.1.10-192.168.1.100

# Créer le serveur DHCP
/ip dhcp-server add name=hotspot-dhcp interface=ether2 address-pool=hotspot-pool disabled=no

# Créer le hotspot
/ip hotspot add name=hotspot1 profile=captive-portal interface=ether2 address-pool=hotspot-pool dhcp-server=hotspot-dhcp

# Créer des utilisateurs de test
/ip hotspot user add name=admin password=admin profile=default
/ip hotspot user add name=demo password=demo profile=default

# Activer le hotspot
/ip hotspot enable hotspot1
```

## 🧪 Test du Déploiement

### 1. Test de Base

1. **Connectez-vous au Wi-Fi** du hotspot
2. **Ouvrez un navigateur** → Redirection automatique
3. **Testez la connexion** avec `admin/admin`
4. **Vérifiez le changement de langue** 🇫🇷/🇬🇧

### 2. Test des Fonctionnalités

```bash
# Vérifier les sessions actives
/ip hotspot active print

# Vérifier les utilisateurs
/ip hotspot user print

# Vérifier la configuration
/ip hotspot print detail
```

## 🔍 Dépannage Rapide

### Problèmes Courants

#### Page Ne S'Affiche Pas

```bash
# Vérifier la configuration
/ip hotspot profile print detail

# Redémarrer le hotspot
/ip hotspot disable hotspot1
/ip hotspot enable hotspot1
```

#### Erreurs de Traduction

```bash
# Vérifier les fichiers
/file print where name~"captive-portal"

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

## 📊 Monitoring

### Commandes Utiles

```bash
# Voir les sessions actives
/ip hotspot active print

# Voir les logs
/log print where topics~"hotspot"

# Voir les statistiques
/ip hotspot print stats

# Voir les utilisateurs connectés
/ip hotspot active print detail
```

### Surveillance Continue

```bash
# Script de monitoring (à exécuter périodiquement)
:local users [/ip hotspot active print count-only]
:local maxUsers 50
:if ($users > $maxUsers) do={
    :log warning "Hotspot: Trop d'utilisateurs connectés ($users/$maxUsers)"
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

# Modifier la configuration
/ip hotspot profile set captive-portal html-directory=captive-portal

# Tester la nouvelle configuration
/ip hotspot print detail
```

## 🎯 Optimisations

### Performance

```bash
# Optimiser les timeouts
/ip hotspot user profile set default session-timeout=1h idle-timeout=10m

# Limiter la bande passante
/ip hotspot user profile set default rate-limit=1M/1M

# Activer la compression
/ip hotspot profile set captive-portal use-radius=no
```

### Sécurité

```bash
# Limiter les connexions simultanées
/ip hotspot user profile set default session-timeout=1h

# Activer les logs
/ip hotspot set hotspot1 use-radius=no

# Configurer la limitation de bande passante
/ip hotspot user profile set default rate-limit=1M/1M
```

## 📱 Test Mobile

### Test sur Smartphone

1. **Connectez-vous au Wi-Fi** du hotspot
2. **Ouvrez le navigateur** mobile
3. **Testez la responsivité** de l'interface
4. **Vérifiez les langues** sur mobile
5. **Testez la connexion** et déconnexion

### Test sur Tablette

1. **Connectez-vous au Wi-Fi** du hotspot
2. **Ouvrez le navigateur** tablette
3. **Testez l'interface** en mode paysage
4. **Vérifiez la navigation** tactile

## 🎉 Validation Finale

### Checklist de Déploiement

- [ ] **Fichiers uploadés** correctement
- [ ] **Configuration hotspot** créée
- [ ] **Utilisateurs de test** créés
- [ ] **Hotspot activé** et fonctionnel
- [ ] **Redirection automatique** fonctionne
- [ ] **Page de connexion** s'affiche
- [ ] **Authentification** fonctionne
- [ ] **Changement de langue** fonctionne
- [ ] **Page de statut** s'affiche
- [ ] **Déconnexion** fonctionne
- [ ] **Test mobile** réussi
- [ ] **Performance** acceptable

### Tests de Charge

```bash
# Simuler plusieurs connexions
for i in {1..10}; do
    curl -s "http://192.168.1.1/login" > /dev/null &
done

# Vérifier les sessions
/ip hotspot active print
```

---

**🎯 Objectif :** Déploiement fonctionnel en moins de 10 minutes !

**📞 Support :** En cas de problème, consultez la documentation complète `PRODUCTION_DEPLOYMENT.md`
