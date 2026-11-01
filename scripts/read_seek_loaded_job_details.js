() => {
const script=[...document.scripts].find(s=>s.textContent.includes('window.SEEK_REDUX_DATA = '))?.textContent||'';
const marker='window.SEEK_REDUX_DATA = ';
if(!script.includes(marker)) return {error:'Bootstrap JSON unavailable',url:location.href};
const start=script.indexOf(marker)+marker.length;
let depth=0,inString=false,escaped=false,end=-1;
for(let i=start;i<script.length;i++){const c=script[i];if(inString){if(escaped)escaped=false;else if(c==='\\')escaped=true;else if(c==='"')inString=false;}else if(c==='"')inString=true;else if(c==='{')depth++;else if(c==='}'&&--depth===0){end=i+1;break;}}
if(end<0)return {error:'Bootstrap JSON unavailable',url:location.href};
const job=JSON.parse(script.slice(start,end)).jobdetails?.result;
const insights=job?.insights?.filter(x=>x.__typename==='ApplicantCount')||[];
const insight=insights.length===1?insights[0]:null;
const text=document.body.innerText;
const visibleVolume=text.match(/(?:Low|Medium|High) application volume/i)?.[0]||null;
const id=location.pathname.match(/\/job\/(\d+)/)?.[1] || new URL(location.href).searchParams.get('jobId');
const publicJob=job?.job;
const descriptionDoc=new DOMParser().parseFromString(publicJob?.content||publicJob?.content2||'', 'text/html');
return {schemaVersion:1,employer:publicJob?.advertiser?.name??null,location:publicJob?.location?.label??null,salary:publicJob?.salary??null,listedAt:publicJob?.listedAt?.dateTimeUtc??null,expiresAt:publicJob?.expiresAt?.dateTimeUtc??null,status:publicJob?.status??null,active:publicJob?.isExpired===false&&publicJob?.status==='Active'?true:publicJob?.isExpired===true?false:null,workType:publicJob?.workTypes?.label??null,classifications:publicJob?.classifications?.map(x=>x.label)||[],descriptionText:descriptionDoc.body.textContent?.trim()||null,id:'seek-'+id,seekUrl:location.origin+'/job/'+id,title:publicJob?.title??null,
bootstrapJobId:job?.job?.id??null,bootstrapTitle:job?.job?.title??null,
postedAge:text.match(/Posted\s+([^\n]+)/)?.[1]||null,count:insight?.count??null,volumeLabel:insight?.volumeLabel??null,visibleVolume,
checkedAt:new Date().toISOString(),evidence:insight||null,jobDataKeys:job?Object.keys(job):[],
valid:!!id&&String(job?.job?.id)===id&&Number.isInteger(insight?.count)&&insight.count>=0&&visibleVolume===insight.volumeLabel,
source:'inline window.SEEK_REDUX_DATA assignment → jobdetails.result.insights'};}
