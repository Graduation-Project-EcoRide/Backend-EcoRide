const service = require('../services/geoService');
const { ok } = require('../lib/respond');

const search = async (req, res) => ok(res, await service.search(req.deps, req.valid.query));
const reverse = async (req, res) => ok(res, await service.reverse(req.deps, req.valid.query));
const route = async (req, res) => ok(res, await service.route(req.deps, req.valid.body));

module.exports = { search, reverse, route };
