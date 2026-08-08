#!/bin/bash
set -e

# 1.
apt-get update -y
apt-get install -y curl git build-essential

# 2.
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

# 3.
npm install -g pm2

# 4.
mkdir -p /var/www/myclothes-app
cd /var/www/myclothes-app

# 5.
cat << 'EOF' > package.json
{
  "name": "myclothes-backend",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.19.2"
  }
}
EOF

cat << 'EOF' > server.js
const express = require('express');
const os = require('os');
const app = express();
const PORT = 3000;

app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    instance: os.hostname(),
    timestamp: new Date().toISOString()
  });
});

app.listen(PORT, () => {
  console.log(`MyClothes App listening on port ${PORT}`);
});
EOF

# 6.
npm install
pm2 start server.js --name "myclothes-app"
pm2 save
pm2 startup systemd -u root --hp /root
