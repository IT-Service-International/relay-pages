import {domain,asn,subnet,dnsSummary} from './core.mjs';
const kind=document.body.dataset.tool, form=document.querySelector('form');
const status=document.querySelector('#status'), result=document.querySelector('#result');
let report='';
async function json(url, headers = {}) {
  const controller=new AbortController(), timer=setTimeout(()=>controller.abort(),15000);
  try {
    const response=await fetch(url,{headers,signal:controller.signal,credentials:'omit',referrerPolicy:'no-referrer',cache:'no-store'});
    if(!response.ok) throw new Error(response.status===429?'Provider rate limit reached. Try again later.':`Provider returned HTTP ${response.status}.`);
    const d=await response.json();
    if(d.error || d.errorCode || d.status==='error') throw new Error('Provider could not complete this lookup. Try again later.');
    return d;
  } catch(e) {
    if(e.name==='AbortError') throw new Error('Request timed out after 15 seconds. Try again later.');
    if(e instanceof TypeError) throw new Error('Request unavailable: connection, provider or browser CORS restrictions. No result was obtained.');
    throw e;
  } finally {clearTimeout(timer);}
}
function show(fields,raw) {
  const target=document.querySelector('#fields'); target.replaceChildren();
  fields={'Checked at':new Date().toISOString(),...fields};
  for(const [key,value] of Object.entries(fields)) {
    const dt=document.createElement('dt'),dd=document.createElement('dd');
    dt.textContent=key;dd.textContent=value??'Not provided';target.append(dt,dd);
  }
  const rawText=JSON.stringify(raw,null,2);
  document.querySelector('#raw').textContent=rawText;
  report='n0hup // RELAY — '+document.querySelector('h1').textContent+'\n\n'+Object.entries(fields).map(([k,v])=>`${k}: ${v??'Not provided'}`).join('\n')+'\n\nLimitations: '+document.querySelector('#privacy').textContent+'\n\n'+rawText;
  result.hidden=false;
}
async function rtc() {
  if(!window.RTCPeerConnection) throw new Error('WebRTC is not supported or is disabled in this browser.');
  const pc=new RTCPeerConnection({iceServers:[{urls:'stun:stun.l.google.com:19302'}]}), candidates=[],errors=[];
  let timer, finish;
  const done=new Promise(resolve=>{finish=resolve;timer=setTimeout(()=>resolve('Time limit reached; results may be incomplete.'),8000);});
  pc.onicecandidate=event=>{
    if(event.candidate) {const c=event.candidate;candidates.push({type:c.type,address:c.address,protocol:c.protocol,port:c.port,candidate:c.candidate});}
    else finish('ICE gathering completed.');
  };
  pc.onicecandidateerror=e=>errors.push({code:e.errorCode,text:e.errorText});
  const close=()=>pc.close(); window.addEventListener('pagehide',close,{once:true});
  try {
    pc.createDataChannel('diagnostics');
    const setup=(async()=>{await pc.setLocalDescription(await pc.createOffer());return await done;})();
    const outcome=await Promise.race([setup,done]);
    return {fields:{'Gathering':outcome,'Candidate count':candidates.length,'Visible candidates':candidates.length?candidates.map(c=>`${c.type||'unknown'} / ${c.protocol||'unknown'} / ${c.address||c.candidate}`).join('\n'):'None exposed. This does not prove the absence of leaks.','STUN errors':errors.length,'Interpretation':'host = local or mDNS; srflx = STUN-observed public address. A visible address is not automatically a leak.'},raw:{candidates,errors}};
  } finally {clearTimeout(timer);pc.close();window.removeEventListener('pagehide',close);}
}
if(form) {
  form.addEventListener('submit',async event=>{
    event.preventDefault();const button=form.querySelector('button');if(button.disabled)return;
    button.disabled=true;result.hidden=true;report='';status.classList.remove('error');status.textContent='Running…';
    const fallback=document.querySelector('#fallback');fallback.hidden=true;fallback.replaceChildren();
    try {
      const input=new FormData(form).get('query')||'';
      if(kind==='subnet') {const d=subnet(input);show(d,d);}
      if(kind==='geoip') {
        const d=await json('https://ipinfo.io/json');
        if(!d.ip)throw new Error('Provider did not return an IP address.');
        show({'Public IP':d.ip,'Protocol':d.ip.includes(':')?'IPv6':'IPv4','City (approximate)':d.city,'Region':d.region,'Country':d.country,'Network / ASN':d.org,'Timezone':d.timezone,'Coordinates (approximate)':d.loc,'Source':'IPinfo — unauthenticated endpoint, subject to limits'},d);
      }
      if(kind==='dns') {
        const name=domain(input,true),data=new FormData(form),type=data.get('type'),resolver=data.get('resolver');
        let d,label;
        if(resolver==='relay'||resolver==='yandex') {
          d=await json('https://bbs.n0hup.nl/api/dns?'+new URLSearchParams({name,type,resolver}));
          label=resolver==='relay'?'RELAY server resolver':'Yandex Basic — queried from RELAY';
        } else {
          const cloudflare=resolver==='cloudflare';
          const url=cloudflare?'https://cloudflare-dns.com/dns-query?':'https://dns.google/resolve?';
          const params=cloudflare?{name,type}:{name,type,edns_client_subnet:'0.0.0.0/0'};
          d=await json(url+new URLSearchParams(params),cloudflare?{Accept:'application/dns-json'}:{});
          label=cloudflare?'Cloudflare (DoH from browser)':'Google Public DNS (DoH from browser)';
        }
        const context=d.vantage?{'Query location':d.vantage,'Resolver query time (ms)':d.elapsed_ms,'Transport':d.transport}:{};
        show({'Query':name,'Type':type,'Resolver':label,...context,...dnsSummary(d)},d);
      }
      if(kind==='asn') {
        const resource=asn(input),d=await json('https://stat.ripe.net/data/as-overview/data.json?resource='+resource);
        if(!d.data||!d.data.resource)throw new Error('RIPEstat returned no ASN overview.');
        show({'ASN':d.data.resource,'Holder':d.data.holder,'Announced (RIS visibility)':d.data.announced?'Yes':'No','Registry block':d.data.block?.resource,'Source':'RIPEstat / RIPE NCC'},d);
      }
      if(kind==='rdap') {
        const name=domain(input),url='https://rdap.org/domain/'+encodeURIComponent(name);
        const a=document.createElement('a');a.href=url;a.target='_blank';a.rel='noopener noreferrer';a.textContent='Open this query directly at RDAP.org';fallback.append(a);fallback.hidden=false;
        const d=await json(url);
        if(d.objectClassName!=='domain')throw new Error('Registry returned no domain record.');
        show({'Domain':d.ldhName||name,'Handle':d.handle,'Status':d.status?.join('\n'),'Nameservers':d.nameservers?.map(x=>x.ldhName).join('\n'),'Events':d.events?.map(x=>`${x.eventAction}: ${x.eventDate}`).join('\n'),'Source':'RDAP.org / authoritative registry'},d);
      }
      if(kind==='webrtc') {const d=await rtc();show(d.fields,d.raw);}
      status.textContent='Finished. Read the result and limitations below.';
    } catch(e) {status.classList.add('error');status.textContent=e.message||'The diagnostic could not be completed.';}
    finally {button.disabled=false;}
  });
  document.querySelector('#copy').addEventListener('click',async()=>{
    try{await navigator.clipboard.writeText(report);status.textContent='Report copied.';}
    catch{status.textContent='Clipboard unavailable. Select and copy the result manually.';}
  });
}
