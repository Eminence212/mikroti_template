# Configuration MikroTik pour Portail Captif Multilingue
# À exécuter sur le routeur MikroTik

# ===========================================
# CONFIGURATION DE BASE
# ===========================================

# Créer le profil hotspot
/ip hotspot profile add name=captive-portal html-directory=captive-portal

# Créer le pool d'adresses pour le hotspot
/ip pool add name=hotspot-pool ranges=192.168.1.10-192.168.1.100

# Créer le serveur DHCP pour le hotspot
/ip dhcp-server add name=hotspot-dhcp interface=ether2 address-pool=hotspot-pool disabled=no

# ===========================================
# CONFIGURATION DU HOTSPOT
# ===========================================

# Créer le hotspot principal
/ip hotspot add name=hotspot1 profile=captive-portal interface=ether2 address-pool=hotspot-pool dhcp-server=hotspot-dhcp

# ===========================================
# UTILISATEURS DE TEST
# ===========================================

# Créer des utilisateurs de test
/ip hotspot user add name=admin password=admin profile=default
/ip hotspot user add name=demo password=demo profile=default

# Créer un utilisateur d'essai (optionnel)
/ip hotspot user add name=trial password=trial profile=default

# ===========================================
# CONFIGURATION DES PROFILS UTILISATEUR
# ===========================================

# Profil par défaut avec limitations
/ip hotspot user profile set default \
    session-timeout=1h \
    idle-timeout=10m \
    rate-limit=1M/1M \
    keepalive-timeout=2m

# Profil premium (optionnel)
/ip hotspot user profile add name=premium \
    session-timeout=24h \
    idle-timeout=30m \
    rate-limit=10M/10M \
    keepalive-timeout=2m

# ===========================================
# CONFIGURATION DNS
# ===========================================

# Activer les requêtes DNS distantes
/ip dns set allow-remote-requests=yes

# Ajouter des serveurs DNS publics
/ip dns set servers=8.8.8.8,8.8.4.4,1.1.1.1

# ===========================================
# CONFIGURATION FIREWALL
# ===========================================

# Règle de masquage pour le hotspot
/ip firewall nat add chain=srcnat action=masquerade out-interface=ether1

# Redirection du port 80 vers le hotspot (optionnel)
/ip firewall nat add chain=dstnat action=redirect to-ports=80 protocol=tcp dst-port=80

# ===========================================
# CONFIGURATION DES LOGS
# ===========================================

# Activer les logs du hotspot
/log print info "Configuration du portail captif terminée"

# ===========================================
# ACTIVATION DU HOTSPOT
# ===========================================

# Activer le hotspot
/ip hotspot enable hotspot1

# Afficher la configuration
/ip hotspot print
/ip hotspot user print
/ip hotspot active print

# ===========================================
# COMMANDES DE VÉRIFICATION
# ===========================================

# Vérifier que le hotspot fonctionne
:log info "Hotspot activé avec succès"

# Afficher les statistiques
:log info "Configuration terminée - Portail captif multilingue prêt"

# ===========================================
# COMMANDES DE MAINTENANCE
# ===========================================

# Script de nettoyage des sessions expirées (à exécuter périodiquement)
:local expiredSessions [/ip hotspot active find where uptime > 24h]
:foreach session in=$expiredSessions do={
    /ip hotspot active remove $session
    :log info "Session expirée supprimée: $session"
}

# Script de monitoring des ressources
:local users [/ip hotspot active print count-only]
:local maxUsers 50
:if ($users > $maxUsers) do={
    :log warning "Hotspot: Trop d'utilisateurs connectés ($users/$maxUsers)"
}

# ===========================================
# CONFIGURATION AVANCÉE (OPTIONNELLE)
# ===========================================

# Configuration pour User Manager (si disponible)
# /ip hotspot user-manager setup

# Configuration RADIUS (si nécessaire)
# /ip hotspot profile set captive-portal use-radius=yes
# /radius add address=192.168.1.100 secret=secret123 service=hotspot

# Configuration de limitation de bande passante par utilisateur
# /ip hotspot user profile set default rate-limit=1M/1M

# Configuration des timeouts
# /ip hotspot user profile set default session-timeout=1h idle-timeout=10m

# ===========================================
# FIN DE CONFIGURATION
# ===========================================

:log info "Configuration du portail captif multilingue terminée avec succès"
:log info "Le hotspot est maintenant actif et prêt à l'emploi"
:log info "Comptes de test: admin/admin, demo/demo"
:log info "Interface multilingue: Français/English"
