
#######################################################################################################
##                                                                                                   ##  
##                                            KVM                                                    ##
##                                                                                                   ##
#######################################################################################################

module "kvm" {
  providers = {
    libvirt = libvirt.local
  }
  source = "git::ssh://git@versioner.of.worlds.com/mouw/cgn_terra_module_kvm.git"
  vm_settings = var.vms
}

#######################################################################################################
##                                                                                                   ##  
##                                            AWS                                                    ##
##                                                                                                   ##
#######################################################################################################
resource "aws_vpc" "demo_vpc_01" {
  cidr_block                       = var.vpc_cidr
  assign_generated_ipv6_cidr_block = true
}

resource "aws_subnet" "demo_subnet_01" {
  vpc_id            = aws_vpc.demo_vpc_01.id
  cidr_block        = cidrsubnet(aws_vpc.demo_vpc_01.cidr_block, 8, 4)
  ipv6_cidr_block   = cidrsubnet(aws_vpc.demo_vpc_01.ipv6_cidr_block, 8, 1)
  assign_ipv6_address_on_creation = true
  map_public_ip_on_launch = false
  availability_zone = "eu-west-1a"

  tags = {
    Name = "demo-subnet-1"
  }
}

resource "aws_subnet" "demo_subnet_02" {
  vpc_id            = aws_vpc.demo_vpc_01.id
  cidr_block        = cidrsubnet(aws_vpc.demo_vpc_01.cidr_block, 8, 5)
  ipv6_cidr_block   = cidrsubnet(aws_vpc.demo_vpc_01.ipv6_cidr_block, 8, 2)
  assign_ipv6_address_on_creation = true
  map_public_ip_on_launch = false
  availability_zone = "eu-west-1b"

  tags = {
    Name = "demo-subnet-2"
  }
}

resource "aws_subnet" "demo_subnet_03" {
  vpc_id            = aws_vpc.demo_vpc_01.id
  cidr_block        = cidrsubnet(aws_vpc.demo_vpc_01.cidr_block, 8, 6)
  ipv6_cidr_block   = cidrsubnet(aws_vpc.demo_vpc_01.ipv6_cidr_block, 8, 3)
  assign_ipv6_address_on_creation = true
  map_public_ip_on_launch = false
  availability_zone = "eu-west-1a"

  tags = {
    Name = "demo-subnet-3"
  }
}

resource "aws_internet_gateway" "demo_gw_01" {
  vpc_id = aws_vpc.demo_vpc_01.id

  tags = {
    Name = "main"
  }
}


resource "aws_route_table" "demo_rtable_01" {
  vpc_id = aws_vpc.demo_vpc_01.id


  route {
      cidr_block = "0.0.0.0/0"
      gateway_id = aws_internet_gateway.demo_gw_01.id
  }

  route {
    ipv6_cidr_block = "::/0"
    gateway_id      = aws_internet_gateway.demo_gw_01.id
  }

  tags = {
    Name = "main"
  }
}

resource "aws_route_table" "demo_rtable_02" {
  vpc_id = aws_vpc.demo_vpc_01.id

  tags = {
    Name = "main"
  }
}

resource "aws_main_route_table_association" "demo_vpc_to_rt" {
  vpc_id         = aws_vpc.demo_vpc_01.id
  route_table_id = aws_route_table.demo_rtable_01.id
}

resource "aws_main_route_table_association" "demo_vpc_to_rt2" {
  vpc_id         = aws_vpc.demo_vpc_01.id
  route_table_id = aws_route_table.demo_rtable_02.id
}

resource "aws_route_table_association" "subnet_01_to_rt" {
  subnet_id      = aws_subnet.demo_subnet_01.id
  route_table_id = aws_route_table.demo_rtable_02.id
}

resource "aws_route_table_association" "subnet_02_to_rt" {
  subnet_id      = aws_subnet.demo_subnet_02.id
  route_table_id = aws_route_table.demo_rtable_02.id
}


resource "aws_security_group" "demo_sg_01" {
  name        = "allow_rp"
  description = "Allow RP ports inbound traffic"
  vpc_id      = aws_vpc.demo_vpc_01.id

  ingress {
    description      = "HTTP ingress (needed for package installation)"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description      = "HTTP egress (needed for package installation)"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description      = "HTTPS ingress (needed for package installation)"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description      = "HTTPS egress (needed for package installation)"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }


  ingress {
    description      = "HTTP ingress"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    ipv6_cidr_blocks = ["2a12:a545:9de1::/64"]
  }

  egress {
    description      = "HTTP egress"
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    ipv6_cidr_blocks = ["2a12:a545:9de1::/64"]
  }

  ingress {
    description      = "TLS from VPC"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    ipv6_cidr_blocks = ["2a12:a545:9de1::/64"]
  }

  egress {
    description      = "TLS to VPC"
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    ipv6_cidr_blocks = ["2a12:a545:9de1::/64"]
  }

  ingress {
    description      = "SSH to VPC"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    ipv6_cidr_blocks = ["2a12:a545:9de1::/64"]
  }

  egress {
    description      = "SSH from VPC"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    ipv6_cidr_blocks = ["2a12:a545:9de1::/64"]
  }

  ingress {
    description      = "SSH to VPC IPv4"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks = ["192.168.4.0/24", "192.168.5.0/24"]
  }

  egress {
    description      = "SSH from VPC IPv4"
    from_port        = 22
    to_port          = 22
    protocol         = "tcp"
    cidr_blocks = ["192.168.4.0/24", "192.168.5.0/24"]
  }
  tags = {
    Name = "allow selective ports"
  }
}


############################# Instances ####################################
data "template_file" "user_data_demo01" {
  template = file("cloud_init/cloud_init_demo01.cfg")
}

data "template_file" "user_data_demo02" {
  template = file("cloud_init/cloud_init_demo02.cfg")
}

data "template_file" "user_data_demo03" {
  template = file("cloud_init/cloud_init_demo03.cfg")
}

data "template_file" "user_data_demo04" {
  template = file("cloud_init/cloud_init_demo04.cfg")
}

resource "aws_instance" "demo_web01" {
  ami           = var.ubuntu_ami
  instance_type = var.instance_type

  private_ip         = cidrhost(aws_subnet.demo_subnet_01.cidr_block, 10)
  user_data          = data.template_file.user_data_demo01.rendered
  ipv6_address_count = 1
  subnet_id          = aws_subnet.demo_subnet_01.id
  associate_public_ip_address = true
  security_groups    = [aws_security_group.demo_sg_01.id]
  depends_on = [aws_internet_gateway.demo_gw_01]
  tags = {
    Name = "scaling-demo"
  }
}


resource "aws_instance" "demo_web02" {
  ami           = var.ubuntu_ami
  instance_type = var.instance_type

  private_ip         = cidrhost(aws_subnet.demo_subnet_01.cidr_block, 11)
  user_data          = data.template_file.user_data_demo02.rendered
  ipv6_address_count = 1
  associate_public_ip_address = true
  subnet_id          = aws_subnet.demo_subnet_01.id
  security_groups    = [aws_security_group.demo_sg_01.id]
  depends_on = [aws_internet_gateway.demo_gw_01]
  tags = {
    Name = "scaling-demo"
  }
}

resource "aws_instance" "demo_web03" {
  ami           = var.ubuntu_ami
  instance_type = var.instance_type

  private_ip         = cidrhost(aws_subnet.demo_subnet_02.cidr_block, 10)
  user_data          = data.template_file.user_data_demo03.rendered
  ipv6_address_count = 1
  associate_public_ip_address = true
  subnet_id          = aws_subnet.demo_subnet_02.id
  security_groups    = [aws_security_group.demo_sg_01.id]
  depends_on = [aws_internet_gateway.demo_gw_01]
  tags = {
    Name = "scaling-demo"
  }
}

resource "aws_instance" "demo_web04" {
  ami           = var.ubuntu_ami
  instance_type = var.instance_type

  private_ip         = cidrhost(aws_subnet.demo_subnet_02.cidr_block, 11)
  user_data          = data.template_file.user_data_demo04.rendered
  ipv6_address_count = 1
  associate_public_ip_address = true
  subnet_id          = aws_subnet.demo_subnet_02.id
  security_groups    = [aws_security_group.demo_sg_01.id]
  depends_on = [aws_internet_gateway.demo_gw_01]
  tags = {
    Name = "scaling-demo"
  }
}

###################################### Launch Template #########################

data "template_file" "user_data_demo_generic" {
  template = file("cloud_init/cloud_init_demo_generic.cfg")
}

resource "aws_launch_template" "demo_3" {
  name = "demo_auto"

  image_id = var.ubuntu_ami

  instance_initiated_shutdown_behavior = "terminate"

  instance_type = "t2.micro"

  key_name = "mouw"

  monitoring {
    enabled = true
  }

  vpc_security_group_ids = [aws_security_group.demo_sg_01.id]

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "auto_lb"
    }
  }

  user_data = base64encode(data.template_file.user_data_demo_generic.rendered)
  depends_on = [aws_security_group.demo_sg_01]
}

############################# Auto Scaling Group ##############################

resource "aws_autoscaling_group" "demo_3" {
  vpc_zone_identifier = [aws_subnet.demo_subnet_01.id, aws_subnet.demo_subnet_02.id]
  desired_capacity   = 5
  max_size           = 6
  min_size           = 4

  launch_template {
    id      = aws_launch_template.demo_3.id
    version = "$Latest"
  }
  depends_on = [aws_launch_template.demo_3,
                aws_subnet.demo_subnet_01,
                aws_subnet.demo_subnet_02]
}


########################## S3 bucket #####################################

resource "aws_s3_bucket" "demo_3_bucket" {
  bucket = var.bucket_name
  force_destroy = true

  tags = {
    Name = "Demo bucket"
  }
}

data "aws_elb_service_account" "main" {}

data "aws_iam_policy_document" "give_lb_access" {
  statement {
    principals {
      type        = "AWS"
      identifiers = ["${data.aws_elb_service_account.main.arn}"]
    }

    actions = [
      "s3:GetObject",
      "s3:ListBucket",
      "s3:PutObject"
    ]

    resources = [
      aws_s3_bucket.demo_3_bucket.arn,
      "${aws_s3_bucket.demo_3_bucket.arn}/*",
    ]
  }
}

resource "aws_s3_bucket_policy" "allow_lb_access" {
  bucket = aws_s3_bucket.demo_3_bucket.id
  policy = data.aws_iam_policy_document.give_lb_access.json
  depends_on = [aws_s3_bucket.demo_3_bucket]
}

########################## Load balancer ######################################

resource "aws_lb" "demo_lb" {
  name               = "demo-lb-tf"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.demo_sg_01.id]
  subnets            = [aws_subnet.demo_subnet_01.id, aws_subnet.demo_subnet_02.id, aws_subnet.demo_subnet_03.id]

  enable_deletion_protection = false

  access_logs {
    bucket  = aws_s3_bucket.demo_3_bucket.bucket
    prefix  = "demo-lb"
    enabled = true
  }

  tags = {
    Environment = "demo"
  }
  depends_on = [aws_security_group.demo_sg_01,
                aws_subnet.demo_subnet_01,
                aws_subnet.demo_subnet_02,
                aws_s3_bucket.demo_3_bucket,
                aws_s3_bucket_policy.allow_lb_access]
}

resource "aws_lb_target_group" "alb_demo" {
  name        = "alb-demo"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = aws_vpc.demo_vpc_01.id
  depends_on = [aws_vpc.demo_vpc_01]
}


resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.demo_lb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.alb_demo.arn
  }
  depends_on = [aws_lb_target_group.alb_demo,
                aws_lb.demo_lb]
}


resource "aws_lb_target_group_attachment" "tgt_demo_1" {
  target_group_arn = aws_lb_target_group.alb_demo.arn
  target_id        = aws_instance.demo_web01.id
  port             = 80
  depends_on = [aws_lb_target_group.alb_demo,
                aws_instance.demo_web01]
}

resource "aws_lb_target_group_attachment" "tgt_demo_2" {
  target_group_arn = aws_lb_target_group.alb_demo.arn
  target_id        = aws_instance.demo_web02.id
  port             = 80
  depends_on = [aws_lb_target_group.alb_demo,
                aws_instance.demo_web02]
}

resource "aws_lb_target_group_attachment" "tgt_demo_3" {
  target_group_arn = aws_lb_target_group.alb_demo.arn
  target_id        = aws_instance.demo_web03.id
  port             = 80
  depends_on = [aws_lb_target_group.alb_demo,
                aws_instance.demo_web03]
}

resource "aws_lb_target_group_attachment" "tgt_demo_4" {
  target_group_arn = aws_lb_target_group.alb_demo.arn
  target_id        = aws_instance.demo_web04.id
  port             = 80
  depends_on = [aws_lb_target_group.alb_demo,
                aws_instance.demo_web04]
}

###################### Output ##############################################


output "demo_web01_public_IPv4" {
  value = aws_instance.demo_web01.public_ip
}

output "demo_web01_private_IPv4" {
  value = aws_instance.demo_web01.private_ip
}

output "demo_web01_IPv6" {
  value = aws_instance.demo_web01.ipv6_addresses
}

output "demo_web02_public_IPv4" {
  value = aws_instance.demo_web02.public_ip
}

output "demo_web02_private_IPv4" {
  value = aws_instance.demo_web02.private_ip
}

output "demo_web02_IPv6" {
  value = aws_instance.demo_web02.ipv6_addresses
}

output "demo_web03_public_IPv4" {
  value = aws_instance.demo_web03.public_ip
}

output "demo_web03_private_IPv4" {
  value = aws_instance.demo_web03.private_ip
}

output "demo_web03_IPv6" {
  value = aws_instance.demo_web03.ipv6_addresses
}

output "demo_web04_public_IPv4" {
  value = aws_instance.demo_web04.public_ip
}

output "demo_web04_private_IPv4" {
  value = aws_instance.demo_web04.private_ip
}

output "demo_web04_IPv6" {
  value = aws_instance.demo_web04.ipv6_addresses
}
