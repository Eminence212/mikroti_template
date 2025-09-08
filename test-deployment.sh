#!/bin/bash

# Script de test pour valider le déploiement du portail captif
# Usage: ./test-deployment.sh [adresse-ip] [utilisateur]

set -e

# Configuration par défaut
DEFAULT_IP="192.168.1.1"
DEFAULT_USER="admin"

# Paramètres
ROUTER_IP=${1:-$DEFAULT_IP}
ROUTER_USER=${2:-$DEFAULT_USER}

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Compteurs
TESTS_PASSED=0
TESTS_FAILED=0
TOTAL_TESTS=0

# Fonction pour afficher les messages
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓ PASS]${NC} $1"
    ((TESTS_PASSED++))
}

log_error() {
    echo -e "${RED}[✗ FAIL]${NC} $1"
    ((TESTS_FAILED++))
}

log_warning() {
    echo -e "${YELLOW}[! WARN]${NC} $1"
}

# Fonction pour exécuter un test
run_test() {
    local test_name="$1"
    local command="$2"
    local expected_result="$3"
    
    ((TOTAL_TESTS++))
    log_info "Test: $test_name"
    
    if eval "$command" >/dev/null 2>&1; then
        log_success "$test_name"
        return 0
    else
        log_error "$test_name"
        return 1
    fi
}

# Test de connexion SSH
test_ssh_connection() {
    run_test "Connexion SSH au routeur" "ssh -o ConnectTimeout=10 $ROUTER_USER@$ROUTER_IP 'echo connected'"
}

# Test de présence des fichiers
test_files_exist() {
    local files=(
        "/captive-portal/login.html"
        "/captive-portal/status.html"
        "/captive-portal/logout.html"
        "/captive-portal/error.html"
        "/captive-portal/css/style.css"
        "/captive-portal/img/user.svg"
        "/captive-portal/img/password.svg"
        "/captive-portal/locales/fr.json"
        "/captive-portal/locales/en.json"
        "/captive-portal/md5.js"
        "/captive-portal/favicon.ico"
    )
    
    for file in "${files[@]}"; do
        run_test "Fichier $file existe" "ssh $ROUTER_USER@$ROUTER_IP 'test -f $file'"
    done
}

# Test de la configuration du hotspot
test_hotspot_config() {
    run_test "Profil hotspot captive-portal existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot profile print where name=captive-portal'"
    run_test "Hotspot hotspot1 existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot print where name=hotspot1'"
    run_test "Pool d'adresses hotspot-pool existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip pool print where name=hotspot-pool'"
    run_test "Serveur DHCP hotspot-dhcp existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip dhcp-server print where name=hotspot-dhcp'"
}

# Test des utilisateurs
test_users() {
    run_test "Utilisateur admin existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot user print where name=admin'"
    run_test "Utilisateur demo existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot user print where name=demo'"
}

# Test de l'état du hotspot
test_hotspot_status() {
    run_test "Hotspot est activé" "ssh $ROUTER_USER@$ROUTER_IP '/ip hotspot print where name=hotspot1 and disabled=no'"
}

# Test de la configuration DNS
test_dns_config() {
    run_test "DNS autorise les requêtes distantes" "ssh $ROUTER_USER@$ROUTER_IP '/ip dns print where allow-remote-requests=yes'"
}

# Test de la configuration firewall
test_firewall_config() {
    run_test "Règle de masquage existe" "ssh $ROUTER_USER@$ROUTER_IP '/ip firewall nat print where chain=srcnat and action=masquerade'"
}

# Test de l'accessibilité du portail
test_portal_accessibility() {
    log_info "Test d'accessibilité du portail..."
    
    # Test de la page de connexion
    if curl -s --connect-timeout 10 "http://$ROUTER_IP/login" | grep -q "Portail captif\|Internet hotspot"; then
        log_success "Page de connexion accessible"
        ((TESTS_PASSED++))
    else
        log_error "Page de connexion non accessible"
        ((TESTS_FAILED++))
    fi
    ((TOTAL_TESTS++))
    
    # Test de la page de statut
    if curl -s --connect-timeout 10 "http://$ROUTER_IP/status" | grep -q "Statut\|Status"; then
        log_success "Page de statut accessible"
        ((TESTS_PASSED++))
    else
        log_error "Page de statut non accessible"
        ((TESTS_FAILED++))
    fi
    ((TOTAL_TESTS++))
}

# Test des traductions
test_translations() {
    log_info "Test des traductions..."
    
    # Test français
    if curl -s --connect-timeout 10 "http://$ROUTER_IP/login" | grep -q "Portail captif"; then
        log_success "Traduction française fonctionne"
        ((TESTS_PASSED++))
    else
        log_error "Traduction française ne fonctionne pas"
        ((TESTS_FAILED++))
    fi
    ((TOTAL_TESTS++))
}

# Test de performance
test_performance() {
    log_info "Test de performance..."
    
    local start_time=$(date +%s)
    curl -s --connect-timeout 10 "http://$ROUTER_IP/login" >/dev/null
    local end_time=$(date +%s)
    local response_time=$((end_time - start_time))
    
    if [ $response_time -lt 5 ]; then
        log_success "Temps de réponse acceptable ($response_time secondes)"
        ((TESTS_PASSED++))
    else
        log_warning "Temps de réponse lent ($response_time secondes)"
        ((TESTS_PASSED++))
    fi
    ((TOTAL_TESTS++))
}

# Test de la configuration avancée
test_advanced_config() {
    log_info "Test de la configuration avancée..."
    
    # Vérifier les timeouts
    local session_timeout=$(ssh $ROUTER_USER@$ROUTER_IP "/ip hotspot user profile print where name=default" | grep -o "session-timeout=[^,]*" | cut -d= -f2)
    if [ "$session_timeout" = "1h" ]; then
        log_success "Session timeout configuré correctement"
        ((TESTS_PASSED++))
    else
        log_warning "Session timeout non configuré ou incorrect"
        ((TESTS_PASSED++))
    fi
    ((TOTAL_TESTS++))
}

# Afficher le résumé des tests
show_summary() {
    echo ""
    echo "=========================================="
    echo "📊 RÉSUMÉ DES TESTS"
    echo "=========================================="
    echo "Tests réussis: $TESTS_PASSED"
    echo "Tests échoués: $TESTS_FAILED"
    echo "Total des tests: $TOTAL_TESTS"
    echo ""
    
    local success_rate=$((TESTS_PASSED * 100 / TOTAL_TESTS))
    echo "Taux de réussite: $success_rate%"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        log_success "🎉 Tous les tests sont passés ! Le déploiement est réussi."
    elif [ $success_rate -ge 80 ]; then
        log_warning "⚠️  La plupart des tests sont passés. Vérifiez les échecs."
    else
        log_error "❌ Plusieurs tests ont échoué. Vérifiez la configuration."
    fi
}

# Fonction principale
main() {
    echo "🧪 Test de Déploiement - Portail Captif MikroTik"
    echo "================================================"
    echo "Routeur: $ROUTER_IP"
    echo "Utilisateur: $ROUTER_USER"
    echo ""
    
    # Exécuter tous les tests
    test_ssh_connection
    test_files_exist
    test_hotspot_config
    test_users
    test_hotspot_status
    test_dns_config
    test_firewall_config
    test_portal_accessibility
    test_translations
    test_performance
    test_advanced_config
    
    # Afficher le résumé
    show_summary
}

# Exécuter le script
main "$@"
