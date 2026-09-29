output "vm_ips" {
  description = "IPs esperadas de las VMs (se asignan dentro del SO)"
  value       = { for name, vm in local.vms : name => vm.ip }
}
