# Datasources

`prometheus.yml` provisions the Prometheus data source for the local Compose stack, where Prometheus is reachable as `prometheus:9090`. The EC2 copy is `ansible/roles/monitoring/files/datasource.yml` and points to `localhost:9090`. Both use uid `prometheus`.
