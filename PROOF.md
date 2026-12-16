# Проверка работы

Kristina Sbitneva, ПРВИС. Yandex Cloud, зона ru-central1-d.

## packer build (образ собран, provisioner = ansible)

```
==> yandex.flask: PLAY RECAP *********************************************************************
==> yandex.flask: default                    : ok=14   changed=12   unreachable=0    failed=0    skipped=0
==> yandex.flask: Creating image: flask-nginx-1797431540
==> yandex.flask: Waiting for image to complete...
==> yandex.flask: Success image create...
Build 'yandex.flask' finished after 5 minutes 5 seconds.

==> Builds finished. The artifacts of successful builds are:
--> yandex.flask: A disk image was created: flask-nginx-1797431540 (id: fd8h1bgpf4cpg7d8m2f0) with family name flask-nginx
```

## ansible-playbook deploy.yml (ВМ из образа + запуск)

```
TASK [Show public IP] **********************************************************
ok: [localhost] => { "msg": "VM flask-vm-prvis-sbitneva public IP: 153.51.181.65" }

TASK [Ensure Flask service is enabled and started] *** ok: [153.51.181.65]
TASK [Ensure nginx is enabled and started] *** ok: [153.51.181.65]

TASK [Show the returned page] **************************************************
ok: [localhost] => { "msg": "<!DOCTYPE html><html lang='en'><head><meta charset='UTF-8'><title>Flask via Packer &amp; Ansible</title></head><body><h1>Flask + Nginx, образ собран Packer и Ansible</h1><p>Kristina Sbitneva, ПРВИС</p><p>Hostname: fv47sh98aqqjtsauhvv5</p></body></html>" }

PLAY RECAP *********************************************************************
153.51.181.65              : ok=3    changed=0    unreachable=0    failed=0
localhost                  : ok=12   changed=3    unreachable=0    failed=0
```

## curl на 80 порт

```
$ curl -i http://153.51.181.65/
HTTP/1.1 200 OK
Server: nginx/1.18.0 (Ubuntu)
Date: Wed, 16 Dec 2026 14:57:48 GMT
Content-Type: text/html; charset=utf-8
Content-Length: 269
Connection: keep-alive

<h1>Flask + Nginx, образ собран Packer и Ansible</h1>
<p>Kristina Sbitneva, ПРВИС</p>
<p>Hostname: fv47sh98aqqjtsauhvv5</p>
```

## Повторный запуск deploy.yml (ВМ не пересоздаётся)

```
TASK [Create the VM from the image family (only if absent)] ********************
skipping: [localhost]

PLAY RECAP *********************************************************************
localhost                  : ok=10   changed=1    unreachable=0    failed=0    skipped=2
```

## После перезагрузки ВМ

```
$ yc compute instance restart --name flask-vm-prvis-sbitneva
...done
$ curl -s -o /dev/null -w "%{http_code}\n" http://153.51.181.65/
200
```

Службы flaskapp и nginx включены через systemd, поэтому после reboot приложение поднимается само.
