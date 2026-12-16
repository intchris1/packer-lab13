# ПР №13. Образ с Packer и запуск через Ansible

Flask-приложение за Nginx. Packer собирает образ ВМ, настройку внутри образа делает Ansible
(как provisioner). Второй плейбук Ansible создаёт ВМ из этого образа и проверяет приложение.

Платформа: Yandex Cloud. ОС: Ubuntu 22.04. Flask запускается через Gunicorn как служба systemd,
Nginx проксирует запросы на порт 80.

## Структура

```
app/                    код Flask (app.py, requirements.txt)
ansible/
  provision.yml         сборка образа (вызывается из Packer)
  deploy.yml            создание ВМ и проверка
  roles/flask_app       python, venv, gunicorn, systemd
  roles/nginx           nginx + reverse proxy
packer/
  flask-image.pkr.hcl   шаблон Packer
```

## Что нужно

- установлены packer, ansible, yc;
- yc настроен (`yc init`), выбран каталог;
- ssh-ключ `~/.ssh/yc_lab` и `~/.ssh/yc_lab.pub`.

Ключи и токены в репозиторий не кладём, см. `.gitignore`.

## Сборка образа

```bash
export YC_TOKEN=$(yc iam create-token)
export YC_FOLDER_ID=$(yc config get folder-id)

cd packer
packer init .
packer validate .
packer build .
```

Образ попадает в семейство `flask-nginx`. Мой образ: `flask-nginx-1797431540`,
id `fd8h1bgpf4cpg7d8m2f0` (собран в зоне ru-central1-d).

Посмотреть образы:

```bash
yc compute image list | grep flask-nginx
```

## Создание ВМ и запуск

```bash
cd ansible
ansible-playbook deploy.yml
```

Плейбук создаёт ВМ из образа `flask-nginx`, ждёт SSH, проверяет что службы включены, и дёргает
HTTP на 80 порту. Если ВМ с таким именем уже есть, новую не создаёт.

## Проверка

```bash
IP=$(yc compute instance get --name flask-vm-prvis-sbitneva --format json \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["network_interfaces"][0]["primary_v4_address"]["one_to_one_nat"]["address"])')

curl -i http://$IP/

# перезагрузка - приложение должно подняться само
yc compute instance restart --name flask-vm-prvis-sbitneva
sleep 40 && curl -i http://$IP/

# повторный запуск плейбука не плодит ВМ
ansible-playbook deploy.yml
```

## Удаление

```bash
yc compute instance delete --name flask-vm-prvis-sbitneva
yc compute image delete --id <image-id>
```
