example-nodes = {
  example01 = {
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
        bridge = "br0"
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
    graphic_1 = {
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
