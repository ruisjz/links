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
| `site/index.html` | A página (português) |
| `site/en/index.html` | A mesma página em inglês |
| `site/fonts/` | Fonte Inter, alojada no próprio site, e a sua licença (OFL) |
| `site/foto.jpg` | A foto (opcional; sem ela aparece a inicial) |
| `site/og-image.png` | Imagem que aparece ao partilhar o link (1200×630) |
| `site/favicon.ico`, `favicon-192.png`, `apple-touch-icon.png` | Ícones (separador, Google, ecrã do telemóvel) |
| `site/robots.txt`, `site/sitemap.xml` | Indicações para os motores de busca |
| `deploy/install.sh` | Instala tudo numa VPS Alpine Linux |
| `deploy/nginx/links.conf` | Configuração do nginx |
| `docs/haproxy-exemplo.cfg` | Exemplo de *backend* para o HAProxy |
| `docs/og-image.html` | Modelo da imagem de partilha |
| `docs/og-image.js` | Gera `site/og-image.png` a partir do modelo |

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

A página existe em português (`site/index.html`) e em inglês (`site/en/index.html`). **Ao mudar uma, mude também a outra**: o texto é traduzido, mas o resto (links, ícones, cores) deve ser igual.

- **Frase:** procure `A carregar novos projetos…`
- **Frase em inglês:** procure `Loading new projects…` em `site/en/index.html`
- **Novo perfil:** copie um bloco `<a>…</a>` dentro de `<nav class="perfis">` e mude o link, o nome, a descrição e o ícone.
- **Descrições:** a linha pequena por baixo de cada nome (`class="desc"`), por exemplo `Joga comigo`. Os logótipos oficiais estão em [Simple Icons](https://simpleicons.org).
- **Cores:** no início do `<style>`, em `:root`. O primeiro bloco é o modo claro e o segundo o escuro.

## Imagem de partilha

Quando alguém partilha o link no WhatsApp, Discord, Instagram, etc., aparece um cartão com a imagem `site/og-image.png`.

Para a mudar (por exemplo, depois de pôr a `foto.jpg` ou de trocar a frase), edite `docs/og-image.html` e volte a gerar a imagem:

```sh
npm i -D playwright && npx playwright install chromium
node docs/og-image.js
```

As redes sociais guardam a pré-visualização em cache durante algum tempo. Para ver a versão nova logo, use o [Facebook Sharing Debugger](https://developers.facebook.com/tools/debug/), que também atualiza o WhatsApp e o Instagram.

## Google

A página está preparada para aparecer bem nas pesquisas:

- **Dados estruturados** (`ProfilePage` em JSON-LD) dizem ao Google que a página é o perfil de ruisjz e quais são os outros perfis (`sameAs`).
- **Título e descrição** com os nomes das redes, um endereço canónico, `robots.txt` e `sitemap.xml`.
- **Ícone** a partir do avatar, que aparece ao lado do resultado.

Para o Google encontrar a página mais depressa e para ver por que pesquisas aparece:

1. Entre no [Google Search Console](https://search.google.com/search-console) e adicione a propriedade **`https://links.ruisjz.pt`** (tipo "Prefixo do URL").
2. Confirme que o site é seu. O mais simples é o **registo DNS TXT** no painel do domínio.
3. Em **Sitemaps**, submeta `sitemap.xml`.
4. Em **Inspeção de URL**, peça a indexação de `https://links.ruisjz.pt/`.

Pode testar os dados estruturados no [Teste de resultados avançados](https://search.google.com/test/rich-results).

Ao acrescentar um perfil, junte-o também à lista `sameAs` no `<script type="application/ld+json">` das duas páginas.

As duas páginas apontam uma para a outra (`hreflang`), e o `sitemap.xml` lista ambas, para o Google mostrar a versão certa a cada pessoa.

## Licença

O código está sob a licença [MIT](LICENSE). Os logótipos são marcas dos respetivos donos e vêm do [Simple Icons](https://simpleicons.org) (CC0).
