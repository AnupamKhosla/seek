import 'dart:convert';

import '../domain/job_posting.dart';

String buildSeekRefreshBookmarklet(Iterable<JobPosting> jobs) {
  final ids = jobs
      .map((job) => job.id.replaceFirst(RegExp(r'^seek-'), ''))
      .where((id) => RegExp(r'^\d+$').hasMatch(id))
      .toSet()
      .toList(growable: false);
  final jsonIds = jsonEncode(ids);

  final bookmarklet =
      r'''javascript:(async()=>{const ids=__IDS__,items=[],wait=t=>new Promise(r=>setTimeout(r,t));for(let i=0;i<ids.length;i++){const id=ids[i];try{const response=await fetch('/job/'+encodeURIComponent(id),{credentials:'include',cache:'no-store'});const html=await response.text();const decoded=html.replace(/\\"/g,'"');const start=decoded.indexOf('"__typename":"ApplicantCount"');const fragment=start<0?'':decoded.slice(start,start+500);const countMatch=fragment.match(/"count"\s*:\s*(\d+)/);const volumeMatch=fragment.match(/"volumeLabel"\s*:\s*"([^"]+)"/);const page=new DOMParser().parseFromString(html,'text/html');const text=(page.body?.textContent||'').replace(/\s+/g,' ');const title=page.querySelector('h1')?.textContent?.trim()||'';const ageMatch=text.match(/\bPosted\s+((?:\d+\s*)?(?:m|min|mins|minute|minutes|h|hr|hrs|hour|hours|d|day|days|w|wk|wks|week|weeks)\s+ago|just posted)\b/i);let postedAge=ageMatch?ageMatch[1].replace(/\s+/g,' ').trim():null;if(postedAge){const m=postedAge.match(/(\d+)\s*(m|min|mins|minute|minutes|h|hr|hrs|hour|hours|d|day|days|w|wk|wks|week|weeks)/i);if(m){const n=Number(m[1]),u=m[2].toLowerCase();let unit=(u==='m'||u.startsWith('min'))?(n===1?'minute':'minutes'):(u==='h'||u==='hr'||u==='hrs'||u.startsWith('hour'))?(n===1?'hour':'hours'):(u==='d'||u.startsWith('day'))?(n===1?'day':'days'):(n===1?'week':'weeks');postedAge=n+' '+unit+' ago';}}const closed=/no longer advertised|job has expired|no longer accepting applications/i.test(text);const active=response.ok&&title.length>0?!closed:null;items.push({id:'seek-'+id,title,postedAge,count:countMatch?Number(countMatch[1]):null,volumeLabel:volumeMatch?volumeMatch[1]:null,active,checkedAt:new Date().toISOString(),error:active===null?'SEEK detail page unavailable':null});}catch(error){items.push({id:'seek-'+id,count:null,volumeLabel:null,active:null,checkedAt:new Date().toISOString(),error:String(error)});}await wait(250);}const payload={schemaVersion:1,source:'SEEK page refresh bookmarklet',checkedAt:new Date().toISOString(),items};const json=JSON.stringify(payload);try{await navigator.clipboard.writeText(json);alert('Refreshed '+items.filter(x=>x.count!==null).length+' of '+items.length+' applicant counts. Return to Opportunity Radar and paste the snapshot.');}catch(error){prompt('Copy this refresh JSON and paste it into Opportunity Radar:',json);}})()''';
  return bookmarklet.replaceFirst('__IDS__', jsonIds);
}
