#!/bin/bash
# ============================================
# Srishti AI — EC2 Setup Script (Amazon Linux)
# ============================================
# For Amazon Linux 2 / Amazon Linux 2023 / Deep Learning AMI
# Prerequisite: Attach an IAM Role with the policy from iam-policy.json
#
# Usage:
#   chmod +x setup-ec2.sh
#   ./setup-ec2.sh

set -e

echo "=========================================="
echo "  Srishti AI — EC2 Deployment Setup"
echo "  (Amazon Linux / Deep Learning AMI)"
echo "=========================================="

# 1. System updates
echo "📦 Updating system packages..."
sudo yum update -y

# 2. Install Docker (Amazon Linux comes with docker support)
echo "🐳 Installing Docker..."
sudo yum install -y docker git
sudo systemctl start docker
sudo systemctl enable docker

# Add current user to docker group
sudo usermod -aG docker $USER

# 3. Install Docker Compose plugin
echo "🐳 Installing Docker Compose..."
DOCKER_COMPOSE_VERSION="v2.24.5"
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -SL "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-linux-$(uname -m)" \
  -o /usr/local/lib/docker/cli-plugins/docker-compose
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Verify
docker compose version || echo "⚠️  Docker Compose not found, trying alternative install..."

# 4. Clone the repository
echo "📂 Setting up project..."
REPO_URL="${REPO_URL:-https://github.com/YOUR_USERNAME/shristi-ai.git}"
DEPLOY_DIR="/opt/srishti-ai"
sudo mkdir -p $DEPLOY_DIR
sudo chown $USER:$USER $DEPLOY_DIR
git clone $REPO_URL $DEPLOY_DIR 2>/dev/null || echo "⚠️  Repo already exists, pulling latest..."
cd $DEPLOY_DIR && git pull origin main 2>/dev/null || true

# 5. Set up environment file
echo "🔑 Setting up environment..."
if [ ! -f "$DEPLOY_DIR/.env" ]; then
  cp $DEPLOY_DIR/.env.example $DEPLOY_DIR/.env
  echo ""
  echo "⚠️  IMPORTANT: Edit /opt/srishti-ai/.env with your actual API keys:"
  echo "    nano /opt/srishti-ai/.env"
  echo ""
  echo "  Required keys:"
  echo "    - GEMINI_API_KEY (for Script Generator & Cold DM Generator)"
  echo "    - GOOGLE_APPLICATION_CREDENTIALS (for Voice Generator)"
  echo "    - AWS credentials are picked up from the IAM Role automatically"
  echo ""
fi

# 6. Create credentials directory for Google Cloud TTS
mkdir -p $DEPLOY_DIR/credentials
echo "📁 Place your google-tts-key.json in $DEPLOY_DIR/credentials/"

# 7. Build and start all containers
echo "🚀 Building and starting all 5 features..."
cd $DEPLOY_DIR
sudo docker compose build
sudo docker compose up -d

# 8. Show status
echo ""
echo "=========================================="
echo "  ✅ Deployment Complete!"
echo "=========================================="
echo ""
echo "  Feature URLs (replace <IP> with your EC2 public IP):"
echo ""
echo "  ✍️  Script Generator:    http://<IP>:8501"
echo "  📨  Cold DM Generator:   http://<IP>:8502"
echo "  🔄  Content Repurposer:  http://<IP>:8503"
echo "  🎨  Image Generator:     http://<IP>:8504"
echo "  🎤  Voice Generator:     http://<IP>:8505"
echo ""
echo "  AWS Services Used:"
echo "    - Amazon Bedrock (Claude 3.5 Sonnet) — Script, Cold DM, Repurposer, Image"
echo "    - Amazon Bedrock (Titan Image Gen)   — Image Generator"
echo "    - AWS Polly (Neural TTS)             — Voice Generator"
echo "    - IAM Role                           — Automatic credential management"
echo ""
echo "  Useful commands:"
echo "    sudo docker compose logs -f        # Tail all logs"
echo "    sudo docker compose ps             # Check status"
echo "    sudo docker compose restart script # Restart one service"
echo "    sudo docker compose down           # Stop everything"
echo ""
