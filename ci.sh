#!/bin/bash

# Gestion stricte des erreurs
set -Eeuo pipefail

# Récupérer le premier argument
URL="${1:-}"

# Définir les chemins
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR/projet-ci"
LOG_FILE="$SCRIPT_DIR/ci.log"

# Fonction de journalisation
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

# Fonction pour récupérer le projet
recuperer_projet() {

    if [ -z "$URL" ]; then
        log "Erreur : URL du dépôt manquante."
        exit 1
    fi

    if [ -d "$PROJECT_DIR/.git" ]; then

        log "Le projet existe déjà. Mise à jour..."

        git -C "$PROJECT_DIR" pull 2>&1 | tee -a "$LOG_FILE"

    else

        if [ -e "$PROJECT_DIR" ]; then
            log "Erreur : le dossier existe mais n'est pas un dépôt Git."
            exit 1
        fi

        log "Clonage du dépôt..."

        git clone "$URL" "$PROJECT_DIR" 2>&1 | tee -a "$LOG_FILE"

    fi
}

# Fonction pour exécuter les tests
executer_tests() {

    log "Début des tests..."

    # Vérifier que le dépôt est bien un dépôt Git
    if ! git -C "$PROJECT_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        log "Erreur : dépôt Git invalide."
        exit 1
    fi

    # Simulation des tests
    log "Vérification du projet..."

    log "Tests simulés réussis."
}

# Gestion des erreurs inattendues
trap 'log "ERREUR : pipeline interrompu à la ligne $LINENO."; exit 1' ERR

# Début du pipeline
log "========== Début du pipeline CI =========="

# Étape 1 : récupération du projet
recuperer_projet

# Étape 2 : exécution des tests
executer_tests

# Fin du pipeline
log "========== Pipeline CI terminé avec succès =========="

exit 0
