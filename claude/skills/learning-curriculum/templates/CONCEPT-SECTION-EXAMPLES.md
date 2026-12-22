# Concept section: worked examples

The micro layer of a lesson (SKILL.md §2). Each section opens with the problem the concept solves, lists how it behaves, then gives every way to use it its own example, result and failure. A CLI block and, where fields are easy to confuse, a table close it. The same shape works in any domain.

These two show the expected depth. A concept with only one form is shorter: one example, no `###` subsections.

---

## Example 1: Kubernetes ConfigMap

## ConfigMap

A ConfigMap holds non-secret configuration as key/value pairs, outside the container image. The same image can then run in dev and prod with different settings.

- A key can hold one value (`MODE: prod`) or a whole file (`app.conf: |`).
- The Pod and the ConfigMap must be in the same namespace.
- All values are strings, so quote numbers and booleans (`"3"`, `"true"`).
- ⚠️ Environment variables are fixed when the container starts. Only volume mounts pick up edits, after about a minute, and `subPath` mounts never do.
- `immutable: true` blocks changes to the data. To change it, delete and recreate the ConfigMap, then its Pods.

The subsections below all use this one:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app
  namespace: demo
data:
  MODE: prod
  RETRIES: "3"             # quoted: values must be strings
  app.conf: |              # a whole file under one key
    log_level=info
    port=8080
```

### One key as an environment variable

Use it when the app needs a few values, or expects a different variable name from the key.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cm-one-key
  namespace: demo
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      env:
        - name: APP_MODE           # the name the app sees
          valueFrom:
            configMapKeyRef:
              name: app            # the ConfigMap
              key: MODE            # the key inside it
```

**Result:** `kubectl exec cm-one-key -n demo -- printenv APP_MODE` prints `prod`. No other key reaches the container.

**Fails when:** the ConfigMap or the key is missing. The Pod shows `CreateContainerConfigError`, and its events name what is missing. `optional: true` on the ref lets it start without the variable.

### Every key as environment variables

Use it when the keys are already named the way the app expects.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cm-all-keys
  namespace: demo
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      envFrom:
        - configMapRef:
            name: app
```

**Result:** `printenv MODE RETRIES` in the container prints `prod` and `3`.

**Doesn't do:** follow edits. After changing the ConfigMap, restart the Pod (`kubectl rollout restart` for a Deployment).

### Keys as files in a volume

Use it for config files, or when the app can reload changes without a restart.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: cm-files
  namespace: demo
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - name: config
          mountPath: /etc/app      # hides anything the image has here
          readOnly: true
  volumes:
    - name: config
      configMap:
        name: app
        items:                     # leave out to get one file per key
          - key: app.conf
            path: app.conf
```

**Result:** `ls /etc/app` in the container shows only `app.conf`. Without `items` it shows `MODE`, `RETRIES` and `app.conf`.

**Fails when:** the ConfigMap is missing. The Pod stays in `ContainerCreating` with a `FailedMount` event. To add one file to a directory that already has files, mount it with `subPath`, and accept that it won't update.

### Commands

```bash
kubectl create namespace demo
kubectl create configmap app --from-literal=MODE=prod --from-literal=RETRIES=3 --from-file=app.conf -n demo
kubectl create configmap app --from-literal=MODE=prod --from-literal=RETRIES=3 --from-file=app.conf -n demo --dry-run=client -o yaml > cm.yaml
vim cm.yaml                                        # add what the flags can't set, e.g. immutable
kubectl apply -f cm.yaml                           # then apply the three Pods above
kubectl describe configmap app -n demo             # every key with its value
kubectl edit configmap app -n demo                 # set MODE to dev
kubectl exec cm-one-key -n demo -- printenv APP_MODE        # still prod: env is fixed at start
kubectl exec cm-files -n demo -- cat /etc/app/app.conf      # file edits show up after about a minute
kubectl delete configmap app -n demo               # running Pods keep their values; new ones fail to start
```

| Field | Gives you | Follows edits |
|---|---|---|
| `env[].valueFrom.configMapKeyRef` | one key, renamed if you like | no |
| `envFrom[].configMapRef` | every key, same names | no |
| `volumes[].configMap` | one file per key | yes, after about a minute |
| `volumeMounts[].subPath` | one file inside an existing directory | never |

---

## Example 2: systemd service (outside Kubernetes)

## systemd service unit

A service unit tells systemd how to start, stop, restart and order one program. It replaces starting the program by hand, which doesn't survive a crash or a reboot.

- systemd reads `/etc/systemd/system/` before `/usr/lib/systemd/system/`, so your files win over packaged ones.
- `enable` means "start at boot" and `start` means "start now". Neither implies the other.
- ⚠️ After changing a unit file, run `daemon-reload` and then restart the service. Until then systemd keeps the old definition.
- ⚠️ A comment needs its own line. After a value it becomes part of the value, and systemd ignores the setting.
- `Restart=on-failure` restarts after a non-zero exit, a crash signal or a timeout, but not after a clean exit.

### A full unit, for your own service

Use it when no package ships a unit for the program.

```ini
# /etc/systemd/system/web.service
[Unit]
Description=Demo web server
Wants=network-online.target
# After= only orders; Wants= above is what pulls the target in
After=network-online.target

[Service]
ExecStart=/usr/bin/python3 -m http.server 8080
WorkingDirectory=/srv/web
User=webdemo
Restart=on-failure

[Install]
# the target that "enable" hooks into
WantedBy=multi-user.target
```

**Result:** `systemctl is-active web` prints `active`, and `curl -s localhost:8080` returns a directory listing.

**Fails when:**

| `systemctl status` shows | Cause |
|---|---|
| `status=200/CHDIR` | `/srv/web` doesn't exist, or `webdemo` can't enter it |
| `status=203/EXEC` | the `ExecStart` path is wrong or not executable |
| `status=217/USER` | `webdemo` doesn't exist |

### A drop-in, for a packaged service

Use it to change a few settings and still receive the package's updates to the rest. `systemctl edit nginx` creates the file.

```ini
# /etc/systemd/system/nginx.service.d/override.conf
[Service]
# an empty ExecStart= clears the packaged one; without it the unit is refused
ExecStart=
ExecStart=/usr/sbin/nginx -c /etc/nginx/custom.conf
```

**Result:** `systemctl cat nginx` prints the packaged unit, then your drop-in below it.

**Undo:** `sudo systemctl revert nginx` removes the drop-in.

### Commands

```bash
sudo useradd --system --no-create-home webdemo     # its own account, not root or nobody
sudo mkdir -p /srv/web
sudo systemctl edit --force --full web.service     # create the unit in an editor
systemd-analyze verify /etc/systemd/system/web.service      # no output: no problems found
sudo systemctl daemon-reload                       # needed if you edited the file any other way
sudo systemctl enable --now web.service            # start now and at boot
systemctl status web.service --no-pager            # Active: active (running)
journalctl -u web.service -n 20 --no-pager         # the program's own output
systemctl show web.service -p Restart -p User      # the values systemd is using
sudo systemctl restart web.service                 # after a change
sudo systemctl disable --now web.service
sudo rm /etc/systemd/system/web.service && sudo systemctl daemon-reload
```
