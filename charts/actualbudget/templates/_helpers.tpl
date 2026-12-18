{{/*
Expand the name of the chart.
*/}}
{{- define "actualbudget.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "actualbudget.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "actualbudget.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "actualbudget.labels" -}}
helm.sh/chart: {{ include "actualbudget.chart" . }}
{{ include "actualbudget.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "actualbudget.selectorLabels" -}}
app.kubernetes.io/name: {{ include "actualbudget.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "actualbudget.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "actualbudget.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Create the container image string with optional digest
*/}}
{{- define "actualbudget.containerImage" -}}
{{- $tag := .Values.image.tag | default .Chart.AppVersion -}}
{{- if .Values.image.digest -}}
{{- printf "%s:%s@%s" .Values.image.repository $tag .Values.image.digest -}}
{{- else -}}
{{- printf "%s:%s" .Values.image.repository $tag -}}
{{- end -}}
{{- end }}

{{/*
Whether the OpenID configuration should be rendered. Requires a public server URL,
taken from login.openid.serverHostname or, failing that, the first ingress host.
*/}}
{{- define "actualbudget.openidEnabled" -}}
{{- $hasServerHostname := or .Values.ingress.enabled .Values.login.openid.serverHostname -}}
{{- $openidLogin := and (eq .Values.login.method "openid") (contains "openid" (.Values.login.allowedLoginMethods | join ",")) -}}
{{- $supportedVersion := semverCompare ">=25.1.0" (ternary .Chart.AppVersion .Values.image.tag (eq .Values.image.tag "")) -}}
{{- if and $hasServerHostname $openidLogin $supportedVersion -}}
true
{{- end -}}
{{- end }}
