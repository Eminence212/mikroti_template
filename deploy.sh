#!/bin/bash

# Script de déploiement pour MikroTik Captive Portal
# Usage: ./deploy.sh [adresse-ip] [utilisateur] [mot-de-passe]

set -e

# Configuration par défaut
DEFAULT_IP="192.168.1.1"
DEFAULT_USER="admin"
DEFAULT_PASS=""

# Paramètres
ROUTER_IP=${1:-$DEFAULT_IP}
ROUTER_USER=${2:-$DEFAULT_USER}
ROUTER_PASS=${3:-$DEFAULT_PASS}

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonction pour afficher les messages
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Vérifier les prérequis
check_prerequisites() {
    log_info "Vérification des prérequis..."
    
    # Vérifier si scp est disponible
    if ! command -v scp &> /dev/null; then
        log_error "SCP n'est pas installé. Veuillez l'installer."
        exit 1
    fi
    
    # Vérifier si ssh est disponible
    if ! command -v ssh &> /dev/null; then
        log_error "SSH n'est pas installé. Veuillez l'installer."
        exit 1
    fi
    
    log_success "Prérequis vérifiés"
}

# Tester la connexion au routeur
test_connection() {
    log_info "Test de connexion au routeur $ROUTER_IP..."
    
    if [ -z "$ROUTER_PASS" ]; then
        log_warning "Mot de passe non fourni. Utilisation de l'authentification par clé SSH."
    fi
    
    # Test de connexion SSH
    if ssh -o ConnectTimeout=10 -o BatchMode=yes $ROUTER_USER@$ROUTER_IP "echo 'Connexion réussie'" 2>/dev/null; then
        log_success "Connexion SSH réussie"
    else
        log_error "Impossible de se connecter au routeur. Vérifiez l'adresse IP et les identifiants."
        exit 1
    fi
}

# Créer le dossier sur le routeur
create_directory() {
    log_info "Création du dossier captive-portal sur le routeur..."
    
    ssh $ROUTER_USER@$ROUTER_IP "mkdir -p /captive-portal/css /captive-portal/img /captive-portal/locales /captive-portal/xml"
    
    if [ $? -eq 0 ]; then
        log_success "Dossier créé avec succès"
    else
        log_error "Erreur lors de la création du dossier"
        exit 1
    fi
}

# Uploader les fichiers
upload_files() {
    log_info "Upload des fichiers..."
    
    # Fichiers HTML principaux
    log_info "Upload des fichiers HTML..."
    scp mikrotik/*.html $ROUTER_USER@$ROUTER_IP:/captive-portal/
    
    # Fichiers CSS
    log_info "Upload des fichiers CSS..."
    scp css/style.css $ROUTER_USER@$ROUTER_IP:/captive-portal/css/
    
    # Fichiers d'images
    log_info "Upload des fichiers d'images..."
    scp img/*.svg $ROUTER_USER@$ROUTER_IP:/captive-portal/img/
    scp favicon.ico $ROUTER_USER@$ROUTER_IP:/captive-portal/
    
    # Fichiers de traduction
    log_info "Upload des fichiers de traduction..."
    scp locales/*.json $ROUTER_USER@$ROUTER_IP:/captive-portal/locales/
    
    # Fichiers JavaScript
    log_info "Upload des fichiers JavaScript..."
    scp md5.js $ROUTER_USER@$ROUTER_IP:/captive-portal/
    
    # Fichiers XML (si présents)
    if [ -d "xml" ]; then
        log_info "Upload des fichiers XML..."
        scp xml/* $ROUTER_USER@$ROUTER_IP:/captive-portal/xml/
    fi
    
    log_success "Tous les fichiers uploadés avec succès"
}

# Configurer le hotspot
configure_hotspot() {
    log_info "Configuration du hotspot..."
    
    # Script de configuration MikroTik
    cat << EOF | ssh $ROUTER_USER@$ROUTER_IP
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

# Afficher la configuration
/ip hotspot print
/ip hotspot user print
EOF

    if [ $? -eq 0 ]; then
        log_success "Configuration du hotspot terminée"
    else
        log_error "Erreur lors de la configuration du hotspot"
        exit 1
    fi
}

# Vérifier le déploiement
verify_deployment() {
    log_info "Vérification du déploiement..."
    
    # Vérifier que les fichiers sont présents
    ssh $ROUTER_USER@$ROUTER_IP "ls -la /captive-portal/"
    
    # Vérifier la configuration du hotspot
    ssh $ROUTER_USER@$ROUTER_IP "/ip hotspot print"
    
    log_success "Déploiement vérifié avec succès"
}

# Afficher les informations de connexion
show_connection_info() {
    log_success "Déploiement terminé avec succès !"
    echo ""
    echo "📋 Informations de connexion :"
    echo "   Routeur IP: $ROUTER_IP"
    echo "   Interface hotspot: ether2"
    echo "   Pool d'adresses: 192.168.1.10-192.168.1.100"
    echo ""
    echo "🔑 Comptes de test :"
    echo "   admin / admin (utilisateur normal)"
    echo "   demo / demo (utilisateur d'essai)"
    echo ""
    echo "🌐 Test du portail :"
    echo "   1. Connectez-vous au Wi-Fi du hotspot"
    echo "   2. Ouvrez un navigateur"
    echo "   3. Vous devriez être redirigé vers le portail captif"
    echo "   4. Testez les langues 🇫🇷/🇬🇧"
    echo ""
    echo "🔧 Commandes utiles :"
    echo "   Voir les sessions actives: ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot active print'"
    echo "   Redémarrer le hotspot: ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot disable hotspot1; /ip hotspot enable hotspot1'"
    echo "   Voir les logs: ssh $ROUTER_USER@$ROUTER_IP '/log print where topics~\"hotspot\"'"
}

# Fonction principale
main() {
    echo "🚀 Déploiement du Portail Captif MikroTik"
    echo "=========================================="
    echo ""
    
    # Vérifier les arguments
    if [ $# -eq 0 ]; then
        echo "Usage: $0 [adresse-ip] [utilisateur] [mot-de-passe]"
        echo ""
        echo "Exemples :"
        echo "  $0 192.168.1.1 admin"
        echo "  $0 192.168.1.1 admin password123"
        echo ""
        read -p "Voulez-vous continuer avec les paramètres par défaut ? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    
    check_prerequisites
    test_connection
    create_directory
    upload_files
    configure_hotspot
    verify_deployment
    show_connection_info
}

# Exécuter le script
main "$@"
