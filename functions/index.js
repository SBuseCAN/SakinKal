const {onRequest} = require('firebase-functions/v2/https');
const logger = require('firebase-functions/logger');
const admin = require('firebase-admin');

admin.initializeApp();

exports.emergencyPush = onRequest(async (req, res) => {
  if (req.method !== 'POST') {
    res.status(405).json({ok: false, error: 'method_not_allowed'});
    return;
  }

  const payload = req.body || {};
  const trustedContact = payload.trustedContact || 'Acil kisi tanimli degil';
  const trustedContactToken = payload.trustedContactToken;
  const requesterToken = payload.requesterToken;
  const checkinId = payload.checkinId;

  const targetToken = trustedContactToken || requesterToken;
  if (!targetToken) {
    res.status(400).json({ok: false, error: 'missing_target_token'});
    return;
  }

  const message = {
    token: targetToken,
    notification: {
      title: 'Sakin Kal - Acil Uyari',
      body: `Cevapsiz check-in algilandi. Acil kisi: ${trustedContact}`,
    },
    data: {
      type: 'MISSED_CHECKIN',
      checkinId: String(checkinId || ''),
    },
  };

  try {
    const id = await admin.messaging().send(message);
    logger.info('Emergency push sent', {messageId: id});
    res.status(200).json({ok: true, messageId: id});
  } catch (error) {
    logger.error('Emergency push failed', error);
    res.status(500).json({ok: false, error: 'send_failed'});
  }
});
