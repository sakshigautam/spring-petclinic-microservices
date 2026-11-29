locals {
  services = {
    config-server = {
      port     = 8888
      replicas = 1
    }
    discovery-server = {
      port     = 8761
      replicas = 1
    }
    customers-service = {
      port     = 8081
      replicas = 1
    }
    visits-service = {
      port     = 8082
      replicas = 1
    }
    vets-service = {
      port     = 8083
      replicas = 1
    }
    genai-service = {
      port     = 8084
      replicas = 1
    }
    api-gateway = {
      port     = 8080
      replicas = 1
    }
    admin-server = {
      port     = 9090
      replicas = 1
    }
  }
}

resource "kubernetes_namespace_v1" "petclinic" {
  metadata {
    name = var.namespace
  }
}

resource "kubernetes_deployment_v1" "service" {
  for_each = local.services

  metadata {
    name      = each.key
    namespace = kubernetes_namespace_v1.petclinic.metadata[0].name
    labels = {
      app = each.key
    }
  }

  spec {
    replicas = lookup(var.replica_counts, each.key, each.value.replicas)

    selector {
      match_labels = {
        app = each.key
      }
    }

    strategy {
      type = "RollingUpdate"
      rolling_update {
        max_surge       = "1"
        max_unavailable = "0"
      }
    }

    template {
      metadata {
        labels = {
          app = each.key
        }
      }

      spec {
        container {
          name              = each.key
          image             = "${var.image_repository}/${each.key}:${var.image_tag}"
          image_pull_policy = "IfNotPresent"

          port {
            name           = "http"
            container_port = each.value.port
          }

          resources {
            requests = {
              cpu    = "250m"
              memory = "512Mi"
            }
            limits = {
              cpu    = "1"
              memory = "1Gi"
            }
          }

          startup_probe {
            tcp_socket {
              port = each.value.port
            }
            failure_threshold = 60
            period_seconds    = 10
          }

          readiness_probe {
            tcp_socket {
              port = each.value.port
            }
            period_seconds = 10
          }

          liveness_probe {
            tcp_socket {
              port = each.value.port
            }
            period_seconds = 20
          }

          dynamic "env" {
            for_each = each.key == "genai-service" ? toset([
              "OPENAI_API_KEY",
              "AZURE_OPENAI_KEY",
              "AZURE_OPENAI_ENDPOINT",
            ]) : toset([])

            content {
              name = env.value
              value_from {
                secret_key_ref {
                  name     = var.genai_secret_name
                  key      = env.value
                  optional = true
                }
              }
            }
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "service" {
  for_each = local.services

  metadata {
    name      = each.key
    namespace = kubernetes_namespace_v1.petclinic.metadata[0].name
    annotations = each.key == "api-gateway" ? {
      "service.beta.kubernetes.io/aws-load-balancer-type"   = "nlb"
      "service.beta.kubernetes.io/aws-load-balancer-scheme" = "internet-facing"
    } : {}
  }

  spec {
    type = each.key == "api-gateway" ? "LoadBalancer" : "ClusterIP"

    selector = {
      app = each.key
    }

    port {
      name        = "http"
      port        = each.value.port
      target_port = each.value.port
    }
  }
}
