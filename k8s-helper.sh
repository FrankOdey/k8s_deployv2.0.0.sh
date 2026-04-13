#!/bin/bash

echo "Kubernetes Helper Script"

while true; do
  echo ""
  echo "1) List running pods, deployment, statefulset, configmap, ingress, etc in a namespace"
  echo "2) Get and tail logs of a pod in a namespace"
  echo "3) Scale a deployment or statefulset"
  echo "4) Rollout restart a deployment"
  echo "5) Delete a pod"
  echo "6) Edit a configmap, deployment, or statefulset"
  echo "7) Exit"
  read -p "Choose an option: " option

  case $option in
    1)
      read -p "Enter a partial namespace name: " ns_partial
      namespaces=$(kubectl get namespaces | grep -i "$ns_partial" | awk '{print $1}')
      if [[ -z $namespaces ]]; then
        echo "No matching namespace found."
      else
        echo "Matching namespaces:"
        echo "$namespaces" | nl -w2 -s') '
        read -p "Select a namespace (enter the number): " ns_choice
        namespace=$(echo "$namespaces" | sed -n "${ns_choice}p")
        if [[ -z $namespace ]]; then
          echo "Invalid selection."
        else
          echo "Selected namespace: $namespace"
          echo "What resource type do you want to list?"
          echo "1) Pods"
          echo "2) Deployments"
          echo "3) StatefulSets"
          echo "4) ConfigMaps"
          echo "5) Ingresses"
          echo "6) All resources"
          read -p "Select a resource type (enter the number): " resource_choice
          case $resource_choice in
            1)
              echo "Listing Pods in namespace: $namespace"
              kubectl get pods -n "$namespace"
              ;;
            2)
              echo "Listing Deployments in namespace: $namespace"
              kubectl get deployments -n "$namespace"
              ;;
            3)
              echo "Listing StatefulSets in namespace: $namespace"
              kubectl get statefulsets -n "$namespace"
              ;;
            4)
              echo "Listing ConfigMaps in namespace: $namespace"
              kubectl get configmaps -n "$namespace"
              ;;
            5)
              echo "Listing Ingresses in namespace: $namespace"
              kubectl get ingresses -n "$namespace"
              ;;
            6)
              echo "Listing all resources in namespace: $namespace"
              kubectl get all -n "$namespace"
              ;;
            *)
              echo "Invalid resource type selection."
              ;;
          esac
        fi
      fi
      ;;
    2)
      read -p "Enter a partial namespace name: " ns_partial
      namespaces=$(kubectl get namespaces | grep -i "$ns_partial" | awk '{print $1}')
      if [[ -z $namespaces ]]; then
        echo "No matching namespace found."
      else
        echo "Matching namespaces:"
        echo "$namespaces" | nl -w2 -s') '
        read -p "Select a namespace (enter the number): " ns_choice
        namespace=$(echo "$namespaces" | sed -n "${ns_choice}p")
        if [[ -z $namespace ]]; then
          echo "Invalid selection."
        else
          echo "Selected namespace: $namespace"
          read -p "Enter a partial pod name: " pod_partial
          pods=$(kubectl get pods -n "$namespace" | grep -i "$pod_partial" | awk '{print $1}')
          if [[ -z $pods ]]; then
            echo "No matching pod found in namespace $namespace."
          else
            echo "Matching pods:"
            echo "$pods" | nl -w2 -s') '
            read -p "Select a pod (enter the number): " pod_choice
            pod=$(echo "$pods" | sed -n "${pod_choice}p")
            if [[ -z $pod ]]; then
              echo "Invalid selection."
            else
              echo "Selected pod: $pod"
              read -p "Enter the number of lines to tail (default: 100): " lines
              lines=${lines:-100}
              read -p "Do you want to follow the logs? (y/n): " follow_choice
              if [[ "$follow_choice" =~ ^[Yy]$ ]]; then
                echo "Following logs..."
                kubectl logs -n "$namespace" "$pod" --tail="$lines" -f
              else
                echo "Showing static logs..."
                kubectl logs -n "$namespace" "$pod" --tail="$lines"
              fi
            fi
          fi
        fi
      fi
      ;;
    3)
      read -p "Enter a partial namespace name: " ns_partial
      namespaces=$(kubectl get namespaces | grep -i "$ns_partial" | awk '{print $1}')
      if [[ -z $namespaces ]]; then
        echo "No matching namespace found."
      else
        echo "Matching namespaces:"
        echo "$namespaces" | nl -w2 -s') '
        read -p "Select a namespace (enter the number): " ns_choice
        namespace=$(echo "$namespaces" | sed -n "${ns_choice}p")
        if [[ -z $namespace ]]; then
          echo "Invalid selection."
        else
          echo "Selected namespace: $namespace"
          echo "Resources available for scaling:"
          echo "1) Deployment"
          echo "2) StatefulSet"
          read -p "Select a resource type to scale (enter the number): " resource_choice
          case $resource_choice in
            1)
              resource_type="deployment"
              ;;
            2)
              resource_type="statefulset"
              ;;
            *)
              echo "Invalid resource type."
              continue
              ;;
          esac
          resources=$(kubectl get "$resource_type" -n "$namespace" | awk 'NR>1 {print $1}')
          if [[ -z $resources ]]; then
            echo "No $resource_type found in namespace $namespace."
          else
            echo "Matching $resource_type:"
            echo "$resources" | nl -w2 -s') '
            read -p "Select a $resource_type to scale (enter the number): " resource_choice
            resource=$(echo "$resources" | sed -n "${resource_choice}p")
            if [[ -z $resource ]]; then
              echo "Invalid selection."
            else
              read -p "Enter the desired number of replicas: " replicas
              if ! [[ $replicas =~ ^[0-9]+$ ]]; then
                echo "Invalid number of replicas. Please enter a positive integer."
              else
                echo "Scaling $resource_type: $resource to $replicas replicas."
                kubectl scale "$resource_type" "$resource" --replicas="$replicas" -n "$namespace"
              fi
            fi
          fi
        fi
      fi
      ;;
    4)
      read -p "Enter a partial namespace name: " ns_partial
      namespaces=$(kubectl get namespaces | grep -i "$ns_partial" | awk '{print $1}')
      if [[ -z $namespaces ]]; then
        echo "No matching namespace found."
      else
        echo "Matching namespaces:"
        echo "$namespaces" | nl -w2 -s') '
        read -p "Select a namespace (enter the number): " ns_choice
        namespace=$(echo "$namespaces" | sed -n "${ns_choice}p")
        if [[ -z $namespace ]]; then
          echo "Invalid selection."
        else
          echo "Selected namespace: $namespace"
          echo "Fetching deployments in namespace: $namespace"
          deployments=$(kubectl get deployments -n "$namespace" | awk 'NR>1 {print $1}')
          if [[ -z $deployments ]]; then
            echo "No deployments found in namespace: $namespace"
          else
            echo "Available deployments:"
            echo "$deployments" | nl -w2 -s') '
            read -p "Select a deployment to restart (enter the number): " deploy_choice
            deployment=$(echo "$deployments" | sed -n "${deploy_choice}p")
            if [[ -z $deployment ]]; then
              echo "Invalid deployment selection."
            else
              echo "Restarting deployment: $deployment in namespace: $namespace"
              kubectl rollout restart deployment "$deployment" -n "$namespace"
              echo "Rollout restart initiated for deployment: $deployment"
            fi
          fi
        fi
      fi
      ;;
    5)
      read -p "Enter a partial namespace name: " ns_partial
      namespaces=$(kubectl get namespaces | grep -i "$ns_partial" | awk '{print $1}')
      if [[ -z $namespaces ]]; then
        echo "No matching namespace found."
      else
        echo "Matching namespaces:"
        echo "$namespaces" | nl -w2 -s') '
        read -p "Select a namespace (enter the number): " ns_choice
        namespace=$(echo "$namespaces" | sed -n "${ns_choice}p")
        if [[ -z $namespace ]]; then
          echo "Invalid selection."
        else
          echo "Selected namespace: $namespace"
          pods=$(kubectl get pods -n "$namespace" | awk 'NR>1 {print $1}')
          if [[ -z $pods ]]; then
            echo "No pods found in namespace $namespace."
          else
            echo "Matching pods:"
            echo "$pods" | nl -w2 -s') '
            read -p "Select a pod to delete (enter the number): " pod_choice
            pod=$(echo "$pods" | sed -n "${pod_choice}p")
            if [[ -z $pod ]]; then
              echo "Invalid selection."
            else
              echo "Deleting pod: $pod"
              kubectl delete pod "$pod" -n "$namespace"
            fi
          fi
        fi
      fi
      ;;
    6)
      read -p "Enter a partial namespace name: " ns_partial
      namespaces=$(kubectl get namespaces | grep -i "$ns_partial" | awk '{print $1}')
      if [[ -z $namespaces ]]; then
        echo "No matching namespace found."
      else
        echo "Matching namespaces:"
        echo "$namespaces" | nl -w2 -s') '
        read -p "Select a namespace (enter the number): " ns_choice
        namespace=$(echo "$namespaces" | sed -n "${ns_choice}p")
        if [[ -z $namespace ]]; then
          echo "Invalid selection."
        else
          echo "Selected namespace: $namespace"
          echo "Resources available for editing:"
          echo "1) ConfigMap"
          echo "2) Deployment"
          echo "3) StatefulSet"
          read -p "Select a resource type (enter the number): " resource_choice
          case $resource_choice in
            1)
              resource_type="configmap"
              ;;
            2)
              resource_type="deployment"
              ;;
            3)
              resource_type="statefulset"
              ;;
            *)
              echo "Invalid resource type."
              continue
              ;;
          esac
          resources=$(kubectl get "$resource_type" -n "$namespace" | awk 'NR>1 {print $1}')
          if [[ -z $resources ]]; then
            echo "No $resource_type found in namespace $namespace."
          else
            echo "Matching $resource_type:"
            echo "$resources" | nl -w2 -s') '
            read -p "Select a $resource_type to edit (enter the number): " resource_choice
            resource=$(echo "$resources" | sed -n "${resource_choice}p")
            if [[ -z $resource ]]; then
              echo "Invalid selection."
            else
              echo "Editing $resource_type: $resource"
              kubectl edit "$resource_type" "$resource" -n "$namespace"
            fi
          fi
        fi
      fi
      ;;
    7)
      echo "Exiting..."
      break
      ;;
    *)
      echo "Invalid option. Please try again."
      ;;
  esac
done
