# How to pull a module from the central library

You do not copy module code. You **call** it, and you say which release you want.

## Step by step

### 1. Find the module and its contract

Each module has a **contract**: the inputs it accepts and the outputs it returns. Read it before writing code.

```
terraform-modules/contracts/object-storage.md     what you can ask for
terraform-modules/modules/aws/object-storage/     how AWS does it
```

### 2. Call it with a pinned tag

```hcl
module "storage" {
  source = "git::https://github.com/YOUR_ORG/terraform-modules.git//modules/aws/object-storage?ref=v0.1.0"

  name        = var.name
  environment = var.environment
  name_suffix = var.name_suffix
  tags        = local.tags
}
```

| Part of `source` | Meaning |
|---|---|
| `git::https://…/terraform-modules.git` | the central repository |
| `//modules/aws/object-storage` | the folder inside it (note the double slash) |
| `?ref=v0.1.0` | the **release tag**. Never a branch name. |

### 3. Use the outputs

```hcl
output "bucket_name" {
  value = module.storage.bucket_name
}
```

### 4. Check locally, with no cloud account

```bash
./scripts/check.sh
```

`terraform init` downloads the module at the tag, then the script validates, runs behaviour tests with a mocked cloud, and scans.

### 5. Open a pull request

The shared pipeline plans dev, stage and prod. A reviewer reads all three plans. Merge applies dev then stage. Prod is a separate manual run with a change request.

## Upgrading a module version

```mermaid
flowchart LR
    N["Read release notes"] --> B["Change ?ref= in a branch"]
    B --> I["terraform init -upgrade"]
    I --> P["terraform plan"]
    P --> Q{"Does the plan<br/>replace anything?"}
    Q -- "no" --> PR["Open a pull request"]
    Q -- "yes" --> STOP["Stop. Read why.<br/>Ask the platform team."]
    PR --> ROLL["dev, then stage, then prod"]
```

Change every `?ref=` in one pull request so the product uses one release:

```bash
grep -rl 'terraform-modules.git' stack | xargs sed -i '' 's/ref=v0.1.0/ref=v0.2.0/'
```

## Tag or commit hash?

| | Tag (this repo) | Commit hash |
|---|---|---|
| Readable | Yes: `v0.1.0` | No: 40 characters |
| Safe against a rewritten tag | Only if the module repository protects tags | Yes, always |
| Upgrade effort | Edit a version | Edit a hash, look up which release it is |
| Scanner note | Policy `CKV_TF_1` flags it (skipped here with a reason) | Passes |

**Recommendation:** tags, with **tag protection rules** on the module repository so a published tag can never be moved. Teams with strict supply-chain requirements use hashes with the tag in a comment:

```hcl
source = "git::https://github.com/YOUR_ORG/terraform-modules.git//modules/aws/object-storage?ref=59c58a0137bf2f1aeca24dfd567e0cef92e80810" # v0.1.0
```

## Common problems

| Symptom | Cause | Fix |
|---|---|---|
| `Failed to download module` | No read access to the module repository | Local: log in with your Git credentials. CI: set `MODULES_READ_TOKEN` while the repository is private |
| `Unsupported argument` | Input name changed between versions | Read the release notes; check the contract |
| Plan wants to replace a resource after an upgrade | A major change in the module | Do not merge; ask the platform team |
| Two modules disagree on provider version | Different constraints | Raise it with the platform team; modules are tested together |
