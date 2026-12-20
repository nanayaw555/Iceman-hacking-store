require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const { db } = require('./db');
const { requireAdmin } = require('./auth');

const app = express();
app.use(helmet());
app.use(cors({ origin: process.env.CORS_ORIGIN ? process.env.CORS_ORIGIN.split(',') : false }));
app.use(express.json({ limit: '1mb' }));
app.use(rateLimit({ windowMs: 15 * 60 * 1000, limit: 300 }));
const uploadDir = path.resolve(process.env.UPLOAD_DIR || './uploads');
fs.mkdirSync(uploadDir, { recursive: true });
const allowedExt = new Set(['.apk','.zip','.7z','.pdf','.txt','.py','.js','.html','.css','.json']);
const storage = multer.diskStorage({
  destination: (_req,_file,cb) => cb(null, uploadDir),
  filename: (_req,file,cb) => cb(null, `${Date.now()}-${Math.random().toString(16).slice(2)}${path.extname(file.originalname).toLowerCase()}`)
});
const upload = multer({ storage, limits: { fileSize: (Number(process.env.MAX_UPLOAD_MB)||100)*1024*1024 },
  fileFilter: (_req,file,cb) => allowedExt.has(path.extname(file.originalname).toLowerCase())
    ? cb(null,true) : cb(new Error('File type not allowed')) });

app.get('/', (_req,res)=>res.json({name:'ICEMAN EFOOTBALL STORE API',version:'1.0.0',status:'running'}));
app.get('/health', async (_req,res)=>{
  try { await db().query('SELECT 1'); res.json({ok:true,database:true}); }
  catch(e) { res.status(503).json({ok:false,database:false,error:'Database unavailable or not configured'}); }
});
app.get('/api/products', async (req,res)=>{
  try {
    const values=[]; let where='WHERE active = TRUE';
    if(req.query.category){ values.push(req.query.category); where += ` AND category = $${values.length}`; }
    if(req.query.search){ values.push(`%${req.query.search}%`); where += ` AND (name ILIKE $${values.length} OR description ILIKE $${values.length})`; }
    const q=await db().query(`SELECT id,name,description,category,price_ghs,delivery_type,image_url FROM products ${where} ORDER BY created_at DESC`,values);
    res.json(q.rows);
  } catch(e){ res.status(500).json({error:'Unable to load products'}); }
});
app.post('/api/admin/login', async (req,res)=>{
  const {email,password}=req.body||{};
  if(!email||!password||!process.env.ADMIN_EMAIL||!process.env.ADMIN_PASSWORD_HASH||!process.env.JWT_SECRET)
    return res.status(400).json({error:'Admin login is not configured'});
  const validEmail=email.toLowerCase()===process.env.ADMIN_EMAIL.toLowerCase();
  const validPass=await bcrypt.compare(password,process.env.ADMIN_PASSWORD_HASH);
  if(!validEmail||!validPass) return res.status(401).json({error:'Invalid credentials'});
  const token=jwt.sign({role:'admin',email},process.env.JWT_SECRET,{expiresIn:'4h'});
  res.json({token,expiresIn:14400});
});
app.post('/api/admin/products', requireAdmin, async (req,res)=>{
  const {name,description='',category,price_ghs,delivery_type='manual',delivery_url=null}=req.body||{};
  if(!name||!category||!Number.isFinite(Number(price_ghs))||Number(price_ghs)<0)
    return res.status(400).json({error:'Name, category and valid price are required'});
  try {
    const q=await db().query(`INSERT INTO products(name,description,category,price_ghs,delivery_type,delivery_url)
      VALUES($1,$2,$3,$4,$5,$6) RETURNING *`,[name,description,category,price_ghs,delivery_type,delivery_url]);
    res.status(201).json(q.rows[0]);
  } catch(e){res.status(500).json({error:'Could not create product'});}
});
app.patch('/api/admin/products/:id', requireAdmin, async (req,res)=>{
  const {name,description,category,price_ghs,active}=req.body||{};
  try {
    const q=await db().query(`UPDATE products SET name=COALESCE($1,name),description=COALESCE($2,description),
      category=COALESCE($3,category),price_ghs=COALESCE($4,price_ghs),active=COALESCE($5,active)
      WHERE id=$6 RETURNING *`,[name,description,category,price_ghs,active,req.params.id]);
    if(!q.rowCount)return res.status(404).json({error:'Product not found'});
    res.json(q.rows[0]);
  } catch(e){res.status(500).json({error:'Could not update product'});}
});
app.post('/api/admin/products/:id/file', requireAdmin, upload.single('file'), async (req,res)=>{
  if(!req.file)return res.status(400).json({error:'Choose a supported file'});
  try {
    const q=await db().query('UPDATE products SET storage_key=$1 WHERE id=$2 RETURNING id,name,storage_key',
      [req.file.filename,req.params.id]);
    if(!q.rowCount){fs.unlinkSync(path.join(uploadDir,req.file.filename));return res.status(404).json({error:'Product not found'});}
    res.json(q.rows[0]);
  } catch(e){res.status(500).json({error:'Upload saved but product update failed'});}
});
app.get('/api/admin/orders', requireAdmin, async (_req,res)=>{
  try { const q=await db().query(`SELECT o.*,p.name AS product_name FROM orders o JOIN products p ON p.id=o.product_id ORDER BY o.created_at DESC LIMIT 500`);res.json(q.rows); }
  catch(e){res.status(500).json({error:'Could not load orders'});}
});
app.post('/api/orders', async (req,res)=>{
  const {customer_email,product_id}=req.body||{};
  if(!customer_email||!/^\\S+@\\S+\\.\\S+$/.test(customer_email)||!product_id)
    return res.status(400).json({error:'Valid email and product are required'});
  try {
    const p=await db().query('SELECT id,price_ghs FROM products WHERE id=$1 AND active=TRUE',[product_id]);
    if(!p.rowCount)return res.status(404).json({error:'Product not available'});
    const o=await db().query(`INSERT INTO orders(customer_email,product_id,amount_ghs)
      VALUES($1,$2,$3) RETURNING id,amount_ghs,payment_status`,[customer_email,product_id,p.rows[0].price_ghs]);
    res.status(201).json({...o.rows[0],payment_number:'+233550381372',message:'Order created. Payment is pending verification.'});
  } catch(e){res.status(500).json({error:'Could not create order'});}
});

// Payment provider callbacks must be authenticated and verified with the provider's official API.
// Never release a download based only on a client-submitted screenshot or reference number.
app.use((err,_req,res,_next)=>res.status(400).json({error:err.message||'Request error'}));
const port=process.env.PORT||3000;
app.listen(port,()=>console.log(`ICEMAN API listening on ${port}`));
