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
| 5 | `ch05/ch05-vpc-regional` | The same VPC with a regional NAT gateway |

Every example creates real AWS resources, and some of them cost money while
they run. Use a sandbox account, and run `terraform destroy` when you finish.

Examples work with Terraform 1.11 or later and OpenTofu 1.11 or later. With OpenTofu,
replace `terraform` with `tofu` in each command.
