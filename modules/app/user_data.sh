#!/bin/bash
set -e

# Update system
yum update -y

# Install Python and pip
yum install -y python3 python3-pip

# Create application directory
mkdir -p /opt/app
cd /opt/app

# Create a simple Python Flask application
cat > app.py <<'EOF'
from flask import Flask, jsonify
import socket
import os
from datetime import datetime

app = Flask(__name__)

@app.route('/')
def health():
    return jsonify({
        'status': 'healthy',
        'hostname': socket.gethostname(),
        'timestamp': datetime.now().isoformat()
    })

@app.route('/health')
def health_check():
    return jsonify({'status': 'ok'}), 200

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080, debug=False)
EOF

# Install Flask
pip3 install flask

# Create systemd service file
cat > /etc/systemd/system/app.service <<EOF
[Unit]
Description=${project_name} Application
After=network.target

[Service]
Type=simple
User=ec2-user
WorkingDirectory=/opt/app
ExecStart=/usr/bin/python3 /opt/app/app.py
Restart=always
RestartSec=10

Environment="ENVIRONMENT=${environment}"
Environment="PROJECT=${project_name}"
Environment="REGION=${region}"

[Install]
WantedBy=multi-user.target
EOF

# Enable and start the application
systemctl daemon-reload
systemctl enable app
systemctl start app

echo "Application tier initialization completed successfully"
