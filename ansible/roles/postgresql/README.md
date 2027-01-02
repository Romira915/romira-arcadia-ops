# PostgreSQL Role

PostgreSQLのインストールと設定を行うrole。

- `version` のメジャーバージョンを、PostgreSQL 公式の apt から入れる。`postgresql` などの版によらないパッケージは、新しいメジャーバージョンを連れてくるため、公式の apt からは入れない。
- pg_bigm はパッケージがないため、使い捨てのコンテナでビルドして入れる。`pg_bigm.tag` を変えると、ビルドし直す。
- `version` を上げると、前のメジャーバージョンの DB・利用者・設定を `pg_upgradecluster` で移す。その間は接続できない。前のデータは止めた状態で残るので、確かめたら `pg_dropcluster <前の版> main` で消す。
- 拡張のパッケージが新しいマイナーバージョンを求めると、PostgreSQL も上がり、再起動する。

## Requirements

- Ubuntu 20.04/22.04/24.04
- Docker（pg_bigm のビルドに使う）
- `community.postgresql` collection

## Role Variables

```yaml
postgresql:
  version: "19"
  extension_packages:
    - postgresql-19-pgvector
  pg_bigm:
    tag: v1.2-20261118
    sha256: <ソースの tar.gz の SHA-256>
  databases:
    - name: blog_romira_dev
      owner: blog
  # ソケットから、OS の利用者名によらずパスワードで入れる DB と利用者。コンテナから使う DB に書く。
  socket_password_logins:
    - db: hasu_chronicle
      users: [chronicle_public]
  users:
    - name: blog
      password: "{{ vault_postgresql.blog_password }}"
      db: blog_romira_dev
```

## Example Playbook

```yaml
- hosts: servers
  roles:
    - docker
    - postgresql
```

## License

MIT
