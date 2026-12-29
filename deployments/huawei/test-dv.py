import os,uuid
assert os.environ['WEB_URL']=='http://127.0.0.1:18765'
from plane.db.models import User,Profile,Workspace,WorkspaceMember,Project,ProjectMember,Issue,FileAsset
from plane.settings.storage import S3Storage
from django.db import transaction
from rest_framework.test import APIClient
from unittest.mock import patch
assert (User().user_timezone,Profile().language,Profile().start_of_the_week)==('America/Sao_Paulo','pt-BR',1)
print('defaults OK')
s=S3Storage().s3_client
key='dv-check/'+uuid.uuid4().hex
keys=[key]
try:
 with transaction.atomic():
    u=User.objects.create(email='check@example.invalid',username='check',is_active=True)
    w=Workspace.objects.create(name='Teste',slug='dvcheck',owner=u)
    WorkspaceMember.objects.get_or_create(workspace=w,member=u,defaults={'role':20})
    c=APIClient(HTTP_HOST='localhost')
    c.force_authenticate(u)
    def pair(code):
        p=Project.objects.create(workspace=w,name=code,identifier=code,created_by=u)
        m,_=ProjectMember.objects.update_or_create(workspace=w,project=p,member=u,defaults={'role':20})
        i=Issue.objects.create(project=p,workspace=w,name='Teste '+code,created_by=u)
        return p,i,m
    a,i,m=pair('SRC')
    b,j,n=pair('DST')
    data=b'AIplane-check-content'
    s.put_object(Bucket='uploads',Key=key,Body=data)
    f=FileAsset.objects.create(workspace=w,project=a,issue=i,created_by=u,asset=key,attributes={'name':'file.txt','size':len(data),'type':'text/plain'},is_uploaded=True,entity_type='ISSUE_ATTACHMENT')
    path=f'/api/assets/v2/workspaces/{w.slug}/duplicate-assets/{f.id}/'
    def dup(t=j):
        return c.post(path,dict(project_id=str(b.id),entity_id=str(t.id),entity_type='ISSUE_ATTACHMENT'),format='json')
    r=dup()
    assert r.status_code==200,(r.status_code,r.content[:240])
    new=FileAsset.objects.get(pk=r.data['asset_id'],issue=j,project=b,is_uploaded=True)
    keys.append(str(new.asset))
    assert s.get_object(Bucket='uploads',Key=keys[1])['Body'].read()==data
    assert dup(i).status_code==404
    for member in [m,n]:
        ProjectMember.objects.filter(pk=member.pk).update(is_active=False)
        assert dup().status_code==404
        ProjectMember.objects.filter(pk=member.pk).update(is_active=True)
    with patch.object(S3Storage,'copy_object',return_value=None):
        assert dup().status_code==500
    assert FileAsset.objects.filter(issue=j,is_uploaded=True).count()==1
    print('attachment OK, denied source/destination OK, mismatched target OK, storage failure OK')
    def base(p,t): return f'/api/workspaces/{w.slug}/projects/{p.id}/issues/{t.id}/'
    def comment(p,t,html):
        r=c.post(base(p,t)+'comments/',dict(comment_html=html,access='INTERNAL'),format='json')
        assert r.status_code in [200,201],(r.status_code,r.content[:200])
    comment(a,i,'<p>Comentário original</p>')
    r=c.get(base(a,i)+'history/?activity_type=issue-comment')
    assert r.status_code==200 and len(r.data)==1,(r.status_code,str(r.data)[:200])
    comment(b,j,'<p><em>Originally by check</em></p>'+r.data[0]['comment_html'])
    assert 'original' in str(c.get(base(b,j)+'history/?activity_type=issue-comment').data)
    print('comments OK')
    transaction.set_rollback(True)
finally:
 for k in keys:s.delete_object(Bucket='uploads',Key=k)
