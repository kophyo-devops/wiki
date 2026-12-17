import express from 'express';
import client from 'prom-client';
const app = express();
const registry = new client.Registry();
client.collectDefaultMetrics({register:registry});
const count = new client.Counter({name:'http_requests_total',help:'Completed HTTP requests',labelNames:['method','route','status'],registers:[registry]});
const duration = new client.Histogram({name:'http_request_duration_seconds',help:'Request duration in seconds',labelNames:['method','route','status'],buckets:[.005,.01,.025,.05,.1,.25,.5,1,2.5,5,10],registers:[registry]});
app.use((req,res,next)=>{
  if(req.path==='/metrics') return next();
  const end=duration.startTimer();
  res.on('finish',()=>{
    const labels={method:req.method,route:typeof req.route?.path==='string'?req.route.path:'unmatched',status:String(res.statusCode)};
    count.inc(labels); end(labels);
  });
  next();
});
app.get('/api/users',(_,res)=>res.json([{id:1}]));
app.get('/api/error',(_,res)=>res.status(500).json({error:'lab test'}));
app.get('/health',(_,res)=>res.json({status:'ok'}));
app.get('/metrics',async(_,res)=>{res.set('Content-Type',registry.contentType);res.end(await registry.metrics());});
app.listen(4000,'0.0.0.0');
