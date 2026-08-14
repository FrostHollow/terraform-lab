## Dzien 2: Testing & Workspaces

###  Zadanie 1: Validate i Plan
- terraform fmt + validate: OK
- terraform plan -out=tfplan + terraform show tfplan: plan zapisany i przeanalizowany 
- required_version >= 1.0 + providery aws/local/random

### Zadanie 2: Workspaces (dev / staging / prod)
| Srodowisko | var-file | nstance_type | Funkcje | Plan |
| dev | dev.tfvars | t2.micro | logging | 5 to add |
| staging | staging.tfvars | t2.small | monitoring | 5 to add |
| prod | prod.tfvars | t2.medium | backup + alerting | 6 to add |

Jeden kod, rozne srodowiska: terraform.workspace + pliki .tfvars.
Niezalezne stany: terraform.tfstate.d/{dev,staging,prod}

