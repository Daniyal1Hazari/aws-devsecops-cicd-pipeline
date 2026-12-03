# Deployment Rollback Testing Report

## 1. Objective

The objective of this test was to verify that the deployment script can recover from an unsuccessful application deployment by restoring the previously working Docker image.

## 2. Rollback Mechanism

The deployment script implements the following recovery process:

1. Identify and preserve the currently deployed image.
2. Attempt to pull the requested Docker image from Amazon ECR.
3. Stop and replace the existing application container.
4. Start the new container with the required configuration.
5. Check the application health endpoint.
6. If health verification fails, restore the previous working image.
7. Verify the restored application health.

## 3. Test Scenario

An intentional deployment failure was simulated using the following image tag:

```text
rollback-test-bad-20261203
```

The purpose was to verify the recovery behavior when a deployment cannot be completed successfully.

## 4. Recorded Test Results

| Test activity | Recorded result |
|---|---|
| Previous working image identified | Successful |
| Invalid deployment image tested | Successful test setup |
| Deployment failure detected | Successful |
| Rollback initiated | Successful |
| Previous image restored | Successful |
| Post-rollback health verification | Successful |

The rollback test restored the previous working image associated with Build #12.

The Jenkins test build was expected to report failure because the test intentionally exercised an unsuccessful deployment scenario. This was not a normal successful application deployment.

## 5. Health Verification

The application health endpoint was checked after rollback:

```bash
curl -fsS http://127.0.0.1:8080/health
```

Recorded healthy response:

```json
{
  "status": "UP"
}
```

## 6. Why Rollback Matters

Automated rollback helps reduce deployment risk by restoring the previous working application version when a new deployment fails its health verification.

This improves recovery capability and reduces the need for manual container restoration.

## 7. Evidence

Supporting screenshots and logs should be stored in:

```text
docs/screenshots/
```

Recommended evidence:

- Intentional failed deployment output
- Rollback execution logs
- Previous Docker image restoration
- Running application container after rollback
- Successful post-rollback health response

## 8. Conclusion

The recorded rollback test demonstrated that the deployment script could detect an unsuccessful deployment, restore the previous working image, and verify application health.

The test validates the rollback behavior exercised during this project; it does not imply that every possible deployment failure scenario has been tested.
