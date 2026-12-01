import test from 'node:test';
import assert from 'node:assert/strict';
import {subnet,domain,asn,dnsSummary} from '../tools/core.mjs';
test('IPv4 boundaries, unsigned range and /31-/32 semantics',()=>{
  let s=subnet('192.0.2.10/24');assert.equal(s.Network,'192.0.2.0/24');assert.equal(s.Broadcast,'192.0.2.255');assert.equal(s['Usable addresses'],254);
  s=subnet('255.255.255.255/0');assert.equal(s.Network,'0.0.0.0/0');assert.equal(s['Total addresses'],4294967296);assert.equal(s['Netmask'],'0.0.0.0');
  s=subnet('192.0.2.11/31');assert.equal(s['Usable range'],'192.0.2.10 – 192.0.2.11');assert.equal(s['Usable addresses'],2);assert.equal(s.Broadcast,'Not applicable');
  s=subnet('255.255.255.255/32');assert.equal(s['Usable addresses'],1);assert.equal(s.Netmask,'255.255.255.255');
  for(const bad of ['256.0.0.1/24','1.2.3.4/33','1.2.3.4/-1','01.2.3.4/24','1.2.3/24','::1/128','1.2.3.4/'])assert.throws(()=>subnet(bad));
});
test('Subnet calculations agree with independent BigInt arithmetic',()=>{
  for(let prefix=0;prefix<=32;prefix++) for(const n of [0,1,2147483648,3232235777,4294967295]) {
    const addr=[24,16,8,0].map(s=>Math.floor(n/2**s)%256).join('.');
    const d=subnet(addr+'/'+prefix),mask=((1n<<32n)-1n)^((1n<<BigInt(32-prefix))-1n),expected=BigInt(n)&mask;
    const actual=d.Network.split('/')[0].split('.').reduce((v,x)=>v*256n+BigInt(x),0n);
    assert.equal(actual,expected);assert.equal(d['Total addresses'],2**(32-prefix));
  }
});
test('Domain normalization rejects paths, credentials and malformed names',()=>{
  assert.equal(domain(' EXAMPLE.COM. '),'example.com');assert.equal(domain('_dmarc.example.com',true),'_dmarc.example.com');assert.throws(()=>domain('_dmarc.example.com'));assert.equal(domain('bücher.de'),'xn--bcher-kva.de');
  for(const x of ['https://example.com','x.com/a','a@b.com','a..com','-a.com','a.com:443','127.0.0.1','a.com?x','a'.repeat(64)+'.com'])assert.throws(()=>domain(x));
});
test('ASN validation and DNS negative responses',()=>{
  assert.equal(asn('as3333'),'AS3333');assert.equal(asn('4294967295'),'AS4294967295');
  for(const x of ['AS0','-1','4294967296','3.5','AS<script>'])assert.throws(()=>asn(x));
  assert.equal(dnsSummary({Status:3})['DNS status'],'NXDOMAIN');
});
