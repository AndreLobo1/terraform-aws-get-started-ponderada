# Ponderada: Terraform na AWS com IaC

## O que é

Execução prática do tutorial oficial da HashiCorp para provisionar infraestrutura na AWS com Terraform:

- Tutorial base: [Provision an EC2 Instance on AWS](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/aws-create)

## Para que serve

Demonstrar, com evidência real, o uso de Infraestrutura como Código para:

- configurar o provider AWS
- validar a infraestrutura
- planejar a criação do recurso
- provisionar uma instância EC2
- inspecionar o recurso criado
- destruir o recurso ao final

## Pré-requisitos usados

- `aws cli`
- `terraform`
- credenciais AWS válidas com permissão para EC2 em `us-west-2`

## Estrutura do projeto

```text
.
├── main.tf
├── terraform.tf
├── README.md
├── evidence
│   ├── logs
│   └── screenshots
└── scripts
```

## Observação importante sobre a execução

O tutorial foi seguido na AWS com Terraform, mas houve uma adaptação obrigatória do tipo de instância:

- a primeira tentativa com `t2.micro` falhou nesta conta/região com erro de elegibilidade Free Tier
- por isso, a execução final foi ajustada para `t3.micro`, que estava liberado para esta conta em `us-west-2`

Essa divergência foi mantida documentada com print real do terminal.

## Passo a passo executado

### 1. Verificação do ambiente local

Objetivo: confirmar que AWS CLI e Terraform estavam disponíveis no ambiente.

```bash
aws --version
terraform -version
```

![AWS CLI](evidence/screenshots/terminal_01_aws_version.png)

![Terraform](evidence/screenshots/terminal_02_terraform_version.png)

### 2. Validação da autenticação AWS

Objetivo: confirmar que a conta estava autenticada e pronta para uso com a AWS CLI.

```bash
aws sts get-caller-identity
```

![Autenticação AWS](evidence/screenshots/terminal_03_identity.png)

### 3. Inicialização e validação da configuração Terraform

Objetivo: baixar o provider AWS e validar a sintaxe da configuração.

```bash
terraform init
terraform validate
```

![Init e Validate](evidence/screenshots/terminal_04_init_validate.png)

### 4. Geração do plano de execução

Objetivo: visualizar o que o Terraform pretendia criar antes do provisionamento.

```bash
terraform plan -no-color
```

![Terraform Plan](evidence/screenshots/terminal_05_plan.png)

### 5. Primeira tentativa com `t2.micro`

Objetivo: executar o tutorial de forma fiel e registrar o comportamento real da conta.

Resultado: a AWS rejeitou `t2.micro` nesta conta/região.

![Falha com t2.micro](evidence/screenshots/terminal_06_t2_failure.png)

### 6. Ajuste para `t3.micro` e provisionamento real

Objetivo: concluir o provisionamento com o tipo de instância aceito pela conta.

```bash
terraform apply -no-color -auto-approve
```

![Terraform Apply](evidence/screenshots/terminal_07_apply_success.png)

### 7. Conferência do estado do Terraform

Objetivo: confirmar os recursos registrados no state após o provisionamento.

```bash
terraform state list
```

![Terraform State List](evidence/screenshots/terminal_08_state_list.png)

### 8. Evidência do recurso na AWS

Objetivo: consultar a instância criada diretamente pela AWS CLI.

```bash
aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=learn-terraform" "Name=instance-state-name,Values=running" \
  --region us-west-2
```

![Describe Instances](evidence/screenshots/terminal_09_describe_instance.png)

### 9. Limpeza do ambiente

Objetivo: destruir o recurso provisionado para evitar custo desnecessário.

```bash
terraform destroy -no-color -auto-approve
```

![Terraform Destroy](evidence/screenshots/terminal_10_destroy.png)

## Itens provisionados na nuvem por meio do Terraform

### Recurso criado

| Item | Valor observado |
|---|---|
| Tipo de recurso | `aws_instance` |
| Nome da instância | `learn-terraform` |
| Tipo da instância final | `t3.micro` |
| Região | `us-west-2` |
| Sistema base | Ubuntu 24.04 via AMI pública |

### Evidência objetiva

As evidências reais do provisionamento estão nestes prints:

- `terraform apply`: criação da instância EC2
- `terraform state list`: recurso registrado no state
- `aws ec2 describe-instances`: instância visível na AWS

## Limites

- apenas a instância EC2 foi provisionada explicitamente pelo Terraform
- VPC, subnet e recursos padrão de rede usados pela instância pertencem ao ambiente default da AWS e não foram criados por este código
- o tipo `t2.micro` do tutorial original precisou ser adaptado para `t3.micro` por restrição real da conta

## Como validar

### Validação técnica

```bash
terraform init
terraform validate
terraform plan
terraform apply
terraform state list
aws ec2 describe-instances --filters "Name=tag:Name,Values=learn-terraform" --region us-west-2
terraform destroy
```

### Evidências geradas

- logs reais em `evidence/logs/`
- prints reais da janela do Terminal em `evidence/screenshots/`

## Conclusão

A atividade demonstrou a criação e a remoção controlada de infraestrutura na AWS com Terraform, com registro real dos comandos executados, dos resultados obtidos e da evidência do recurso provisionado na nuvem.
