# Spring Petclinic Helm chart

Install into a dedicated namespace:

```sh
helm install petclinic ./helm/spring-petclinic --namespace petclinic --create-namespace
```

Environment-specific values are available for Dev, QA, and Prod:

```sh
helm upgrade --install petclinic ./helm/spring-petclinic \
  --namespace petclinic-dev --create-namespace \
  -f ./helm/spring-petclinic/values-dev.yaml

helm upgrade --install petclinic ./helm/spring-petclinic \
  --namespace petclinic-qa --create-namespace \
  -f ./helm/spring-petclinic/values-qa.yaml

helm upgrade --install petclinic ./helm/spring-petclinic \
  --namespace petclinic-prod --create-namespace \
  -f ./helm/spring-petclinic/values-prod.yaml
```

The chart enables the Config Server, Discovery Server, business services, API gateway, and admin server. The API gateway is exposed with a `LoadBalancer` by default.

To use an ingress instead:

```sh
helm upgrade --install petclinic ./helm/spring-petclinic \
  --namespace petclinic \
  --set gatewayService.type=ClusterIP \
  --set ingress.enabled=true \
  --set ingress.className=nginx
```

For GenAI credentials, create a secret and reference it:

```sh
kubectl -n petclinic create secret generic petclinic-genai \
  --from-literal=OPENAI_API_KEY=... \
  --from-literal=AZURE_OPENAI_KEY=... \
  --from-literal=AZURE_OPENAI_ENDPOINT=...

helm upgrade --install petclinic ./helm/spring-petclinic \
  --namespace petclinic \
  --set genai.existingSecret=petclinic-genai
```

Alternatively, set `genai.createSecret=true` and provide the credential values. Avoid storing real secrets in `values.yaml` or source control.
