policytest {
  targets = ["windows_vm.policy.hcl"]
}

# What the module builds when only the required inputs are given, with a Windows Server image.
resource "azurerm_windows_virtual_machine" "module_defaults" {
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

# What the module builds from a Windows 11 image: Azure does not assess those.
resource "azurerm_windows_virtual_machine" "windows_11" {
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "ImageDefault"
    source_image_reference    = [{ publisher = "MicrosoftWindowsDesktop" }]
  }
}

# A VM on an existing OS disk (os_managed_disk_id) has no update settings in Terraform.
resource "azurerm_windows_virtual_machine" "attached_os_disk" {
  attrs = {
    admin_username            = null
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = null
    patch_mode                = null
    patch_assessment_mode     = null
    source_image_reference    = []
  }
}

# A VM made with automatic updates off that was later moved to patching by Azure.
resource "azurerm_windows_virtual_machine" "patched_by_azure" {
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = false
    patch_mode                = "AutomaticByPlatform"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

resource "azurerm_windows_virtual_machine" "secure_boot_off" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = false
    vtpm_enabled              = true
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

# azurerm does not ask Azure for secure boot when it is not set.
resource "azurerm_windows_virtual_machine" "secure_boot_not_set" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = null
    vtpm_enabled              = true
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

resource "azurerm_windows_virtual_machine" "vtpm_off" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = false
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

# The same goes for the vTPM.
resource "azurerm_windows_virtual_machine" "vtpm_not_set" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = null
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

resource "azurerm_windows_virtual_machine" "patched_by_hand" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = false
    patch_mode                = "Manual"
    patch_assessment_mode     = "AutomaticByPlatform"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

resource "azurerm_windows_virtual_machine" "patches_not_assessed" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "ImageDefault"
    source_image_reference    = [{ publisher = "MicrosoftWindowsServer" }]
  }
}

# A VM from source_image_id has no source_image_reference, and is still judged.
resource "azurerm_windows_virtual_machine" "own_image_not_assessed" {
  expect_failure = true
  attrs = {
    admin_username            = "azureadmin"
    secure_boot_enabled       = true
    vtpm_enabled              = true
    automatic_updates_enabled = true
    patch_mode                = "AutomaticByOS"
    patch_assessment_mode     = "ImageDefault"
    source_image_reference    = []
  }
}

# What the module builds for a data disk when only its size is given.
resource "azurerm_managed_disk" "module_defaults" {
  attrs = {
    public_network_access_enabled = false
    network_access_policy         = "DenyAll"
  }
}

# Either setting is enough on its own.
resource "azurerm_managed_disk" "public_access_off" {
  attrs = {
    public_network_access_enabled = false
    network_access_policy         = "AllowAll"
  }
}

resource "azurerm_managed_disk" "export_denied" {
  attrs = {
    public_network_access_enabled = true
    network_access_policy         = "DenyAll"
  }
}

resource "azurerm_managed_disk" "private_endpoints_only" {
  attrs = {
    public_network_access_enabled = true
    network_access_policy         = "AllowPrivate"
  }
}

# What azurerm sends when both are left out.
resource "azurerm_managed_disk" "open_to_internet" {
  expect_failure = true
  attrs = {
    public_network_access_enabled = true
    network_access_policy         = "AllowAll"
  }
}

resource "azurerm_managed_disk" "neither_set" {
  expect_failure = true
  attrs = {
    public_network_access_enabled = null
    network_access_policy         = null
  }
}
