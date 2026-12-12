# Shop platform

The capstone from Chapter 22 of *Terraform for AWS*: the Retail Store
sample app on ECS Fargate, in three environments, delivered by a
dev -> stage -> main pipeline.

To use it as a repository of its own, copy this directory and rename
`github/` to `.github/`.

```text
live/<env>/network   VPC, subnets, NAT, endpoints, security groups
live/<env>/data      Aurora PostgreSQL, DynamoDB, Valkey
live/<env>/app       ECS cluster, load balancer, five services
modules/             network, data, retail-app, retail-service,
                     network-lookup, data-lookup
policy/              Conftest policies (Chapters 19 and 21)
github/              workflows, actions and scripts (Chapters 17-21)
```

Apply each environment in layer order: network, data, app. Destroy in
reverse order, after `terraform apply -var protect=false` in data and app.

The environments can share one AWS account: names, SSM paths and state
keys all include the environment. For the pipeline, give the per-environment
repository variables, such as `STATE_BUCKET_DEV`, `STATE_BUCKET_STAGE` and
`STATE_BUCKET_PROD`, the same values.
