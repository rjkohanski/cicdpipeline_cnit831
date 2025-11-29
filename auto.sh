#!/bin/bash

# 01_setup_repo.sh
# Automates Part 2: Commit the Sample App to Git

echo "--- Starting Part 2: Setting up Sample App and Git ---"

# 1. Create Directories
echo "Creating directories..."
mkdir -p templates
mkdir -p static

# 2. Create the initial Sample App Files (Port 8080 version)

# Create sample_app.py
cat > sample_app.py <<EOL
from flask import Flask
from flask import request
from flask import render_template

sample = Flask(__name__)

@sample.route("/")
def main():
    return render_template("index.html")

if __name__ == "__main__":
    sample.run(host="0.0.0.0", port=8080)
EOL

# Create templates/index.html
cat > templates/index.html <<EOL
<html>
<head>
  <link rel="stylesheet" href="/static/style.css">
</head>
<body>
  <h1>You are calling me from {{ request.remote_addr }}</h1>
</body>
</html>
EOL

# Create static/style.css
cat > static/style.css <<EOL
body {
  background: lightsteelblue;
}
EOL

# Create sample-app.sh (Initial 8080 version)
cat > sample-app.sh <<EOL
#!/bin/bash
mkdir tempdir
mkdir tempdir/templates
mkdir tempdir/static

cp sample_app.py tempdir/.
cp -r templates/* tempdir/templates/.
cp -r static/* tempdir/static/.

echo "FROM python" >> tempdir/Dockerfile
echo "RUN pip install flask" >> tempdir/Dockerfile
echo "COPY  ./static /home/myapp/static/" >> tempdir/Dockerfile
echo "COPY  ./templates /home/myapp/templates/" >> tempdir/Dockerfile
echo "COPY  sample_app.py /home/myapp/" >> tempdir/Dockerfile
echo "EXPOSE 8080" >> tempdir/Dockerfile
echo "CMD python3 /home/myapp/sample_app.py" >> tempdir/Dockerfile

cd tempdir
docker build -t sampleapp .
docker run -t -d -p 8080:8080 --name samplerunning sampleapp
docker ps -a
EOL

# Make the script executable
chmod +x sample-app.sh

echo "Sample files created."

# 3. Initialize Git
echo "Initializing Git..."
git init

# 4. Configure Git User (Prompting user)
read -p "Enter your Git Name (e.g., John Doe): " git_name
read -p "Enter your Git Email: " git_email

git config --global user.name "$git_name"
git config --global user.email "$git_email"

# 5. Add Remote Origin
read -p "Enter your GitHub Repository URL (e.g., https://github.com/username/sample-app.git): " repo_url

# Remove origin if it exists to avoid errors on re-runs
git remote remove origin 2>/dev/null
git remote add origin "$repo_url"

# 6. Stage, Commit and Push
echo "Staging files..."
git add *

echo "Committing files..."
git commit -m "Committing sample-app files."

echo "--- Setup Complete ---"
echo "To finish Part 2, please run: git push origin master"
echo "(You will need to enter your username and Personal Access Token)"
