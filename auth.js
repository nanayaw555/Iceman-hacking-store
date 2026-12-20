const jwt = require('jsonwebtoken');
function requireAdmin(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  try {
    if (!process.env.JWT_SECRET) throw new Error('JWT_SECRET missing');
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    if (payload.role !== 'admin') throw new Error('Not admin');
    req.admin = payload; next();
  } catch { res.status(401).json({ error: 'Admin authentication required' }); }
}
module.exports = { requireAdmin };
