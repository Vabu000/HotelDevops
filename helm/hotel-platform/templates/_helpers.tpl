# DVO-L4-3C8B52
{{- define "hotel.labels" -}}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/instance: {{ .Release.Name }}
mascot: {{ .Values.global.mascot | quote }}
{{- end }}
{{- define "hotel.annotations" -}}
devops-lab/mascot-approved: "true"
devops-lab/mascot-original: {{ .Values.global.mascotOriginal | quote }}
{{- end }}
{{- define "hotel.image" -}}
{{ .Values.global.imageRegistry }}/{{ . }}:{{ $.Values.global.imageTag }}
{{- end }}
{{- define "hotel.secretName" -}}
{{- if .Values.secrets.existingSecret -}}{{ .Values.secrets.existingSecret }}{{- else -}}hotel-local-secrets{{- end -}}
{{- end }}
