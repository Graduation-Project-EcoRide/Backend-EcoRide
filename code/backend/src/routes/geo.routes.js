const { route } = require('./registry');
const { validate, z, lng, lat, point } = require('../lib/validate');
const { requireUser } = require('../middleware/auth');
const c = require('../controllers/geo.controller');

const lang = z.enum(['ar', 'en']).default('ar');
const schemas = {
  search: z.object({ q: z.string().trim().min(2).max(200), lang }).strict(),
  // query strings are text: coerce to numbers first, then apply the Jordan rule
  reverse: z.object({ lng: z.coerce.number().pipe(lng), lat: z.coerce.number().pipe(lat), lang }).strict(),
  route: z.object({ points: z.array(point).min(2).max(7) }).strict(),
};

function register(router) {
  route(router, 'get', '/geo/search', requireUser, validate({ query: schemas.search }), c.search);
  route(router, 'get', '/geo/reverse', requireUser, validate({ query: schemas.reverse }), c.reverse);
  route(router, 'post', '/geo/route', requireUser, validate({ body: schemas.route }), c.route);
}

module.exports = { register };
