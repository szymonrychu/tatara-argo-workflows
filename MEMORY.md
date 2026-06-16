# MEMORY.md

Component-local memory for tatara-argo-workflows. Cross-repo decisions live
in `~/Documents/tatara/MEMORY.md`.

Format: `YYYY-MM-DD - decision/finding`

---

## Decisions

2026-05-27 - repo bootstrapped; ships only ClusterWorkflowTemplates + ns Secrets. EventSource, Sensor, EventBus, github HMAC secret stay in `~/Documents/infra/` argo-events release.
2026-05-27 - per-step github status (not aggregate-only) because debugging a failed tag pipeline benefits from knowing which sub-step (container/chart/deploy) failed without opening argo UI.
2026-05-27 - composite CWT for tatara-memory-tag only; tatara-cli's `.goreleaser.yaml` handles release+container in one step so push_tag dispatches directly to tatara-go-release.
2026-05-27 - buildkit-daemonless (single container, no sidecar) over kaniko because kaniko needs separate invocations for multi-arch; we're amd64-only so single-invocation either works, but buildkit's path is simpler if multi-arch is added later.

2026-06-15 - rbac.yaml: cluster-admin was briefly used (commit 4019a23, "helm needs CRD perms in tatara ns"), then replaced by scoped Role + optional ClusterRole gated on clusterScopedDeploy. The scoped Role covers: core workloads, apps, batch, networking, policy, coordination, monitoring.coreos.com/servicemonitors, argoproj.io/workflowtaskresults, rbac (bind+escalate), tatara.dev CRDs, postgresql.cnpg.io CRDs. The ClusterRole (when clusterScopedDeploy=true) covers: apiextensions.k8s.io/customresourcedefinitions, rbac/clusterroles+clusterrolebindings. If a future helmfile apply hits an RBAC denial, extend the specific apiGroup/resource list - do not revert to cluster-admin.

2026-06-16 - CWT step securityContext hardening keeps allowPrivilegeEscalation:false + capabilities.drop:[ALL] + seccompProfile:RuntimeDefault, but DROPS runAsNonRoot. Every CI image (alpine/git, golangci-lint, golang, alpine/helm, helmfile) has an empty USER (=root) and several steps run `apk add` (needs root + system-dir writes); runAsNonRoot with no runAsUser would make every pod fail to start (CreateContainerConfigError: image will run as root), and the Ceph RWX workspace PVC is root-owned (see platform arc-runners EACCES memory) so a forced non-root UID also needs fsGroup. Dropping caps while running as root is safe (apk/git/go/helm need no dropped cap). If forcing non-root later: add runAsUser + pod-level fsGroup on the PVC AND move the two `apk add` steps (helm-publish, helmfile-deploy) to images that pre-bake sed/gnupg.

## Dead-ends / things tried that did not work

2026-05-27 - gitleaks generic-api-key rule false-positive on `key: GPG_PRIVATE_RSA_B64` in secretKeyRef; added .gitleaks.toml allowlist for that path+regex.

2026-06-15 - kaniko still in use (cwt-container-build + cwt-tatara-memory-tag); platform MEMORY notes buildkit-on-ceph migration for ARC runners but Argo CWT substrate is a separate build path. Decision: keep kaniko until ARC buildkit is proven stable, then migrate CWTs in one shot. Shared cache-repo risk is low (layer-digest keyed, no correctness impact) but unbounded growth is acknowledged; GC via harbor retention policy is the fix when cache repo size becomes a problem.

## Open questions

*(nothing yet)*
