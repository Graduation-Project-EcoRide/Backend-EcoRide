// IP rate limits (NFR03, F21). Each limiter has its own in-memory store, so tests that build a new app start from zero.
//   otp:   OTP-sending requests per IP   (default 10 per 15 minutes)
//   login: login attempts per IP         (default 20 per 15 minutes)
const { rateLimit } = require('express-rate-limit');
const { AppError } = require('../lib/errors');

const DEFAULT_LIMITS = Object.freeze({ otp: 10, login: 20, windowMs: 15 * 60 * 1000 });

function limiter(name, limit, windowMs) {
  return rateLimit({
    windowMs,
    limit,
    standardHeaders: 'draft-8',
    legacyHeaders: false,
    identifier: name,
    handler: (req, res, next) => next(new AppError('RATE_LIMITED', 'Too many requests. Try again later.')),
  });
}

function makeLimiters(limits = {}) {
  const l = { ...DEFAULT_LIMITS, ...limits };
  return { otp: limiter('otp', l.otp, l.windowMs), login: limiter('login', l.login, l.windowMs) };
}

module.exports = { makeLimiters, DEFAULT_LIMITS };
