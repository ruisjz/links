# links

A minha página de links: **[links.ruisjz.pt](https://links.ruisjz.pt)**

Uma página simples com os meus perfis. É um único ficheiro HTML, sem JavaScript nem dependências. O modo claro e o escuro mudam sozinhos, conforme o dispositivo.

<p align="center">
  <img src="docs/screenshot.png" alt="A página no modo claro e no modo escuro" width="560">
</p>

## Como está montado

```
Visitante ──▶ HAProxy (HTTPS) ──┬──▶ VPS 1 · nginx :8080
                                └──▶ VPS 2 · nginx :8080
                                          ▲
                    GitHub ───────────────┘  cada VPS faz git pull de 5 em 5 min (cron)
```

- **Alta disponibilidade:** o HAProxy reparte as visitas pelas duas VPS e consulta o `/healthz` de cada uma. Se uma falhar, deixa de lhe enviar tráfego.
- **Atualizações:** basta fazer `git push`. Em cada VPS, o cron vai buscar as alterações em menos de 5 minutos. Não são precisas chaves nem segredos, porque o repositório é público.
- **Segurança:** o nginx serve apenas a pasta `site/`, bloqueia ficheiros escondidos (como o `.git`) e envia cabeçalhos de segurança. A atualização corre com um utilizador próprio, sem privilégios.

## Estrutura

| Caminho | O que é |
|---|---|
| `site/index.html` | A página |
| `site/foto.jpg` | A foto (opcional; sem ela aparece a inicial) |
| `deploy/install.sh` | Instala tudo numa VPS Alpine Linux |
| `deploy/nginx/links.conf` | Configuração do nginx |
| `docs/haproxy-exemplo.cfg` | Exemplo de *backend* para o HAProxy |

## Instalar numa VPS

Em cada uma das duas VPS (Alpine Linux), como root:

```sh
apk add git
git clone https://github.com/ruisjz/links.git /var/www/links
sh /var/www/links/deploy/install.sh
```

O script instala o nginx, cria um utilizador `links` sem privilégios e ativa a atualização automática no cron. No fim, testa se a página responde.

Por defeito, a página fica na porta **8080**. Para usar outra porta: `PORT=8081 sh /var/www/links/deploy/install.sh`.

Depois, no HAProxy, acrescente as duas VPS como servidores do *backend*, com verificação em `GET /healthz`. Veja o exemplo em [`docs/haproxy-exemplo.cfg`](docs/haproxy-exemplo.cfg).

> **Firewall:** a porta 8080 só deve aceitar ligações do HAProxy. Por exemplo, com o `awall` ou o `iptables` do Alpine, ou com a firewall do painel da TierHive.

## Comandos úteis

```sh
su -s /bin/sh links -c 'git -C /var/www/links pull'   # atualizar já
grep links-update /var/log/messages                    # histórico das atualizações
wget -qO- http://127.0.0.1:8080/healthz                # deve responder "ok"
rc-service nginx status                                # o nginx está a correr?
```

Se mudar o `deploy/nginx/links.conf`, volte a correr o `install.sh` em cada VPS. O `git pull` atualiza só a página.

## Alterar a página

Tudo está em `site/index.html`:

- **Frase:** procure `A carregar novos projetos…`
- **Novo perfil:** copie um bloco `<a>…</a>` dentro de `<nav>` e mude o link, o nome, a descrição e o ícone.
- **Descrições:** a linha pequena por baixo de cada nome (`class="desc"`), por exemplo `Joga comigo`. Os logótipos oficiais estão em [Simple Icons](https://simpleicons.org).
- **Cores:** no início do `<style>`, em `:root`. O primeiro bloco é o modo claro e o segundo o escuro.

## Licença

O código está sob a licença [MIT](LICENSE). Os logótipos são marcas dos respetivos donos e vêm do [Simple Icons](https://simpleicons.org) (CC0).
