variable "aws_region" {
  description = "The AWS region to create things in."
  default     = "eu-west-1"
}

variable "instance_type" {
  default     = "t2.micro"
  description = "AWS instance type"
}

variable "ubuntu_ami" {
  default     = "ami-0aef57767f5404a3c"
  description = "AWS Ubuntu 20.04 LTS ami"
}

variable "delegation_role" {
  default     = "arn:aws:iam::<Account_ID>:role/OrganizationAccountAccessRole"
  description = "Role used for delegation."
}

variable "vpc_cidr" {
  default     = "192.168.0.0/16"
  description = "IPv4 Address space to use"
}

variable "bucket_name" {
  default     = "loadbalance-bucket"
  description = "Bucket that is accessible for load balancer."
}

# For information about complex types see: https://developer.hashicorp.com/terraform/language/expressions/type-constraints
variable "vms" {
  description = "Default nodes"
  type        = map(any)
  default     = {
    examlpe01 = {
      name = "example01"
      user_config_file = "cloud_init/cloud_init.cfg"
      network_config_file = "cloud_init/network.cfg"
      memory = "4096"
      vcpu = 4
      machine = "pc-i440fx-9.1"
      #firmware = "/usr/share/OVMF/OVMF_CODE.secboot.fd"
      cpumode = "host-passthrough"
      #secure_boot = true
      network_interfaces = {
        net_int1 = {
          bridge = "br1"
          # vepa = "vepa"
          # mcvtap = "ethx"
          # passthrough = ""
          # interface_mac = ""
          # network_name = ""
          # addresses = [""]
          # hostname = ""
          # wait_for_lease = ""
        }
      }

      vm_disks = {
        vm_disk_1 = {
          disk_label            = "exampledisk1"
          disk_datastore        = "vm_data_store_norm"
          disk_format           = "qcow2"
          disk_size             = 50000
          disk_image            = "/images/AlmaLinux-9-GenericCloud-latest.x86_64.qcow2"
        }
      }
      graphics = {
        graphic_1 = {r
          type                  = "vnc"
          listen_type           = "address"
          autoport              = true
        }
      }
      console = {
        console_1 = {
          type                  = "pty"
          target_type           = "serial"
          target_port           = "0"
        }
        console_2 = {
          type                  = "pty"
          target_type           = "virtio"
          target_port           = "1"
        }
      }
    }
  }
}
