// middleware/errorHandler.js
// ─────────────────────────────────────────────
// Global error handler — catches all unhandled errors
// ─────────────────────────────────────────────
function errorHandler(err, req, res, next) {
  const status = err.status || 500;
  const message = err.message || 'Internal server error';

  // Log in development
  if (process.env.NODE_ENV === 'development') {
    console.error(`[${req.method}] ${req.path} →`, err.message);
  }

  res.status(status).json({
    error: message,
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
}

module.exports = errorHandler;
