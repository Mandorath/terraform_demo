# Task 1

1. Create a provider.tf file and configure the AWS provider, make sure it uses version 5 or higher and ensure the eu-west-1 region is used.
2. Create a security group
a. Give the security resource the name <sg_your_name>
b. link it to VPC id vpc-0ef2564cb828511ad
c. Give it HTTP (TCP) ingress en egress access for 0.0.0.0/0
3. Create a EC2 Resource in a main.tf file
a. Use the AMI: ami-0aef57767f5404a3c
b. Use a t2.micro instance type
c. Use the with id: subnet-0c8db2b4a2c346658
d. Ensure it does not use an IPv6 address, give it an private ip cidrhost(aws_subnet.demo_subnet_01.cidr_block, <your number>)
e. Assign it the security group sg-0c08d4655cc2833e5
f. Give it a tag with your name defined in it. <Name = your-name>
g. Make sure the instance depends on the security group <sg_your_name>
4. Run terraform plan
5. Run terraform apply
6. Check if the VM has been created (ask me)

# Task 2
1. Do everything using the AWS modules
https://registry.terraform.io/modules/terraform-aws-modules/security-group/aws/latest
https://registry.terraform.io/modules/terraform-aws-modules/ec2-instance/aws/latest