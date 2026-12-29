const fs=require("node:fs"), assert=require("node:assert/strict"), {stripTypeScriptTypes}=require("node:module")
const source=fs.readFileSync("apps/web/core/components/issues/issue-modal/base.tsx","utf8")
const helper=source.slice(source.indexOf("const escapeHtml"),source.indexOf("// local imports"))
const body=source.slice(source.indexOf("// Copy attachments"),source.indexOf("// check if we should add issue"))
assert.ok(body.includes("getIssueComments"))
let calls=[]
const data={project_id:"src",sourceIssueId:"s"}, response={id:"t",project_id:"dst"}, workspaceSlug="dvcheck", EFileAssetType={ISSUE_ATTACHMENT:"ISSUE_ATTACHMENT"}
const issueAttachmentService={getIssueAttachments:async(...args)=>{assert.deepEqual(args,["dvcheck","src","s"]);return [{id:"att"}]}}
const fileService={duplicateAsset:async(...args)=>calls.push(args)}
const issueCommentService={getIssueComments:async()=>[{actor_detail:{display_name:"<name>"},created_at:"2026-02-03T00:00:00Z",comment_html:"<p>A</p>",access:"INTERNAL"}],createIssueComment:async(...args)=>calls.push(args)}
eval(stripTypeScriptTypes(helper+"\n(async()=>{"+body+"})()")).then(()=>{
 assert.equal(calls.length,2)
 assert.deepEqual(calls[0],["dvcheck","att",{project_id:"dst",entity_id:"t",entity_type:"ISSUE_ATTACHMENT"}])
 assert.deepEqual(calls[1].slice(0,3),["dvcheck","dst","t"])
 assert.equal(calls[1][3].access,"INTERNAL")
 assert.match(calls[1][3].comment_html,/&lt;name&gt;.*2026-02-03.*<p>A/)
 console.log("Cross-project copy: client payload, escaped author, date, text, access OK")
})
