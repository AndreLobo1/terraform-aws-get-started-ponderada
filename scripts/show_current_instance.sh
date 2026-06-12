#!/bin/zsh
set -euo pipefail

aws ec2 describe-instances \
  --filters "Name=tag:Name,Values=learn-terraform" "Name=instance-state-name,Values=running" \
  --region us-west-2
