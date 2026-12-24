# The secure defaults of this module's Windows VMs and data disks. In an HCP Terraform or Terraform
# Enterprise policy set they check every azurerm_windows_virtual_machine and azurerm_managed_disk in a
# plan, whichever module or resource block it comes from.
policy {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 5.0.0, < 6.0.0"
    }
  }
}

resource_policy "azurerm_windows_virtual_machine" "secure_boot_on" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.secure_boot_enabled == true
    error_message = "Set secure_boot_enabled to true, so that the VM starts only signed boot loaders, kernels and drivers. Ignore this for an image, driver or VM size that does not support it; changing it replaces the VM."
  }
}

resource_policy "azurerm_windows_virtual_machine" "vtpm_on" {
  enforcement_level = "advisory"

  enforce {
    condition     = attrs.vtpm_enabled == true
    error_message = "Set vtpm_enabled to true, so that the VM's boot is measured and can be checked. Ignore this for an image or VM size that does not support it; changing it replaces the VM."
  }
}

resource_policy "azurerm_windows_virtual_machine" "automatic_updates_on" {
  enforcement_level = "advisory"

  # A VM that attaches an existing OS disk has no admin_username, and keeps the update settings the
  # disk already has.
  filter = attrs.admin_username != null

  # Azure can still patch an existing VM that was made with automatic updates off.
  enforce {
    condition     = core::anytrue([attrs.automatic_updates_enabled == true, attrs.patch_mode == "AutomaticByPlatform"])
    error_message = "Set automatic_updates_enabled to true and patch_mode to AutomaticByOS or AutomaticByPlatform, so that security updates are installed without anybody asking. Ignore this if you patch the VM another way; changing automatic_updates_enabled replaces the VM."
  }
}

resource_policy "azurerm_windows_virtual_machine" "patch_assessment_on" {
  enforcement_level = "advisory"

  locals {
    # Azure refuses this setting on Windows client images, such as Windows 11.
    server_image = core::alltrue([for image in attrs.source_image_reference : core::lower(image.publisher) != "microsoftwindowsdesktop"])
  }

  # Terraform cannot manage the patch settings of a VM that attaches an existing OS disk.
  filter = attrs.admin_username != null && local.server_image

  enforce {
    condition     = attrs.patch_assessment_mode == "AutomaticByPlatform"
    error_message = "Set patch_assessment_mode to AutomaticByPlatform, so that Azure looks for missing updates every day. Ignore this for an image that Azure cannot assess."
  }
}

resource_policy "azurerm_managed_disk" "windows_vm_disk_closed_to_internet" {
  enforcement_level = "advisory"

  locals {
    public_access_off = attrs.public_network_access_enabled == false
    policy_is_closed  = attrs.network_access_policy == "DenyAll" || attrs.network_access_policy == "AllowPrivate"
  }

  enforce {
    condition     = core::anytrue([local.public_access_off, local.policy_is_closed])
    error_message = "Set public_network_access_enabled to false, or network_access_policy to DenyAll, so that nobody can export the disk's data over the internet with a SAS URL. Ignore this for a disk that you upload to or export that way."
  }
}
