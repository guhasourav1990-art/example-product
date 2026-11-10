# example-product

**The reference for how a team uses the platform.** A fictional product, `orders`, builds its entire AWS infrastructure by pulling the platform's central modules by version tag. Copy this repository, rename the product, and you have a working starting point.

> Original and generic. Account ids, the organization `acme` and role names are placeholders. See [Verified status](#verified-status).

## What the platform gives you, what you do

```mermaid
flowchart LR
    subgraph PLATFORM["The platform (central, versioned)"]
      MOD["terraform-modules<br/>pull by tag"]
      WF["platform-workflows<br/>shared pipelines"]
      LZ["aws-landing-zone<br/>accounts · shared VPC · state bucket"]
      ARGO["argocd-platform<br/>hub ArgoCD per environment"]
    end
    subgraph YOU["This repository"]
      STACK["stack/<br/>calls modules by ?ref=tag"]
      ENVS["envs/dev · stage · prod<br/>inputs only"]
      CI["workflows<br/>ten-line callers"]
    end
    MOD --> STACK
    LZ -- "subnet ids · state bucket · account" --> ENVS
    WF --> CI
    STACK --> ENVS
    ENVS --> CLOUD["Your product account<br/>cluster · database · queue · bucket · secrets"]
    ARGO -. "manages the cluster you create" .-> CLOUD
```

You write **inputs**. The platform provides the **how**.

## What is here

```
stack/                 the product: calls central modules, each pinned to a release tag
  tests/               behaviour tests with a mocked cloud
envs/dev|stage|prod/   thin: backend, provider role, and inputs. Structure never differs.
docs/
  how-to-pull-a-module.md            step by step, plus how to upgrade safely
  requesting-platform-resources.md   what you ask the platform for, and how
scripts/check.sh       fmt, validate, test, scan: the same locally and in CI
.github/workflows/     ci, terraform (plan and apply), terraform-prod (manual, change request)
```

## What it builds

| Module (from `terraform-modules`) | Gives the product |
|---|---|
| `kubernetes-cluster` | The product's own EKS cluster, in the platform's shared subnets |
| `database` | PostgreSQL in private subnets, encrypted, service-managed password |
| `queue` | Work queue with a dead-letter queue |
| `object-storage` | Private, versioned, encrypted bucket |
| `secrets` | Encrypted secret containers; values are set out of band |

The **container registry** is not here. Registries belong to the platform account of each environment; you request your repositories from the platform ([guide](docs/requesting-platform-resources.md)).

## Try it in five minutes

```bash
git clone https://github.com/YOUR_ORG/example-product && cd example-product
./scripts/check.sh      # fetches modules by tag, validates, tests with a mocked cloud, scans
```

No cloud account needed. To make it your own: [how to pull a module](docs/how-to-pull-a-module.md).

## Verified status

| Claim | Evidence | State |
|---|---|---|
| Modules are fetched by release tag and every environment validates | `scripts/check.sh` | ✅ run locally |
| Behaviour tests pass (naming, secrets, input validation) with a mocked cloud | `terraform test`, 4 tests | ✅ run locally |
| Security scan clean (one documented skip: tags instead of commit hashes) | checkov | ✅ run locally |
| CI and shared workflows green on GitHub | none | 🎯 not yet run |
| Applied to a real AWS account | none | 🎯 not done, not claimed |

## Known gaps (on purpose, visible)

- **Placeholder account ids and subnet ids.** Real values come from the landing-zone outputs.
- **While the module repository is private**, CI needs a read token (`MODULES_READ_TOKEN`). Once it is public, delete the token steps.
- **No application deployment here.** Applications are delivered by [`platform-workflows`](https://github.com/guhasourav1990-art/platform-workflows) and [`gitops-apps`](https://github.com/guhasourav1990-art/gitops-apps).

## License

MIT
