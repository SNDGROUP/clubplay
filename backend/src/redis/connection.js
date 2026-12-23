const Redis = require('ioredis');

const redis = new Redis({
  host: process.env.REDIS_HOST || 'localhost',
  port: process.env.REDIS_PORT || 6379,
  maxRetriesPerRequest: 3,
});

redis.on('connect', () => console.log('Conectado ao Redis'));
redis.on('error', (err) => console.error('Erro Redis:', err));

module.exports = redis;
