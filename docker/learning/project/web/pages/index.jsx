import { useEffect, useState } from 'react';

export default function Desk() {
  const [data, setData] = useState(null);
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  async function load(add = false) {
    setBusy(true);
    setError('');
    try {
      if (add) {
        const write = await fetch('/api/tickets', { method: 'POST' });
        if (write.status !== 201) throw new Error();
      }
      const result = await fetch('/api/tickets', { cache: 'no-store' });
      if (!result.ok) throw new Error();
      setData(await result.json());
    } catch {
      setError('API အခြေအနေကို စစ်ပါ။ ထပ်မထည့်ခင် အရေအတွက်ကို ပြန်ကြည့်ပါ။');
    } finally {
      setBusy(false);
    }
  }
  useEffect(() => { load(); }, []);
  return <main style={{margin:'10vh auto',maxWidth:560,padding:24,fontFamily:'system-ui',color:'#18324a'}}>
    <p>DOCKER LAB / HELPDESK</p>
    <h1>လက်ခံထားတဲ့ Ticket အရေအတွက်</h1>
    <strong style={{fontSize:52}}>{data?.tickets ?? '…'}</strong>
    <p>PostgreSQL · Tickets &nbsp; / &nbsp; Redis · Views {data?.views ?? '…'}</p>
    <button disabled={busy} onClick={() => load(true)}>စမ်းသပ် Ticket ထည့်မယ်</button>{' '}
    <button disabled={busy} onClick={() => load()}>ပြန်ကြည့်မယ်</button>
    <p role="status">{error || (data && ('API ' + data.instance + ' · ' + data.release))}</p>
  </main>;
}
