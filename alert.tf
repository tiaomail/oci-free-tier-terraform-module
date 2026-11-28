
variable "email" {
  description = "Endereço de e-mail para receber alertas"
  type        = string
}

# Criar um orçamento para monitorar gastos
resource "oci_budget_budget" "monthly_budget" {
  compartment_id = var.compartment_ocid
  display_name   = "alert"
  amount         = 1 # Defina o limite de gasto em dólares
  reset_period   = "MONTHLY"
  target_type    = "COMPARTMENT"
  targets        = [var.compartment_ocid]
}

# Criar um tópico de notificação
resource "oci_ons_notification_topic" "cost_alert_topic" {
  name           = "cost_alerts"
  compartment_id = var.compartment_ocid
}

# Criar uma assinatura para o alerta de custo
resource "oci_ons_subscription" "cost_alert_subscription" {
  compartment_id = var.compartment_ocid
  endpoint       = var.email
  protocol       = "EMAIL"
  topic_id       = oci_ons_notification_topic.cost_alert_topic.id
}

# Criar uma regra de alerta para notificar quando o orçamento for atingido
resource "oci_budget_alert_rule" "budget_alert" {
  budget_id      = oci_budget_budget.monthly_budget.id
  display_name   = "alert"
  type           = "ACTUAL"
  threshold      = 90 # Alerta quando 90% do orçamento for atingido
  threshold_type = "PERCENTAGE"
  message        = "Seu orçamento está em 90% da capacidade."
  recipients     = var.email
}
