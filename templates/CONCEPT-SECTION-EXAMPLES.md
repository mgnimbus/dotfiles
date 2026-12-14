# Concept section: worked examples

The micro layer of a lesson (SKILL.md §2). Each section has bullets, one minimal declarative example, and a progressive CLI block. The same shape works in any domain.

---

## Example 1: Kubernetes Deployment

## Deployment

- Manages ReplicaSets, which manage Pods; you describe the desired state and the controller converges to it.
- Changing the Pod template creates a new ReplicaSet and rolls Pods over (default `RollingUpdate`).
- `spec.selector` must match the template labels, and it is immutable after creation.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: app
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web          # must match the template labels
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: nginx
          image: nginx:1.27
```

```bash
kubectl create deployment web --image=nginx:1.27 --replicas=3 -n app                          # imperative
kubectl create deployment web --image=nginx:1.27 --replicas=3 -n app --dry-run=client -o yaml > web.yaml
vim web.yaml                                                                                  # add what flags can't set
kubectl apply -f web.yaml -n app
kubectl get deploy,rs,po -n app -l app=web
kubectl scale deployment web --replicas=5 -n app
kubectl set image deployment/web nginx=nginx:1.28 -n app                                      # new ReplicaSet
kubectl rollout undo deployment/web -n app
kubectl delete deployment web -n app                                                          # also deletes its ReplicaSets and Pods
```

---

## Example 2: systemd service (outside Kubernetes)

## systemd service unit

- A unit file describes how systemd starts, restarts and orders one service.
- Files in `/etc/systemd/system/` override packaged units in `/usr/lib/systemd/system/`.
- After any unit-file change, run `daemon-reload` or systemd keeps the old definition.

```ini
# /etc/systemd/system/web.service
[Unit]
Description=Demo web server
After=network-online.target

[Service]
ExecStart=/usr/bin/python3 -m http.server 8080
Restart=on-failure       # restart only on a non-zero exit
User=nobody

[Install]
WantedBy=multi-user.target
```

```bash
sudo systemctl edit --force --full web.service     # create the unit in an editor
sudo systemctl daemon-reload                       # pick up the new file
sudo systemctl enable --now web.service            # start now and at boot
systemctl status web.service --no-pager
journalctl -u web.service -n 20 --no-pager         # recent logs
systemctl cat web.service                          # the definition systemd is using
sudo systemctl disable --now web.service
sudo rm /etc/systemd/system/web.service && sudo systemctl daemon-reload
```
