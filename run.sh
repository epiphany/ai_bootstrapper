#!/bin/bash

set -e

echo "=============================="
echo " Local AI Offline Installer"
echo " Ollama + Open WebUI + ComfyUI"
echo "=============================="

# --- Update ---
sudo apt update && sudo apt upgrade -y

# --- Packages ---
sudo apt install -y git python3 python3-venv python3-pip curl wget build-essential

# --- Ollama ---
if ! command -v ollama &> /dev/null; then
  echo "Installing Ollama..."
  curl -fsSL https://ollama.com/install.sh | sh
fi

sudo systemctl enable ollama
sudo systemctl start ollama

# --- Pull a default model ---
echo "Downloading Llama model..."
ollama pull llama3

# --- Open WebUI ---
echo "Installing Open WebUI..."

cd ~
if [ ! -d open-webui ]; then
  git clone https://github.com/open-webui/open-webui.git
fi

cd open-webui
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# --- ComfyUI ---
echo "Installing ComfyUI..."

cd ~
if [ ! -d ComfyUI ]; then
  git clone https://github.com/comfyanonymous/ComfyUI.git
fi

cd ComfyUI
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# --- Startup scripts ---
echo "Creating startup scripts..."

cat > ~/start_ai.sh <<EOF
#!/bin/bash

echo "Starting Ollama..."
sudo systemctl start ollama

echo "Starting Open WebUI..."
cd ~/open-webui
source venv/bin/activate
python3 -m open_webui --host 0.0.0.0 --port 3000 &

echo "Starting ComfyUI..."
cd ~/ComfyUI
source venv/bin/activate
python3 main.py --listen 0.0.0.0 --port 8188 &
EOF

chmod +x ~/start_ai.sh

echo ""
echo "=============================="
echo " INSTALL COMPLETE ✅"
echo "=============================="
echo ""
echo "Start everything with:"
echo "  ~/start_ai.sh"
echo ""
echo "Open WebUI:"
echo "  http://localhost:3000"
echo ""
echo "ComfyUI:"
echo "  http://localhost:8188"
echo ""
echo "After models download once, you can go fully offline."
echo ""
