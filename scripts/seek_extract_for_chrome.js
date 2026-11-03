const __has=()=>{const r=(window.__APOLLO_CLIENT__?.extract?.()||{}).ROOT_QUERY||{};const id=location.pathname.match(/\/job\/(\d+)/)?.[1];return Object.keys(r).some(k=>k.startsWith('jobDetails')&&k.includes('"'+id+'"'))&&/Posted /.test(document.body.innerText)};
for(let i=0;i<30&&!__has();i++)await new Promise(r=>setTimeout(r,500));
await new Promise(r=>setTimeout(r,800));
(() => {
const apollo=window.__APOLLO_CLIENT__?.extract?.()||window.SEEK_APOLLO_DATA||{};
const root=apollo.ROOT_QUERY||{};
const wantId=location.pathname.match(/\/job\/(\d+)/)?.[1]||new URL(location.href).searchParams.get('jobId');
const entry=root[Object.keys(root).find(k=>k.startsWith('jobDetails')&&k.includes('"'+wantId+'"'))]||root[Object.keys(root).find(k=>k.startsWith('jobDetails('))];
const job=entry?.job ? {...entry.job, insights:entry.insights} : null;
if(!job)return {error:'GraphQL jobDetails response unavailable',url:location.href};
const insights=(job.insights||[]).filter(x=>x.__typename==='ApplicantCount');
const insight=insights.length===1?insights[0]:null;
const text=document.body.innerText;
const visibleVolume=text.match(/(?:Low|Medium|High) application volume/i)?.[0]||null;
const id=location.pathname.match(/\/job\/(\d+)/)?.[1] || new URL(location.href).searchParams.get('jobId');
const publicJob=job;
const descriptionDoc=new DOMParser().parseFromString(publicJob?.['content2({"zone":"anz-1"})']||publicJob?.content||'', 'text/html');
return {schemaVersion:1,employer:publicJob?.advertiser?.['name({"locale":"en-AU"})']??null,location:publicJob?.location?.['label({"locale":"en-AU","type":"LONG"})']??null,salary:publicJob?.salary??null,listedAt:publicJob?.listedAt?.dateTimeUtc??null,expiresAt:publicJob?.expiresAt?.dateTimeUtc??null,status:publicJob?.status??null,active:publicJob?.isExpired===false&&publicJob?.status==='Active'?true:publicJob?.isExpired===true?false:null,workType:publicJob?.workTypes?.['label({"locale":"en-AU"})']??null,classifications:publicJob?.classifications?.map(x=>x['label({"languageCode":"en"})'])||[],descriptionText:descriptionDoc.body.textContent?.trim()||null,id:'seek-'+id,seekUrl:location.origin+'/job/'+id,title:publicJob?.title??null,
bootstrapJobId:publicJob?.id??null,bootstrapTitle:publicJob?.title??null,
postedAge:text.match(/Posted\s+([^\n]+)/)?.[1]||null,count:insight?.count??null,volumeLabel:insight?.['volumeLabel({"locale":"en-AU"})']??insight?.volumeLabel??null,visibleVolume,
checkedAt:new Date().toISOString(),evidence:insight||null,jobDataKeys:job?Object.keys(job):[],
valid:!!id&&String(publicJob?.id)===id&&Number.isInteger(insight?.count)&&insight.count>=0&&visibleVolume===(insight?.['volumeLabel({"locale":"en-AU"})']??insight?.volumeLabel),
source:'SEEK GraphQL jobDetails response → ApplicantCount insight'};})()