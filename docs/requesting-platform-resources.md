# What you ask the platform for

Some things are shared on purpose and owned by the **platform account of your environment**. You consume them; you do not build them.

```mermaid
flowchart LR
    subgraph PLAT["Platform account, one per environment"]
      VPC["Shared VPC"]
      REG[("Container registry")]
      STATE[("Terraform state bucket")]
      HUB["Hub ArgoCD"]
    end
    subgraph PROD["Your product account"]
      CL["Your cluster"]
      APP["Your database, queue, bucket"]
    end
    VPC -- "shared subnets" --> CL
    VPC -- "shared subnets" --> APP
    CL -- "pulls images" --> REG
    HUB -- "manages" --> CL
    PROD -. "your pipeline writes only its own key" .-> STATE
```

| You need | Owner | How you get it |
|---|---|---|
| A product account per environment | Platform | Pull request adding your accounts to the landing zone's `accounts.yaml` |
| Network | Platform | Automatic: subnets are shared to your account because it sits in the products OU |
| Terraform state | Platform | Automatic: one bucket per environment; your key is `<product>/<stack>/terraform.tfstate` |
| **Image repositories** | Platform | Pull request adding `orders/api` to the platform's registry list for each environment |
| GitOps management of your cluster | Platform | Pull request registering your cluster with the environment's hub (see `argocd-platform`) |
| Your cluster, database, queue, bucket, secrets | **You** | This repository |

## Requesting an image repository

1. Choose the names: `<product>/<service>`, for example `orders/api`.
2. Open a pull request to the platform's live-infrastructure repository, adding the names to the `image_repositories` input of dev, stage and prod.
3. The platform pipeline creates them with immutable tags and scan on push.
4. Your build workflow pushes to the **dev** registry; promotion copies the same image to stage and prod.

## Registering your cluster with the hub

1. Apply this repository so the cluster exists.
2. Open a pull request to `argocd-platform` adding your cluster to the environment's cluster list: name, endpoint, labels (`env`, `product`).
3. Once merged, the hub starts reconciling the apps for that product from `gitops-apps`.

## What you do not do

- Create a VPC, route table or NAT gateway in your account (a guardrail forbids it).
- Create or share a state bucket.
- Create registries.
- Install ArgoCD in your cluster.
