# Terraform for AWS: companion code

Code examples for the book *Terraform for AWS*.

Each chapter has its own folder, and each example inside it is a complete,
self-contained Terraform configuration. Run the usual workflow from inside an
example folder:

```text
cd ch02/ch02-static-site
terraform init
terraform plan
terraform apply
terraform destroy
```

| Chapter | Example | What it builds |
| --- | --- | --- |
| 2 | `ch02/ch02-static-site` | A static website hosted in Amazon S3 |
| 2 | `ch02/ch02-budget` | A monthly AWS Budgets alert |
| 3 | `ch03/ch03-buckets` | Several S3 buckets driven by one variable |
| 4 | `ch04/ch04-multi-region` | A guarded provider and one bucket per region |
| 5 | `ch05/ch05-vpc` | A multi-AZ VPC with public, private and database subnets |
| 6 | `ch06/ch06-iam` | An app role, a permissions boundary and a GitHub OIDC role |
| 7 | `ch07/ch07-web` | An ALB and Auto Scaling group web tier, plus a Packer template |
| 8 | `ch08/ch08-ecs` | ECS on Fargate: Podinfo and the Retail Store UI and catalog |
| 9 | `ch09/ch09-eks` | EKS Auto Mode cluster, access entries, Pod Identity and Kubernetes manifests |
| 10 | `ch10/ch10-serverless` | Lambda, layers and aliases, an HTTP API, and EventBridge, SQS and SNS |
| 11 | `ch11/ch11-data` | S3 with replication, Aurora PostgreSQL, DynamoDB and Valkey, with deletion protection |
| 12 | `ch12/ch12-edge` | Route 53, ACM, a private S3 site behind CloudFront, and AWS WAF |
| 13 | `ch13/ch13-state-bootstrap` | The S3 bucket that holds Terraform state for the rest of the book |
| 13 | `ch13/ch13-state-demo` | S3 backend with native locking, ephemeral and write-only secrets |
| 14 | `ch14/modules` | Three reusable modules: `acm-certificate`, `waf-web-acl` and `static-site` |
| 14 | `ch14/ch14-site` | The Chapter 12 website, composed from the three modules |
| 15 | `ch15/modules/network` | A small VPC module that publishes its IDs to SSM |
| 15 | `ch15/live` | `network` and `app` stacks in `dev`, `stage` (added in Chapter 17) and `prod`, one directory each |
| 16 | `ch16/ch16-organization` | OUs, service control policies and member accounts (management account) |
| 16 | `ch16/ch16-deploy-role` | The `terraform-deploy` role created in each account |
| 16 | `ch16/ch16-cross-account` | Deploying into an account through its deploy role |
| 16 | `ch16/ch16-org-trail` | Organization trail in the management account, bucket in the log-archive account |
| 16 | `ch16/ch16-network-hub` | A Transit Gateway with route tables, shared through AWS RAM |
| 16 | `ch16/ch16-network-spoke` | A VPC attached to the hub, accepted and routed across accounts |
| 17 | `ch17/ch17-ci-roles` | OIDC plan role and one apply role per environment, scoped to state prefixes |
| 17 | `ch17/github` | The `dev` → `stage` → `main` workflow, setup action and scripts; copy into `.github/` |
| 17 | `ch17/gitlab` | The same pipeline for GitLab CI |
| 18 | `ch18/modules/network` | The network module with conditions, unit and integration tests, and Terratest |
| 18 | `ch18/github` | Workflow for static analysis, unit tests and nightly integration tests |
| 19 | `ch19/ch19-secrets` | A KMS key with a least-privilege key policy, and secrets kept out of state |
| 19 | `ch19/ch19-guardrails` | Account defaults: EBS encryption, public access blocks, IMDSv2, Access Analyzer |
| 19 | `ch19/policy` | Conftest (OPA) policies for Terraform plans, with tests |
| 19 | `ch19/tfpolicy`, `ch19/sentinel` | The same rule in Terraform policy and Sentinel |
| 19 | `ch19/github`, `ch19/org` | A policy-check action for CI, and an encryption SCP for Chapter 16 |
| 20 | `ch20/ch20-drift` | A small stack to practise finding and fixing drift on |
| 20 | `ch20/scripts`, `ch20/github` | Nightly drift check that opens an issue, and a Dependabot config |
| 20 | `ch20/ch20-import` | Finding log groups with `terraform query` and importing them with `for_each` |
| 20 | `ch20/ch20-refactor` | Moving resources into a module, then into another stack |
| 21 | `ch21/ch21-cost-controls` | Cost allocation tags, budgets per environment, and anomaly alerts |
| 21 | `ch21/org`, `ch21/policy` | A tag policy for Chapter 16, and Conftest rules that require tags |
| 21 | `ch21/infracost`, `ch21/github` | Infracost config, usage estimates, and a pull request workflow |
| 21 | `ch21/ch08-additions` | Scaling Podinfo to zero outside office hours |
| 22 | `ch22/platform` | Capstone: the Retail Store app in dev, stage and prod, as a repository of its own |
| 23 | `ch23/cycle`, `ch23/unknown-for-each` | Two common errors, each with a broken and a fixed version |
| B | `appendix-b` | A CloudFormation stack, and the Terraform that takes it over |

Every example creates real AWS resources, and some of them cost money while
they run. Use a sandbox account, and run `terraform destroy` when you finish.

Examples work with both Terraform (1.5 or later) and OpenTofu. With OpenTofu,
replace `terraform` with `tofu` in each command.
