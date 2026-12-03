
#!/bin/sh
set -eu

# ==========================================
# AWS DEVSECOPS - DEPLOYMENT AND ROLLBACK
# ==========================================

REGION="ap-south-1"
REGISTRY="769455123537.dkr.ecr.${REGION}.amazonaws.com"
REPOSITORY="aws-devsecops-cicd-pipeline"

: "${BUILD_NUMBER:?BUILD_NUMBER environment variable is required}"

IMAGE_TAG="build-${BUILD_NUMBER}"
IMAGE_URI="${REGISTRY}/${REPOSITORY}:${IMAGE_TAG}"

CONTAINER="devsecops-java-app"
HOST_PORT="127.0.0.1:8080"
HEALTH_URL="http://127.0.0.1:8080/health"

MEMORY_LIMIT="512m"
CPU_LIMIT="0.5"

PREVIOUS_IMAGE_ID=""
PREVIOUS_IMAGE_REF=""
PREVIOUS_BUILD=""
PREVIOUS_GIT_COMMIT=""
PREVIOUS_APP_VERSION=""
PREVIOUS_DEPLOY_ENVIRONMENT=""
PREVIOUS_DEPLOYMENT_TIME=""
DOCKER_CONFIG_DIR=""

cleanup() {
    if [ -n "$DOCKER_CONFIG_DIR" ]; then
        docker --config "$DOCKER_CONFIG_DIR" logout "$REGISTRY" \
            >/dev/null 2>&1 || true
        rm -rf "$DOCKER_CONFIG_DIR"
    fi
}

get_container_env() {
    docker inspect \
        --format '{{range .Config.Env}}{{println .}}{{end}}' "$CONTAINER" \
        | sed -n "s/^$1=//p" \
        | head -n 1
}

rollback() {
    echo "===== DEPLOYMENT FAILED: ROLLBACK STARTED ====="

    if [ -z "$PREVIOUS_IMAGE_ID" ]; then
        echo "No previous image available for rollback."
        return 1
    fi

    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

    if ! docker run -d \
        --name "$CONTAINER" \
        --restart unless-stopped \
        --memory "$MEMORY_LIMIT" \
        --cpus "$CPU_LIMIT" \
        -p "$HOST_PORT:8080" \
        -e "APP_BUILD_NUMBER=${PREVIOUS_BUILD:-Rollback}" \
        -e "GIT_COMMIT=${PREVIOUS_GIT_COMMIT:-Not available}" \
        -e "APP_VERSION=${PREVIOUS_APP_VERSION:-1.0.0}" \
        -e "DEPLOY_ENVIRONMENT=${PREVIOUS_DEPLOY_ENVIRONMENT:-Development}" \
        -e "DEPLOYMENT_TIME=${PREVIOUS_DEPLOYMENT_TIME:-Not available}" \
        "$PREVIOUS_IMAGE_ID"; then
        echo "ERROR: Previous container could not be started."
        return 1
    fi

    echo "Previous image restored: ${PREVIOUS_IMAGE_REF:-$PREVIOUS_IMAGE_ID}"

    attempt=1
    while [ "$attempt" -le 12 ]; do
        if curl -fsS "$HEALTH_URL"; then
            echo
            echo "===== ROLLBACK HEALTH CHECK PASSED ====="
            return 0
        fi

        echo "Rollback health check attempt $attempt failed."
        sleep 5
        attempt=$((attempt + 1))
    done

    echo "===== ROLLBACK HEALTH CHECK FAILED ====="
    return 1
}

trap cleanup EXIT

echo "===== DEPLOYMENT DETAILS ====="
echo "Build Number: $BUILD_NUMBER"
echo "Image: $IMAGE_URI"

# Capture the previous image and runtime environment.
if docker inspect "$CONTAINER" >/dev/null 2>&1; then
    PREVIOUS_IMAGE_ID=$(docker inspect \
        --format '{{.Image}}' "$CONTAINER")

    PREVIOUS_IMAGE_REF=$(docker inspect \
        --format '{{.Config.Image}}' "$CONTAINER")

    PREVIOUS_BUILD=$(get_container_env APP_BUILD_NUMBER)
    PREVIOUS_GIT_COMMIT=$(get_container_env GIT_COMMIT)
    PREVIOUS_APP_VERSION=$(get_container_env APP_VERSION)
    PREVIOUS_DEPLOY_ENVIRONMENT=$(get_container_env DEPLOY_ENVIRONMENT)
    PREVIOUS_DEPLOYMENT_TIME=$(get_container_env DEPLOYMENT_TIME)

    echo "Previous image reference: $PREVIOUS_IMAGE_REF"
    echo "Previous image ID: $PREVIOUS_IMAGE_ID"
    echo "Previous build: ${PREVIOUS_BUILD:-Unknown}"
else
    echo "No existing application container found."
fi

# Authenticate with Amazon ECR using the EC2 IAM role.
DOCKER_CONFIG_DIR=$(mktemp -d)
chmod 700 "$DOCKER_CONFIG_DIR"

if ! aws ecr get-login-password --region "$REGION" \
    | docker --config "$DOCKER_CONFIG_DIR" login \
        --username AWS \
        --password-stdin "$REGISTRY"; then
    echo "ERROR: Amazon ECR authentication failed."
    exit 1
fi

# Pull the requested image before replacing the application.
if ! docker --config "$DOCKER_CONFIG_DIR" pull "$IMAGE_URI"; then
    echo "ERROR: Unable to pull image $IMAGE_URI."
    exit 1
fi

# Replace the running application.
docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

if ! docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    --memory "$MEMORY_LIMIT" \
    --cpus "$CPU_LIMIT" \
    -p "$HOST_PORT:8080" \
    -e "APP_BUILD_NUMBER=${BUILD_NUMBER}" \
    -e "GIT_COMMIT=${GIT_COMMIT:-Not available}" \
    -e "APP_VERSION=${APP_VERSION:-1.0.0}" \
    -e "DEPLOY_ENVIRONMENT=${DEPLOY_ENVIRONMENT:-Development}" \
    -e "DEPLOYMENT_TIME=${DEPLOYMENT_TIME:-Not available}" \
    "$IMAGE_URI"; then
    echo "ERROR: New application container failed to start."

    if rollback; then
        echo "Previous deployment restored successfully."
    else
        echo "CRITICAL: Automatic rollback failed."
    fi

    exit 1
fi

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
