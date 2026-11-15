#!/usr/bin/env bash

# Crée les 3 pipelines Jenkins indépendants (Catalogue, Panier, Commandes)
# dans l'instance Jenkins locale, via l'API REST.
#
# Utilisation :
#   JENKINS_PASSWORD=xxxx ./scripts/create-jenkins-jobs.sh
#
# Variables d'environnement :
#   JENKINS_URL      (défaut : http://localhost:8088)
#   JENKINS_USER     (défaut : admin)
#   JENKINS_PASSWORD (requis : mot de passe admin ou token API)
#   GIT_REPO         (défaut : URL du dépôt GitHub du projet)
#   GITHUB_CREDENTIAL_ID (défaut : credential GitHub déjà configuré dans Jenkins)

set -Eeuo pipefail

JENKINS_URL="${JENKINS_URL:-http://localhost:8088}"
JENKINS_USER="${JENKINS_USER:-admin}"
JENKINS_PASSWORD="${JENKINS_PASSWORD:?Définir JENKINS_PASSWORD (mot de passe admin Jenkins)}"
GIT_REPO="${GIT_REPO:-https://github.com/OuzzikiLhoussaine/pr-ouzziki-devOps2.git}"
GITHUB_CREDENTIAL_ID="${GITHUB_CREDENTIAL_ID:-b3910bb6-02ed-4a6b-bbcd-12fc1cd7ea94}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PIPELINES_DIR="${SCRIPT_DIR}/../ci/jenkins/pipelines"

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Erreur : la commande '$1' est nécessaire." >&2
    exit 1
  fi
}

require_command curl
require_command python3

# --- Récupération du crumb CSRF (nécessaire avec un mot de passe) ---
# Le crumb est lié à la session : réutiliser le même cookie de session
# pour le crumb et pour les requêtes qui suivent.
COOKIE_JAR=$(mktemp)
trap 'rm -f "${COOKIE_JAR}"' EXIT

echo "Récupération du crumb CSRF..."
CRUMB_JSON=$(curl -s --fail --user "${JENKINS_USER}:${JENKINS_PASSWORD}" \
  --cookie-jar "${COOKIE_JAR}" \
  "${JENKINS_URL}/crumbIssuer/api/json")
CRUMB_FIELD=$(echo "${CRUMB_JSON}" | python3 -c 'import sys, json; print(json.load(sys.stdin)["crumbRequestField"])')
CRUMB_VALUE=$(echo "${CRUMB_JSON}" | python3 -c 'import sys, json; print(json.load(sys.stdin)["crumb"])')

post() {
  curl -s --fail \
    --user "${JENKINS_USER}:${JENKINS_PASSWORD}" \
    --cookie "${COOKIE_JAR}" \
    --header "${CRUMB_FIELD}: ${CRUMB_VALUE}" \
    --header "Content-Type: application/xml" \
    --data-binary "@-" \
    "$1"
}

job_exists() {
  curl -s --fail \
    --user "${JENKINS_USER}:${JENKINS_PASSWORD}" \
    "${JENKINS_URL}/job/${1}/api/json" >/dev/null
}

create_job() {
  local name="$1"
  local description="$2"
  local script_path="$3"

  local body_xml
  body_xml=$(cat <<EOF
<?xml version='1.1' encoding='UTF-8'?>
<flow-definition plugin="workflow-job">
  <description>${description}</description>
  <keepDependencies>false</keepDependencies>
  <properties>
    <org.jenkinsci.plugins.workflow.job.properties.DisableConcurrentBuildsJobProperty/>
  </properties>
  <definition class="org.jenkinsci.plugins.workflow.cps.CpsScmFlowDefinition" plugin="workflow-cps">
    <scm class="hudson.plugins.git.GitSCM" plugin="git">
      <configVersion>2</configVersion>
      <userRemoteConfigs>
        <hudson.plugins.git.UserRemoteConfig>
          <url>${GIT_REPO}</url>
          <credentialsId>${GITHUB_CREDENTIAL_ID}</credentialsId>
        </hudson.plugins.git.UserRemoteConfig>
      </userRemoteConfigs>
      <branches>
        <hudson.plugins.git.BranchSpec>
          <name>*/main</name>
        </hudson.plugins.git.BranchSpec>
      </branches>
      <doGenerateSubmoduleConfigurations>false</doGenerateSubmoduleConfigurations>
      <submoduleCfg class="list"/>
    </scm>
    <scriptPath>${script_path}</scriptPath>
    <lightweight>true</lightweight>
  </definition>
  <triggers/>
  <disabled>false</disabled>
</flow-definition>
EOF
)

  if job_exists "${name}"; then
    echo "  le job existe déjà — mise à jour de sa configuration..."
    echo "${body_xml}" | post "${JENKINS_URL}/job/${name}/config.xml"
  else
    echo "${body_xml}" | post "${JENKINS_URL}/createItem?name=${name}"
  fi

  echo "  OK — ${JENKINS_URL}/job/${name}/"
}

test -f "${PIPELINES_DIR}/catalogue/Jenkinsfile"
test -f "${PIPELINES_DIR}/panier/Jenkinsfile"
test -f "${PIPELINES_DIR}/commandes/Jenkinsfile"

create_job "shopflow-catalogue" "Pipeline indépendant du microservice Catalogue (ShopFlow)" "ci/jenkins/pipelines/catalogue/Jenkinsfile"
create_job "shopflow-panier" "Pipeline indépendant du microservice Panier (ShopFlow)" "ci/jenkins/pipelines/panier/Jenkinsfile"
create_job "shopflow-commandes" "Pipeline indépendant du microservice Commandes (ShopFlow)" "ci/jenkins/pipelines/commandes/Jenkinsfile"

echo
echo "Les 3 pipelines indépendants sont créés."
echo "Lancer un build : ${JENKINS_URL}/job/shopflow-catalogue/  →  Build with Parameters"
