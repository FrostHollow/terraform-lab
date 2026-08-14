terraform {
required_providers {
local = {
source = "hashicorp/local"
version = "~> 2.5"
}
random = {
source = "hashicorp/random"
version = "~> 3.6"
}
}
}
# ZASOB 1: losowe haslo (16 znakow, znaki specjalne)
resource "random_password" "soc_admin_pass" {
length = 16
special = true
override_special = "!@#$%&*"
}
# ZASOB 2: losowy sufiks nazwy serwera (unikalnosc)
resource "random_id" "server_suffix" {
byte_length = 4
}
# ZASOB 3: plik tekstowy z haslem (sensitive - nie pokazuje tresci w planie)
resource "local_sensitive_file" "password_file" {
content = "SOC Admin Password: ${random_password.soc_admin_pass.result}\n"
filename = "${path.module}/generated_password.txt"
file_permission = "0600"
}
# ZASOB 4: plik YAML z szablonu config.tpl (templatefile)
resource "local_file" "server_config" {
content = templatefile("${path.module}/config.tpl", {
server_name = "soc-collector-${random_id.server_suffix.hex}"
environment = "lab"
admin_user = "soc-admin"
})
filename = "${path.module}/server_config.yaml"
}
# OUTPUTY
output "admin_password" {
description = "Wugenerowana haslo administratora SOC"
value = random_password.soc_admin_pass.result
sensitive = true
}
output "config_file_path" {
description = "Sciezka do wygenerowanego pliku YAML"
value = local_file.server_config.filename
}
