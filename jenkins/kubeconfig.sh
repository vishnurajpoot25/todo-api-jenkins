#!/bin/bash
# Jenkins ke liye limited kubeconfig: sirf "todo" namespace mein deploy kar sake (admin nahi).
#   ./jenkins/kubeconfig.sh            -> jenkins-kubeconfig file (Jenkins mein "Secret file" credential)
set -euo pipefail
CLUSTER=${CLUSTER:-jenkins-demo}                     # kind cluster ka naam
kubectl create namespace todo --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl -n todo create serviceaccount jenkins --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl -n todo create rolebinding jenkins-edit --clusterrole=edit --serviceaccount=todo:jenkins \
  --dry-run=client -o yaml | kubectl apply -f - >/dev/null
TOKEN=$(kubectl -n todo create token jenkins --duration=720h)
CA=$(kubectl config view --raw --minify -o jsonpath='{.clusters[0].cluster.certificate-authority-data}')
cat > jenkins-kubeconfig <<KC
apiVersion: v1
kind: Config
clusters:
- name: kind
  cluster:
    server: https://${CLUSTER}-control-plane:6443
    certificate-authority-data: ${CA}
users:
- name: jenkins
  user:
    token: ${TOKEN}
contexts:
- name: jenkins@kind
  context: { cluster: kind, user: jenkins, namespace: todo }
current-context: jenkins@kind
KC
chmod 600 jenkins-kubeconfig
echo "jenkins-kubeconfig bana (sirf todo namespace ki permission)"
