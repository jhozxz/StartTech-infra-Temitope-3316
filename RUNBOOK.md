# Operations Runbook

## Troubleshooting

### Scenario 1: Site is Down
1. Check **CloudWatch Dashboard** for ALB 5xx errors.
2. Verify EC2 instances are `Healthy` in the Target Group.
3. Check Application Logs: `CloudWatch -> Log Groups -> /aws/ec2/starttech-backend`.

### Scenario 2: Pipeline Failed
1. **Frontend:** Check GitHub Actions logs. Verify AWS Credentials and S3 Bucket name.
2. **Backend:** If Docker build fails, check `Dockerfile`. If Deploy fails, check IAM permissions for the GitHub user.

### Disaster Recovery
* **Database:** MongoDB Atlas manages backups automatically.
* **Rollback:** Revert the Git commit to the previous version. The CI/CD pipeline will automatically redeploy the previous stable image.
