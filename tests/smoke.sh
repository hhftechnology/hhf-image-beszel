#!/bin/sh
set -eu
image="${1:?candidate image required}"
[ "$(docker image inspect --format '{{.Config.User}}' "$image")" = "1000:1000" ]
id=''
volume=''
cleanup(){ [ -z "$id" ] || docker rm -f -v "$id" >/dev/null 2>&1 || true; [ -z "$volume" ] || docker volume rm "$volume" >/dev/null 2>&1 || true; }
trap cleanup EXIT INT TERM
wait_http(){ n=0;until docker exec "$id" /usr/local/bin/http-probe "$@" >/dev/null 2>&1;do n=$((n+1));[ "$n" -lt 35 ]||{ docker logs "$id" >&2;exit 1;};sleep 1;done; }
new_volume(){ v="hhf-f3-app-$$-$(date +%s)";if docker volume inspect "$v" >/dev/null 2>&1;then exit 1;fi;volume=$(docker volume create "$v"); }
helper='golang@sha256:d545147393d9f53226bb60624f0f53a6173493c9d3eb456ec800e15b9152036e'
new_volume
id=$(docker run -d --network none --read-only --security-opt no-new-privileges --cap-drop ALL --tmpfs /tmp:mode=1777 -v "$volume:/beszel/var" "$image")
wait_http http://127.0.0.1:8090/api/health
docker exec "$id" /usr/local/bin/hub superuser create synthetic-admin@example.invalid 'hhf-synthetic-acceptance-credential' --dir=/beszel/var >/dev/null
docker run --rm --network "container:$id" --read-only "$helper" python3 -c 'import urllib.request,json; body=json.dumps({"identity":"synthetic-admin@example.invalid","password":"hhf-synthetic-acceptance-credential"}).encode(); r=urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:8090/api/collections/_superusers/auth-with-password",data=body,headers={"Content-Type":"application/json"}),timeout=10); assert r.status==200 and json.load(r).get("token")'
docker stop "$id" >/dev/null
docker start "$id" >/dev/null
wait_http http://127.0.0.1:8090/api/health
docker run --rm --network "container:$id" --read-only "$helper" python3 -c 'import urllib.request,json; body=json.dumps({"identity":"synthetic-admin@example.invalid","password":"hhf-synthetic-acceptance-credential"}).encode(); r=urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:8090/api/collections/_superusers/auth-with-password",data=body,headers={"Content-Type":"application/json"}),timeout=10); assert r.status==200 and json.load(r).get("token")'
echo 'PASS Beszel health, synthetic superuser sign-in, persisted authentication after restart.'
