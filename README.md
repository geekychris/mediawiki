<p align="center">
  <img src="assets/logo.png" alt="Mediawiki logo" width="180">
</p>

# mediawiki

## Secrets

No credentials are committed. `k8/base/LocalSettings.php` reads `$wgDBpassword`, `$wgSecretKey` and `$wgUpgradeKey` via `getenv()` (`MW_DB_PASSWORD`, `MW_SECRET_KEY`, `MW_UPGRADE_KEY`) with no fallback, and the MariaDB image takes `MYSQL_ROOT_PASSWORD` at run time. Create the Secret before deploying (it is not part of the kustomization):

```sh
kubectl create secret generic db-secret \
  --from-literal=MYSQL_ROOT_PASSWORD='<db root password>' \
  --from-literal=MW_DB_PASSWORD='<same as root password>' \
  --from-literal=MW_SECRET_KEY="$(openssl rand -hex 32)" \
  --from-literal=MW_UPGRADE_KEY="$(openssl rand -hex 8)"
```

Or copy `k8/base/secret.yaml.example` to `k8/base/secret.yaml` (gitignored), fill in the placeholders and `kubectl apply -f` it. For plain Docker run the db image with `-e MYSQL_ROOT_PASSWORD=...`.
