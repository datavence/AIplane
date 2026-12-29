"""Executar dentro da API local com python manage.py shell, somente em aiplane-check."""
import os
import uuid
from urllib.parse import urlsplit
from types import SimpleNamespace
import requests
from plane.settings.storage import S3Storage
from plane.license.models import InstanceConfiguration
assert os.environ["WEB_URL"] == "http://127.0.0.1:18765"
assert InstanceConfiguration.objects.get(key="ENABLE_SIGNUP").value == "0"
assert InstanceConfiguration.objects.get(key="ENABLE_SMTP").value == "0"
print("Cadastro fechado e SMTP desligado")
host = "127.0.0.1:18765"
s = S3Storage(SimpleNamespace(scheme="http", get_host=lambda: host))
k = "local-check/" + uuid.uuid4().hex + ".txt"
def proxy(url):
    parsed = urlsplit(url)
    assert parsed.netloc == host
    return url.replace(host, "proxy", 1)
data = b"AIplane local upload test"
h = {"Host":host}
form = s.generate_presigned_post(k,"text/plain",5242880)
r = requests.post(proxy(form["url"]), data=form["fields"], files={"file":("test.txt",data,"text/plain")}, headers=h, timeout=12)
print("POST",r.status_code)
assert r.status_code in [200,201,204]
try:
    url = proxy(s.generate_presigned_url(k))
    r = requests.get(url, headers=h,timeout=12)
    print("GET", r.status_code, r.content == data)
    assert r.content == data
    r = requests.get(url.split("?")[0],headers=h,timeout=12)
    print("Sem assinatura",r.status_code)
    assert r.status_code in [401,403,404]
finally:
    S3Storage().s3_client.delete_object(Bucket="uploads", Key=k)
