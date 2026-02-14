#!/bin/bash
set -e

# Update system
yum update -y

# Install Apache Web Server
yum install -y httpd

# Enable and start Apache
systemctl enable httpd
systemctl start httpd

# Install CloudWatch agent
wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

# Create a simple health check page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>Web Tier - ${project_name}</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; }
        .container { background-color: #f0f0f0; padding: 20px; border-radius: 5px; }
        h1 { color: #333; }
        .info { margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>${project_name} - Web Tier</h1>
        <div class="info"><strong>Project:</strong> ${project_name}</div>
        <div class="info"><strong>Environment:</strong> ${environment}</div>
        <div class="info"><strong>Instance ID:</strong> <span id="instance-id">Loading...</span></div>
        <div class="info"><strong>Region:</strong> ${region}</div>
        <div class="info"><strong>Status:</strong> <span style="color: green; font-weight: bold;">Healthy</span></div>
    </div>
    <script>
        fetch('http://169.254.169.254/latest/meta-data/instance-id')
            .then(response => response.text())
            .then(data => document.getElementById('instance-id').textContent = data);
    </script>
</body>
</html>
EOF

echo "Web tier initialization completed successfully"
