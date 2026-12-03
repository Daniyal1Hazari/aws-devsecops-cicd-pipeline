#!/bin/sh
set -eu

# ==========================================
# AWS DEVSECOPS - DEPLOYMENT AND ROLLBACK
# ==========================================

REGISTRY="769455123537.dkr.ecr.ap-south-1.amazonaws.com"
REPOSITORY="aws-devsecops-cicd-pipeline"
IMAGE_TAG="build-${BUILD_NUMBER}"
IMAGE_URI="${REGISTRY}/${REPOSITORY}:${IMAGE_TAG}"

CONTAINER="devsecops-java-app"
HOST_PORT="127.0.0.1:8080"
HEALTH_URL="http://127.0.0.1:8080/health"

MEMORY_LIMIT="512m"
CPU_LIMIT="0.5"

PREVIOUS_IMAGE=""
PREVIOUS_BUILD=""
DOCKER_CONFIG_DIR=""

cleanup() {
    if [ -n "$DOCKER_CONFIG_DIR" ]; then
        docker --config "$DOCKER_CONFIG_DIR" logout "$REGISTRY" >/dev/null 2>&1 || true
        rm -rf "$DOCKER_CONFIG_DIR"
    fi
}

rollback() {
    echo "===== DEPLOYMENT FAILED: ROLLBACK STARTED ====="

    if [ -z "$PREVIOUS_IMAGE" ]; then
        echo "No previous image available for rollback."
        return 1
    fi

    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

    docker run -d \
        --name "$CONTAINER" \
        --restart unless-stopped \
        --memory "$MEMORY_LIMIT" \
        --cpus "$CPU_LIMIT" \
        -p "$HOST_PORT:8080" \
        -e "APP_BUILD_NUMBER=${PREVIOUS_BUILD:-Rollback}" \
        "$PREVIOUS_IMAGE"

    echo "Previous image restored: $PREVIOUS_IMAGE"

    attempt=1
    while [ "$attempt" -le 12 ]; do
        if curl -fsS "$HEALTH_URL"; then
            echo
            echo "===== ROLLBACK HEALTH CHECK PASSED ====="
            return 0
        fi

        sleep 5
        attempt=$((attempt + 1))
    done

    echo "===== ROLLBACK HEALTH CHECK FAILED ====="
    return 1
}

trap cleanup EXIT

echo "===== DEPLOYMENT DETAILS ====="
echo "Build Number: ${BUILD_NUMBER}"
echo "Image: ${IMAGE_URI}"

# Preserve the currently deployed image before replacement.
if docker inspect "$CONTAINER" >/dev/null 2>&1; then
    PREVIOUS_IMAGE=$(docker inspect 
        --format '{{.Config.Image}}' "$CONTAINER")

    PREVIOUS_BUILD=$(docker inspect \
        --format '{{range .Config.Env}}{{println .}}{{end}}' "$CONTAINER" \
        | sed -n 's/^APP_BUILD_NUMBER=//p' | head -n 1)

    echo "Previous image: $PREVIOUS_IMAGE"
else
    echo "No existing application container found."
fi

# Authenticate with Amazon ECR using the EC2 IAM role.
DOCKER_CONFIG_DIR=$(mktemp -d)
chmod 700 "$DOCKER_CONFIG_DIR"

aws ecr get-login-password --region ap-south-1 
    | docker --config "$DOCKER_CONFIG_DIR" login 
        --username AWS 
        --password-stdin "$REGISTRY"

# Pull the requested version.
docker --config "$DOCKER_CONFIG_DIR" pull "$IMAGE_URI"

# Replace the running application.
docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

docker run -d 
    --name "$CONTAINER" 
    --restart unless-stopped 
    --memory "$MEMORY_LIMIT" 
    --cpus "$CPU_LIMIT" 
    -p "$HOST_PORT:8080" 
    -e "APP_BUILD_NUMBER=${BUILD_NUMBER}" 
    -e "GIT_COMMIT=${GIT_COMMIT:-Not available}" 
    -e "APP_VERSION=${APP_VERSION:-1.0.0}" 
    -e "DEPLOY_ENVIRONMENT=${DEPLOY_ENVIRONMENT:-Development}" 
    -e "DEPLOYMENT_TIME=${DEPLOYMENT_TIME:-Not available}" 
    "$IMAGE_URI"

# Verify application health.
attempt=1
while [ "$attempt" -le 12 ]; do
    if curl -fsS "$HEALTH_URL"; then
        echo
        echo "===== DEPLOYMENT SUCCESSFUL ====="
        echo "Image: $IMAGE_URI"
        exit 0
    fi

    echo "Health check attempt $attempt failed."
    sleep 5
    attempt=$((attempt + 1))
done

echo "Application health verification failed."

if rollback; then
    echo "Previous deployment restored successfully."
else
    echo "CRITICAL: Automatic rollback did not restore a healthy application."
fi

exit 1
