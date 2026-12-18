def namespace: .metadata.namespace // "default";
def resource_name: "\(.kind) \(namespace)/\(.metadata.name)";

map(select(.kind == "Deployment")) as $deployments
| map(select(.kind == "Service")) as $services
| [
    (if ($deployments | length) == 0 then "No Deployment rendered" else empty end),
    (if ($services | length) == 0 then "No Service rendered" else empty end),
    ($deployments[] as $deployment
     | $deployment.spec.template.spec.containers[]
     | "\($deployment | resource_name) container \(.name)" as $name
     | (if ((.image // "") | test("@sha256:[0-9a-f]{64}$") | not) then
          "\($name) must use an image digest"
        else empty end),
       (if .readinessProbe == null then
          "\($name) needs a readiness probe"
        else empty end)),
    ($services[] as $service
     | ($service.spec.selector // {}) as $selector
     | select(($selector | length) == 0 or
         (any($deployments[];
           . as $deployment
           | namespace == ($service | namespace)
             and all($selector | to_entries[]; $deployment.spec.template.metadata.labels[.key] == .value))
          | not))
     | "\($service | resource_name) selector matches no Deployment pods")
  ]
| if length == 0 then
    "Staging manifest checks passed"
  else
    (map("- \(.)") | join("\n") + "\n" | halt_error(1))
  end
