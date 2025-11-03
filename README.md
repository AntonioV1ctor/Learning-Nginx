
# Configuração de Proxy Reverso Nginx para Rails (Versão HTTP)

Este guia descreve os passos necessários para configurar um proxy reverso no Nginx para uma aplicação Ruby on Rails utilizando Puma, sem SSL. Ele também cobre como organizar os arquivos de configuração, habilitar os sites e permitir acesso local via nome de host.

---

## 1. Criar arquivo de configuração do Rails

Crie o arquivo `rails.conf` em `/etc/nginx/sites-available` com o seguinte conteúdo:

```nginx
upstream app {
    server unix:/srv/my-app/tmp/sockets/puma.sock fail_timeout=0;
}

server {
    server_name www.apirailsbaikal.com;

    listen 80;
    listen [::]:80;

    root /srv/my-app/public;
    index index.html;

    try_files $uri/index.html $uri @app;

    location @app {
        expires epoch;

        proxy_pass http://127.0.0.1:3000;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header Host $http_host;
        proxy_redirect off;

        proxy_hide_header X-Powered-By;
    }

    error_page 500 502 503 504 /500.html;
    client_max_body_size 4G;
    keepalive_timeout 10;

    # Linhas abaixo podem ser descomentadas caso possua certificados SSL
    # listen 443 ssl;
    # ssl_certificate     /etc/nginx/ssl/certificate.crt;
    # ssl_certificate_key /etc/nginx/ssl/private.key;
    # if ($scheme = http) {
    #     return 301 https://$host$request_uri;
    # }
}
```

> **Observação:** As linhas relacionadas a SSL devem ser descomentadas apenas se os certificados estiverem disponíveis no caminho indicado.

---

## 2. Habilitar o site do Rails

Crie um link simbólico para habilitar a configuração no Nginx:

```bash
sudo ln -s /etc/nginx/sites-available/rails.conf /etc/nginx/sites-enabled/
```

---

## 3. Criar arquivo de configuração default

Para proteger o Nginx de acesso acidental a outros virtual hosts, crie `default.conf` em `/etc/nginx/sites-available` com o seguinte conteúdo:

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;

    # Todas as requisições retornam 404
    location / {
        return 404;
    }

    # Necessário para evitar recursão no retorno do 404
    location = /404.html {
        internal;
    }
}
```

---

## 4. Habilitar o site default

Crie o link simbólico para habilitar o default:

```bash
sudo ln -s /etc/nginx/sites-available/default.conf /etc/nginx/sites-enabled/
```

---

## 5. Configurar host local

Para que a aplicação seja acessível via URL personalizada localmente, adicione uma entrada no arquivo `/etc/hosts`:

```text
127.0.0.1   www.apirailsbaikal.com
```

Isso garante que ao acessar `http://www.apirailsbaikal.com`, a requisição seja direcionada para sua máquina local.

---

## 6. Incluir sites-enabled no nginx.conf

No arquivo `/etc/nginx/nginx.conf`, dentro do bloco `http { ... }`, adicione:

```nginx
include /etc/nginx/sites-enabled/*;
```

> Isso garante que o Nginx carregue os arquivos de configuração dos sites habilitados.

> **Referência:** O `nginx.conf` utilizado como base foi retirado deste repositório:
> [nginx-for-nodejs](https://github.com/wesleymilan/nginx-for-nodejs/blob/main/config/nginx/nginx.conf)

---

## 7. Reiniciar serviços

1. Pare o servidor Rails, caso esteja rodando no terminal:

```text
Ctrl + C
```

2. Reinicie o Nginx para carregar as novas configurações:

```bash
sudo systemctl restart nginx
```

3. Inicie novamente o servidor Rails (Puma) se necessário:

```bash
rails s -e development
# ou se estiver usando systemd:
sudo systemctl restart puma
```

---

## Observações finais

* O proxy reverso pode ser configurado para utilizar **socket Unix** (mais performático) ou **TCP** (`127.0.0.1:3000`). Para teste local, TCP é mais simples.
* Certifique-se de que o usuário do Nginx tenha permissão de leitura e escrita no socket, caso use socket Unix. Por exemplo, se o Nginx rodar como `nobody`:

```bash
sudo mkdir -p /srv/my-app/tmp/sockets/
sudo chown -R nobody:nogroup /srv/my-app/tmp/sockets/
sudo chmod 770 /srv/my-app/tmp/sockets/
```

* Caso esteja utilizando apenas TCP para testes locais, não é necessário ajustar permissões de socket.
