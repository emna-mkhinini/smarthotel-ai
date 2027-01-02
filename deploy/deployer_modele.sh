
#!/bin/bash
set -euo pipefail

source "${1:-deploy/modele.env}"              # profil a deployer : deploy/modele.env par defaut

LLM_DIR=${LLM_DIR:-/opt/llm}
DEPOT=$(pwd)
NOM="$MODEL_NOM:$MODEL_VERSION"
FICHIER="$LLM_DIR/.modele-en-cours.gguf"

trap 'rm -f "$FICHIER"' EXIT

ollama() {
    (cd "$LLM_DIR" && docker compose exec -T ollama ollama "$@")
}

echo "== Modele demande : $NOM"

if ollama list | awk '{print $1}' | grep -Fx "$NOM" >/dev/null; then
    echo "Modele deja present dans Ollama"
else
    echo "== 1/3 Telechargement depuis S3"
    aws s3 cp "$MODEL_S3" "$FICHIER" --no-progress

    echo "== 2/3 Verification SHA-256"
    if ! echo "$MODEL_SHA256  $FICHIER" | sha256sum -c -; then
        echo "Empreinte incorrecte : deploiement annule"
        exit 1
    fi

    echo "== 3/3 Creation dans Ollama"

    cd "$LLM_DIR"

    docker compose cp "$FICHIER" ollama:/tmp/modele.gguf

    docker compose cp "$DEPOT/finetune/creer_modele.sh" ollama:/tmp/creer_modele.sh

    docker compose exec -T ollama sh /tmp/creer_modele.sh /tmp/modele.gguf "$NOM"

    rm -f "$FICHIER"
fi

echo "== Activation du modele $NOM"

case "$SYSTEM_PROMPT" in
    *'"'*) echo "Prompt invalide"; exit 1 ;;
esac

sed -i "s|^MODEL=.*|MODEL=$NOM|" "$LLM_DIR/.env"

sed -i '/^SYSTEM_PROMPT=/d' "$LLM_DIR/.env"

printf 'SYSTEM_PROMPT="%s"\n' "$SYSTEM_PROMPT" >> "$LLM_DIR/.env"

echo "Configuration SmartHotel AI mise a jour"
