# DVO-L5-4A6B20
param(
    [string]$Namespace = 'hotel-gitops',
    [string]$ArgoNamespace = 'argocd',
    [string]$AppName = 'hotel-platform'
)

$ErrorActionPreference = 'Stop'

Write-Host '=== Lab 5/6 prerequisites ===' -ForegroundColor Cyan
kubectl get nodes
kubectl get pods -n $ArgoNamespace
kubectl get applications -n $ArgoNamespace

Write-Host '=== Secret is created outside Git ===' -ForegroundColor Cyan
Write-Host 'Run once with local-only values:'
Write-Host "kubectl -n $Namespace create secret generic hotel-gitops-secrets --from-literal=POSTGRES_PASSWORD=local-only-postgres-password --from-literal=MONGO_ROOT_PASSWORD=local-only-mongo-password --from-literal=RABBITMQ_PASSWORD=local-only-rabbit-password"

Write-Host '=== GitOps status ===' -ForegroundColor Cyan
argocd app get $AppName
argocd app history $AppName
kubectl get pods -n $Namespace
kubectl get svc -n $Namespace

Write-Host '=== Version endpoint through port-forward ===' -ForegroundColor Cyan
Write-Host 'kubectl -n hotel-gitops port-forward svc/hotel-api-gateway 18081:80'
Write-Host 'curl.exe --noproxy "*" http://127.0.0.1:18081/version'

Write-Host '=== Lab 6 canary commands ===' -ForegroundColor Cyan
Write-Host 'Set rollouts.enabled=true in charts/hotel-platform/values/gitops-minikube.yaml, change global.imageTag, commit and push.'
Write-Host 'kubectl argo rollouts get rollout hotel-api-gateway -n hotel-gitops --watch'
Write-Host 'kubectl argo rollouts promote hotel-api-gateway -n hotel-gitops'
Write-Host 'kubectl argo rollouts abort hotel-api-gateway -n hotel-gitops'
