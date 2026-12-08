# aws-architecture-patterns Infrastructure

| Part        | Value                         |
|-------------|-------------------------------|
| `project`   | `aws-arch-patterns`           |
| `env`       | `dev` \| `tst` \| `qa` \| `prd` |


## Resources (dev)

Region: `eu-west-1` (`var.aws_region` in `deployment/dev/variables.tf`). Terraform addresses are under `module.network.module.vpc.`

| Resource             | Name (`Name` tag)                    | Details                                   | Terraform address                       |
|----------------------|--------------------------------------|-------------------------------------------|-----------------------------------------|
| VPC                  | `aws-arch-patterns-dev-vpc`          | `10.10.0.0/20`, DNS support + hostnames on | `aws_vpc.vpc`                           |
| Public subnet        | `aws-arch-patterns-dev-pub-1a`       | `10.10.0.0/24`, eu-west-1a                | `aws_subnet.public["1a"]`               |
| Public subnet        | `aws-arch-patterns-dev-pub-1b`       | `10.10.1.0/24`, eu-west-1b                | `aws_subnet.public["1b"]`               |
| Public subnet        | `aws-arch-patterns-dev-pub-1c`       | `10.10.2.0/24`, eu-west-1c                | `aws_subnet.public["1c"]`               |
| Private subnet       | `aws-arch-patterns-dev-priv-1a`      | `10.10.4.0/22`, eu-west-1a                | `aws_subnet.private["1a"]`              |
| Private subnet       | `aws-arch-patterns-dev-priv-1b`      | `10.10.8.0/22`, eu-west-1b                | `aws_subnet.private["1b"]`              |
| Private subnet       | `aws-arch-patterns-dev-priv-1c`      | `10.10.12.0/22`, eu-west-1c               | `aws_subnet.private["1c"]`              |
| Internet gateway     | `aws-arch-patterns-dev-igw`          | attached to the VPC                       | `aws_internet_gateway.gw`               |
| Public route table   | `aws-arch-patterns-dev-pub-rt`       | `0.0.0.0/0` → internet gateway            | `aws_route_table.public_route_table`    |
| Private route table  | `aws-arch-patterns-dev-priv-rt`      | `0.0.0.0/0` → NAT gateway (if enabled)    | `aws_route_table.private_route_table`   |
| Elastic IP *         | `aws-arch-patterns-dev-1a-natgw-eip` | public IP for the NAT gateway             | `aws_eip.eip[0]`                        |
| NAT gateway *        | `aws-arch-patterns-dev-1a-natgw`     | in `pub-1a`, single AZ                    | `aws_nat_gateway.nat_gateway[0]`        |
| Private default route * | — (routes have no tags)              | private RT `0.0.0.0/0` → NAT              | `aws_route.private_nat[0]`              |
| RT associations (×6) | — (no tags)                          | each public subnet → pub-rt, each private subnet → priv-rt | `aws_route_table_association.public["1a".."1c"]`, `.private["1a".."1c"]` |

\* Only created when `enable_nat = true`: off by default everywhere; turn on per env in `deployment/<env>/variables.tf`. The NAT gateway + EIP cost roughly $35/month.

## IP plan (dev, `10.10.0.0/20`)

| Range            | Use                    |
|------------------|------------------------|
| `10.10.0.0/24`   | pub-1a                 |
| `10.10.1.0/24`   | pub-1b                 |
| `10.10.2.0/24`   | pub-1c                 |
| `10.10.3.0/24`   | **free**               |
| `10.10.4.0/22`   | priv-1a                |
| `10.10.8.0/22`   | priv-1b                |
| `10.10.12.0/22`  | priv-1c                |

## Terraform state

| Item       | Value                                              |
|------------|----------------------------------------------------|
| Bucket     | `akvcc-architecture-patterns-tfstate` (eu-west-1)  |
| Key        | `env:/<env>/infrastructure/akvcc.tfstate` (one workspace per env) |
| Locking    | S3 lockfile (`use_lockfile = true`)                |
| Encryption | on (`encrypt = true`)                              |
