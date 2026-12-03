#!/bin/sh
set -eu

REGISTRY="769455123537.dkr.ecr.ap-south-1.amazonaws.com"
REPOSITORY="aws-devsecops-cicd-pipeline"
IMAGE_TAG="build-${BUILD_NUMBER}"
IMAGE_URI="${REGISTRY}/${REPOSITORY}:${IMAGE_TAG}"
CONTAINER="devsecops-java-app"

# Deployment metadata
APP_BUILD_NUMBER="${BUILD_NUMBER}"
GIT_COMMIT="${GIT_COMMIT:-unknown}"
APP_VERSION="1.0.0"
DEPLOY_ENVIRONMENT="AWS EC2 - Jenkins Agent"
DEPLOYMENT_TIME="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

# Read an environment variable from the existing container.
get_container_env() {
    docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$CONTAINER" \
        | sed -n "s/^$1=//p" | head -n 1
}

echo "===== DEPLOYMENT DETAILS ====="
echo "Build Number: ${APP_BUILD_NUMBER}"
echo "Git Commit: ${GIT_COMMIT}"
echo "App Version: ${APP_VERSION}"
echo "Environment: ${DEPLOY_ENVIRONMENT}"
echo "Deployment Time UTC: ${DEPLOYMENT_TIME}"
echo "Image: ${IMAGE_URI}"

echo "===== ECR LOGIN ====="
export DOCKER_CONFIG="$(mktemp -d)"
trap 'docker logout "$REGISTRY" >/dev/null 2>&1 || true; rm -rf "$DOCKER_CONFIG"' EXIT

aws ecr get-login-password --region ap-south-1 \
  | docker login --username AWS --password-stdin "$REGISTRY"

echo "===== PULL NEW IMAGE ====="
docker pull "$IMAGE_URI"

echo "===== SAVE PREVIOUS IMAGE AND METADATA ====="
OLD_IMAGE_ID=""

if docker inspect "$CONTAINER" >/dev/null 2>&1; then
    OLD_IMAGE_ID="$(docker inspect --format '{{.Image}}' "$CONTAINER")"

    OLD_BUILD_NUMBER="$(get_container_env APP_BUILD_NUMBER)"
    OLD_GIT_COMMIT="$(get_container_env GIT_COMMIT)"
    OLD_APP_VERSION="$(get_container_env APP_VERSION)"
    OLD_DEPLOY_ENVIRONMENT="$(get_container_env DEPLOY_ENVIRONMENT)"
    OLD_DEPLOYMENT_TIME="$(get_container_env DEPLOYMENT_TIME)"

    OLD_BUILD_NUMBER="${OLD_BUILD_NUMBER:-Local}"
    OLD_GIT_COMMIT="${OLD_GIT_COMMIT:-Not available}"
    OLD_APP_VERSION="${OLD_APP_VERSION:-1.0.0}"
    OLD_DEPLOY_ENVIRONMENT="${OLD_DEPLOY_ENVIRONMENT:-Development}"
    OLD_DEPLOYMENT_TIME="${OLD_DEPLOYMENT_TIME:-Not available}"

    echo "Previous image and metadata saved."
else
    echo "No previous container found. First deployment."
fi

echo "===== REMOVE PREVIOUS CONTAINER ====="
if [ -n "$OLD_IMAGE_ID" ]; then
    docker rm -f "$CONTAINER"
fi

echo "===== START NEW APPLICATION ====="
if ! docker run -d \
    --name "$CONTAINER" \
    --restart unless-stopped \
    --memory 512m \
    --cpus 0.5 \
    -p 127.0.0.1:8080:8080 \
    -e "APP_BUILD_NUMBER=${APP_BUILD_NUMBER}" \
    -e "GIT_COMMIT=${GIT_COMMIT}" \
    -e "APP_VERSION=${APP_VERSION}" \
    -e "DEPLOY_ENVIRONMENT=${DEPLOY_ENVIRONMENT}" \
    -e "DEPLOYMENT_TIME=${DEPLOYMENT_TIME}" \
    "$IMAGE_URI"; then

    echo "ERROR: New container failed to start."

    if [ -n "$OLD_IMAGE_ID" ]; then
        echo "===== RESTORING PREVIOUS IMAGE AND METADATA ====="

        docker rm -f "$CONTAINER" >/dev/null 2>&1 || true

        docker run -d \
            --name "$CONTAINER" \
            --restart unless-stopped \
            --memory 512m \
            --cpus 0.5 \
            -p 127.0.0.1:8080:8080 \
            -e "APP_BUILD_NUMBER=${OLD_BUILD_NUMBER}" \
            -e "GIT_COMMIT=${OLD_GIT_COMMIT}" \
            -e "APP_VERSION=${OLD_APP_VERSION}" \
            -e "DEPLOY_ENVIRONMENT=${OLD_DEPLOY_ENVIRONMENT}" \
            -e "DEPLOYMENT_TIME=${OLD_DEPLOYMENT_TIME}" \
            "$OLD_IMAGE_ID"

        ROLLBACK_HEALTHY=0

        for attempt in $(seq 1 15); do
            if curl -fsS --max-time 3 http://127.0.0.1:8080/health; then
                echo
                ROLLBACK_HEALTHY=1
                break
            fi
            sleep 2
        done

        if [ "$ROLLBACK_HEALTHY" -ne 1 ]; then
            echo "CRITICAL: Rollback health check failed."
            exit 1
        fi

        echo "ROLLBACK HEALTH CHECK PASSED"
    fi

    exit 1
fi

echo "===== VERIFY NEW APPLICATION HEALTH ====="
HEALTHY=0

for attempt in $(seq 1 30); do
    if curl -fsS --max-time 3 http://127.0.0.1:8080/health; then
        echo
        HEALTHY=1
        break
    fi

    echo "Health check attempt ${attempt}/30; waiting..."
    sleep 2
done

if [ "$HEALTHY" -ne 1 ]; then
    echo "ERROR: New application failed health check."

    docker logs --tail 30 "$CONTAINER" || true
    docker rm -f "$CONTAINER" || true

    if [ -n "$OLD_IMAGE_ID" ]; then
        echo "===== ROLLBACK TO PREVIOUS IMAGE ====="

        docker run -d \
            --name "$CONTAINER" \
            --restart unless-stopped \
            --memory 512m \
            --cpus 0.5 \
            -p 127.0.0.1:8080:8080 \
            -e "APP_BUILD_NUMBER=${OLD_BUILD_NUMBER}" \
            -e "GIT_COMMIT=${OLD_GIT_COMMIT}" \
            -e "APP_VERSION=${OLD_APP_VERSION}" \
            -e "DEPLOY_ENVIRONMENT=${OLD_DEPLOY_ENVIRONMENT}" \
            -e "DEPLOYMENT_TIME=${OLD_DEPLOYMENT_TIME}" \
            "$OLD_IMAGE_ID"

        ROLLBACK_HEALTHY=0

        for attempt in $(seq 1 15); do
            if curl -fsS --max-time 3 http://127.0.0.1:8080/health; then
                echo
                ROLLBACK_HEALTHY=1
                break
            fi

            sleep 2
        done

        if [ "$ROLLBACK_HEALTHY" -ne 1 ]; then
            echo "CRITICAL: Previous image restored but health check failed."
            exit 1
        fi

        echo "ROLLBACK HEALTH CHECK PASSED"
    else
        echo "No previous image available for rollback."
    fi

    exit 1
fi

echo "===== DEPLOYMENT SUCCESSFUL ====="
echo "Deployed image: ${IMAGE_URI}"

docker ps --filter "name=${CONTAINER}"

echo "===== DEPLOYMENT COMPLETE ====="
