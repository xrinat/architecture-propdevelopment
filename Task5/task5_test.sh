#!/bin/bash

# Очистка
echo "Cleaning up..."
kubectl delete pods,services,networkpolicies --all

# Создание целевых подов
echo "Deploying applications..."
kubectl run front-end-app --image=nginx --labels role=front-end --expose --port 80
kubectl run back-end-api-app --image=nginx --labels role=back-end-api --expose --port 80
kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --expose --port 80
kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --expose --port 80

# Создание тестового пода. 
# Внимание: используем sleep infinity, чтобы контейнер точно не упал.
echo "Deploying test-pod..."
kubectl run test-pod --image=alpine --labels role=front-end -- sh -c "sleep 3600"

# Ожидание готовности
echo "Waiting for all pods to be Ready..."
kubectl wait --for=condition=Ready pod --all --timeout=90s

# Применение политик
echo "Applying Network Policies..."
kubectl apply -f non-admin-api-allow.yaml

# Выполнение тестов
echo "------------------------------------------------"
echo "TEST 1: front-end -> back-end-api (Expected: SUCCESS)"
kubectl exec test-pod -- wget -qO- --timeout=2 http://back-end-api-app > /dev/null 2>&1
if [ $? -eq 0 ]; then echo "RESULT: [ OK ]"; else echo "RESULT: [ FAILED ]"; fi

echo "------------------------------------------------"
echo "TEST 2: front-end -> admin-back-end-api (Expected: TIMEOUT)"
kubectl exec test-pod -- wget -qO- --timeout=2 http://admin-back-end-api-app > /dev/null 2>&1
if [ $? -ne 0 ]; then echo "RESULT: [ SUCCESS: BLOCKED ]"; else echo "RESULT: [ FAILED: ACCESS LEAK ]"; fi
echo "------------------------------------------------"

echo "Testing finished."