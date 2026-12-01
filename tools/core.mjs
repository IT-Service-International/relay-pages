export function domain(value, dns = false) {
  const input = value.trim().replace(/\.$/, '');
  if (!input || /[\s/:?#@\\%]/.test(input)) throw new Error('Enter a domain name without a URL, path or port.');
  let name;
  try { name = new URL('https://' + input).hostname; } catch { throw new Error('Invalid domain name.'); }
  if (name.length > 253 || !name.includes('.') || !name.split('.').every(x => (dns ? /^[a-z0-9_](?:[a-z0-9_-]{0,61}[a-z0-9_])?$/i : /^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/i).test(x)) || /^[\d.]+$/.test(name)) throw new Error('Enter a valid domain name, for example example.com.');
  return name;
}
export function asn(value) {
  const n = value.trim().replace(/^AS/i, '');
  if (!/^\d+$/.test(n) || Number(n) < 1 || Number(n) > 4294967295) throw new Error('Enter an ASN from 1 to 4294967295, optionally prefixed with AS.');
  return 'AS' + Number(n);
}
const ip = n => [24,16,8,0].map(s => Math.floor(n / 2 ** s) % 256).join('.');
export function subnet(value) {
  const m = value.trim().match(/^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})\/(\d{1,2})$/);
  if (!m || m.slice(1,5).some(x => Number(x)>255 || (x.length>1 && x[0]==='0')) || Number(m[5])>32) throw new Error('Use IPv4/CIDR, for example 192.0.2.10/24. Octets: 0–255; prefix: 0–32; no leading zeros.');
  const prefix=Number(m[5]), address=m.slice(1,5).reduce((n,x)=>n*256+Number(x),0);
  const total=2**(32-prefix), network=Math.floor(address/total)*total, last=network+total-1;
  return {'Network':ip(network)+'/'+prefix,'Netmask':ip(2**32-total),'Wildcard mask':ip(total-1),'Address range':ip(network)+' – '+ip(last),'Broadcast':prefix<31?ip(last):'Not applicable','Usable range':ip(network+(prefix<31?1:0))+' – '+ip(last-(prefix<31?1:0)),'Total addresses':total,'Usable addresses':prefix<31?total-2:total,'Semantics':prefix===31?'Point-to-point link':prefix===32?'Single host':'Conventional IPv4 subnet'};
}
export function dnsSummary(d) {
  const codes={0:'NOERROR',1:'FORMERR',2:'SERVFAIL',3:'NXDOMAIN',4:'NOTIMP',5:'REFUSED'};
  const types={1:'A',2:'NS',5:'CNAME',6:'SOA',12:'PTR',15:'MX',16:'TXT',28:'AAAA',257:'CAA'};
  if (!Number.isInteger(d.Status)) throw new Error('DNS provider returned an unexpected response.');
  return {'DNS status':codes[d.Status] || String(d.Status),'DNSSEC authenticated data':d.AD?'Yes (resolver reported)':'No (not a security verdict)','Answers':d.Answer?.length?d.Answer.map(a=>`${a.name} ${a.TTL}s ${types[a.type]||a.type} ${a.data}`).join('\n'):'No answer records. Check DNS status and authority records in the raw result.'};
}
