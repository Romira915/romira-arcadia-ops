# vaultwarden

Vaultwarden と、その PostgreSQL を Docker Compose で動かす。

- 設定は各 inventory の `vaultwarden` に書く。
- 秘密の値は、サーバーの `<project_dir>/.env`（root だけが読める）に置く。`DATABASE_URL`・`ADMIN_TOKEN`・`POSTGRES_USER`・`POSTGRES_PASSWORD` の4つ。
- `postgres.previous_data_dir` にデータがあり、`postgres.data_dir` にないときだけ、Vaultwarden を止めてデータを移す。途中で失敗したら、元の設定と元のデータで起動し直す。元のデータは消さない。
- バックアップは `/usr/local/sbin/vaultwarden-backup` が取る。毎日の実行は inventory の `files/cron/vaultwarden` にある。

適用（必ず先に `--check --diff` を付けて確かめる）:

```shell
ansible-playbook -i inventories/oci-tokyo-ampere/hosts oci-tokyo-ampere.yml --tags vaultwarden,cron,systemd-units
```
