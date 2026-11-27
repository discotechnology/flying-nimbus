output "kubernetes_vms" {
  description = "Provisioned Flying Nimbus VM identities and static addresses."

  value = {
    for role, vm in local.kubernetes_vms : role => {
      vm_id   = vm.vm_id
      name    = vm.name
      address = vm.address
    }
  }
}
