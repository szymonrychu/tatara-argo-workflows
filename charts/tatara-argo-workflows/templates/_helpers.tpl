{{/*
Standard labels.
*/}}
{{- define "tatara-argo-workflows.labels" -}}
app.kubernetes.io/name: tatara-argo-workflows
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | quote }}
{{- end -}}

{{/*
Fail-fast guard for cluster-specific values that have no safe default.
These are intentionally empty in values.yaml (Hard Rule 14: charts are
cluster-agnostic) and MUST be supplied by the deploying helmfile overlay.
Rendering with an empty value silently produces a broken pipeline (empty
storageClassName -> non-RWX default class, "/image" refs, "oci:///charts"
push URLs), so reject empty here instead. Invoked once from rbac.yaml.
*/}}
{{- define "tatara-argo-workflows.validateClusterValues" -}}
{{- required "harbor.registry required (from helmfile overlay)" .Values.harbor.registry -}}
{{- required "argoUiBaseUrl required (from helmfile overlay)" .Values.argoUiBaseUrl -}}
{{- required "workspaceStorageClass required (from helmfile overlay)" .Values.workspaceStorageClass -}}
{{- required "githubStatusToken required (from sops values)" .Values.githubStatusToken -}}
{{- required "harborRobot.password required (from sops values)" .Values.harborRobot.password -}}
{{- required "gpgPrivateKeyB64 required (from sops values)" .Values.gpgPrivateKeyB64 -}}
{{- end -}}
