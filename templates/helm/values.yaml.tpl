# Default values for ack-{{ .ControllerName }}-controller.
# This is a YAML-formatted file.
# Declare variables to be passed into your templates.

image:
  repository: {{ .ImageRepository }}
  tag: {{ .ReleaseVersion }}
  pullPolicy: IfNotPresent
  pullSecrets: []

nameOverride: ""
fullnameOverride: ""

deployment:
  annotations: {}
  labels: {}
  containerPort: 8080
  # Number of Deployment replicas
  # This determines how many instances of the controller will be running. It's recommended
  # to enable leader election if you need to increase the number of replicas > 1
  replicas: 1
  # Which nodeSelector to set?
  # See: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#nodeselector
  nodeSelector:
    kubernetes.io/os: linux
  # Which tolerations to set?
  # See: https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/
  tolerations: []
  # What affinity to set?
  # See: https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/#affinity-and-anti-affinity
  affinity: {}
  # Which priorityClassName to set?
  # See: https://kubernetes.io/docs/concepts/scheduling-eviction/pod-priority-preemption/#pod-priority
  priorityClassName: ""
  # Specifies the hostname of the Pod.
  # If not specified, the pod's hostname will be set to a system-defined value.
  hostNetwork: false
  # Set DNS policy for the pod.
  # Defaults to "ClusterFirst".
  # Valid values are 'ClusterFirstWithHostNet', 'ClusterFirst', 'Default' or 'None'.
  # To have DNS options set along with hostNetwork, you have to specify DNS policy
  # explicitly to 'ClusterFirstWithHostNet'.
  dnsPolicy: ClusterFirst
  # With at most one replica and election off, an empty strategy uses Recreate to avoid
  # overlapping workers during a rollout. An unreachable node can delay the old pod's
  # termination and hold up its replacement. Once the old worker stops, reconciliation
  # pauses until the new worker starts, even if an image pull or scheduling fails.
  # With election on or multiple replicas, the chart sets RollingUpdate with both budgets
  # at 25%. To opt out of Recreate, set type to RollingUpdate. Also set both budgets if
  # you plan to switch back using server-side apply.
  # Client-side releases (Helm 3 or Helm 4) need no apply flags. They can upgrade before
  # a handoff to another manager.
  # If a Helm 4 release already uses server-side apply and Kubernetes supplied its rolling
  # defaults, it can switch to Recreate with --server-side=false. Use --server-side=true
  # on the following upgrade to resume server-side apply.
  # To use server-side apply throughout, explicitly sync the installed chart with its live
  # type and both rollingUpdate budgets. Matching values can have multiple owners. Check
  # every Deployment managedFields entry, including Update entries. If this manager's Apply
  # entry owns all three fields and no other entry owns any of them, upgrade to this chart
  # and drop the override in that same sync with this manager.
  # If another manager (such as Helm 3) owns the stock 25% budgets at one replica, first
  # apply RollingUpdate with maxSurge: 1 and maxUnavailable: 0 on the installed chart.
  # Then upgrade and drop the override in the same sync. The incoming manager must take
  # ownership of the changed fields on both applies. Review conflicts before forcing them.
  # See: https://kubernetes.io/docs/concepts/workloads/controllers/deployment/#strategy
  strategy: {}
  extraVolumes: []
  extraVolumeMounts: []

  # Additional server container environment variables
  #
  # You specify this manually like you would a raw deployment manifest.
  # This means you can bind in environment variables from secrets.
  #
  # e.g. static environment variable:
  #  - name: DEMO_GREETING
  #    value: "Hello from the environment"
  #
  # e.g. secret environment variable:
  # - name: USERNAME
  #   valueFrom:
  #     secretKeyRef:
  #       name: mysecret
  #       key: username
  extraEnvVars: []


# If "installScope: cluster" then these labels will be applied to ClusterRole
role:
  labels: {}

metrics:
  service:
    # Set to true to automatically create a Kubernetes Service resource for the
    # Prometheus metrics server endpoint in controller
    create: false
    # Which Type to use for the Kubernetes Service?
    # See: https://kubernetes.io/docs/concepts/services-networking/service/#publishing-services-service-types
    type: "ClusterIP"

resources:
  requests:
    memory: "64Mi"
    cpu: "50m"
  limits:
    memory: "128Mi"
    cpu: "100m"

aws:
  # If specified, use the AWS region for AWS API calls
  region: ""
  endpoint_url: ""
  identity_endpoint_url: ""
  allow_unsafe_aws_endpoint_urls: false
{{- if eq .ControllerName "s3" }}
  endpoint_use_path_style: false
{{- end }}
  credentials:
    # If specified, Secret with shared credentials file to use.
    secretName: ""
    # Secret stringData key that contains the credentials
    secretKey: "credentials"
    # Profile used for AWS credentials
    profile: "default"

# log level for the controller
log:
  enable_development_logging: false
  level: info

# Set to "namespace" to install the controller in a namespaced scope, will only
# watch for object creation in the namespace. By default installScope is
# cluster wide.
installScope: cluster

# Set the value of the "namespace" to be watched by the controller
# This value is only used when the `installScope` is set to "namespace". If left empty, the default value is the release namespace for the chart.
# You can set multiple namespaces by providing a comma separated list of namespaces. e.g "namespace1,namespace2"
watchNamespace: ""

# Set the value of labelsSelectors to be used by the controller to filter the resources to watch.
# You can set multiple labelsSelectors by providing a comma separated list of a=b arguments. e.g "label1=value1,label2=value2" 
watchSelectors: ""

resourceTags:
  # Configures the ACK service controller to always set key/value pairs tags on
  # resources that it manages.
  # Note: Tags with empty values are automatically skipped to keep resources clean.
  - services.k8s.aws/controller-version=%CONTROLLER_SERVICE%-%CONTROLLER_VERSION%
  - services.k8s.aws/namespace=%K8S_NAMESPACE%
  - app.kubernetes.io/managed-by=%MANAGED_BY%
  - kro.run/kro-version=%KRO_VERSION%

# Set to "retain" to keep all AWS resources intact even after the K8s resources
# have been deleted. By default, the ACK controller will delete the AWS resource
# before the K8s resource is removed.
deletionPolicy: delete

# controller reconciliation configurations
reconcile:
  # The default duration, in seconds, to wait before resyncing desired state of custom resources.
  defaultResyncPeriod: 36000 # 10 Hours
  # An object representing the reconcile resync configuration for each specific resource.
  resourceResyncPeriods: {}

  # The default number of concurrent syncs that a reconciler can perform.
  defaultMaxConcurrentSyncs: 1
  # An object representing the reconcile max concurrent syncs configuration for each specific
  # resource.
  resourceMaxConcurrentSyncs: {}
  
  # Set the value of resources to specify which resource kinds to reconcile.
  # If empty, all resources will be reconciled.
  # If specified, only the listed resource kinds will be reconciled.
  resources:
  {{- range $resource := .ReconcileResources }}
    - {{ $resource }}
  {{- end }}

serviceAccount:
  # Specifies whether a service account should be created
  create: true
  # The name of the service account to use.
  name: {{ .ServiceAccountName }}
  annotations: {}
    # eks.amazonaws.com/role-arn: arn:aws:iam::AWS_ACCOUNT_ID:role/IAM_ROLE_NAME

# Configuration of the leader election. Required for running multiple instances of the
# controller within the same cluster.
# See https://kubernetes.io/docs/concepts/architecture/leases/#leader-election
leaderElection:
  # Enable Controller Leader Election. Set this to true to enable leader election
  # for this controller.
  enabled: false
  # Leader election can be scoped to a specific namespace. By default, the controller
  # will attempt to use the namespace of the service account mounted to the Controller
  # pod.
  namespace: ""

# Enable Cross Account Resource Management (default = true). Set this to false to disable cross account resource management.
enableCARM: true

# Allow cross-namespace references and field exports (default = false).
enableCrossNamespace: false

# Enable Lazy Bind Reconcilers (default = false). When enabled, defers reconciler
# binding for missing CRDs until they become available, allowing the controller to
# start serving installed CRDs immediately instead of crash-looping.
lazyBindReconcilers: false

# How often to check for missing CRDs, as a Go duration (e.g. "10s", "1m").
# Only used when lazyBindReconcilers is true.
lazyBindRetryInterval: "10s"

# Configuration for feature gates.  These are optional controller features that
# can be individually enabled ("true") or disabled ("false") by adding key/value
# pairs below.
featureGates:
  # Enables the Service level granularity for CARM. See https://github.com/aws-controllers-k8s/community/issues/2031
  ServiceLevelCARM: false
  # Enables the Team level granularity for CARM. See https://github.com/aws-controllers-k8s/community/issues/2031
  TeamLevelCARM: false
  # Enable ReadOnlyResources feature/annotation. 
  ReadOnlyResources: true
  # Enable ResourceAdoption feature/annotation. 
  ResourceAdoption: true
  # Enable IAMRoleSelector, a multirole feature, replacing CARM. See https://github.com/aws-controllers-k8s/community/pull/2628
  IAMRoleSelector: false
  # Enable IgnoreFieldDrift, services.k8s.aws/ignore-field-drift annotation. See https://aws-controllers-k8s.github.io/docs/guides/ignore-field-drift
  IgnoreFieldDrift: false
