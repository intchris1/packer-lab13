import socket

from flask import Flask

app = Flask(__name__)


PAGE = """<!DOCTYPE html>
<html lang="ru">
<head><meta charset="UTF-8"><title>status</title></head>
<body>
<h1>Flask + Nginx, образ собран Packer и Ansible</h1>
<p>Kristina Sbitneva, ПРВИС</p>
<p>Hostname: {host}</p>
</body>
</html>
"""


@app.route("/")
def index():
    return PAGE.format(host=socket.gethostname())


@app.route("/health")
def health():
    return "ok\n"
