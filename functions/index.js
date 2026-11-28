const {
  onDocumentCreated,
  onDocumentUpdated,
  onDocumentWritten,
} = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const {
  getFirestore,
  FieldValue,
  FieldPath,
} = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { priceOrder } = require('./order_pricing');

initializeApp();

// Commandes en cours (pending / preparing) autorisées par client et par
// magasin : empêche un compte de bloquer tous les créneaux d'un magasin.
const MAX_OPEN_ORDERS_PER_CLIENT = 3;

/**
 * Vérifie une commande qui vient d'être créée : prix recalculés depuis les
 * produits (le client ne fixe jamais un prix) et limite de commandes en
 * cours. Renvoie la commande corrigée, ou null si elle a été annulée.
 */
async function verifyNewOrder(db, ref, order) {
  const cancel = async (reason) => {
    console.log(`Commande ${ref.id} annulée : ${reason}`);
    await ref.update({
      status: 'cancelled',
      cancelledAt: FieldValue.serverTimestamp(),
      cancelReason: reason,
    });
    return null;
  };

  const open = await db.collection('orders')
    .where('clientId', '==', order.clientId)
    .get();
  const openHere = open.docs.filter((d) => {
    const o = d.data();
    return o.shopId === order.shopId && ['pending', 'preparing'].includes(o.status);
  }).length;
  if (openHere > MAX_OPEN_ORDERS_PER_CLIENT) {
    return cancel(`plus de ${MAX_OPEN_ORDERS_PER_CLIENT} commandes en cours`);
  }

  const ids = [...new Set((order.items || []).map((i) => i && i.productId)
    .filter((id) => typeof id === 'string' && id.length > 0))];
  const snaps = ids.length
    ? await db.getAll(...ids.map((id) => db.collection('products').doc(id)))
    : [];
  const products = new Map(snaps.filter((s) => s.exists).map((s) => [s.id, s.data()]));

  const priced = priceOrder(order, products);
  if (priced.error) return cancel(priced.error);

  const changed = priced.total !== order.totalEstimated;
  if (changed) {
    console.log(`Commande ${ref.id} : total client ${order.totalEstimated} → ${priced.total}`);
  }
  await ref.update({
    items: priced.items,
    totalEstimated: priced.total,
    priceVerified: true,
    ...(changed ? { clientTotal: order.totalEstimated } : {}),
  });
  return { ...order, items: priced.items, totalEstimated: priced.total };
}

// Nom affiché dans les notifications de campagne sans titre.
const APP_NAME = 'Click & Collect';

/**
 * Notifie le commerçant via FCM dès qu'une nouvelle commande est créée.
 * Se déclenche sur : orders/{orderId} (create)
 */
exports.notifyMerchantNewOrder = onDocumentCreated(
  { document: 'orders/{orderId}', region: 'europe-west1' },
  async (event) => {
    let order = event.data.data();
    if (!order) return;

    const shopId = order.shopId;
    const customerName = order.customerName || 'Un client';

    try {
      // 0. Prix recalculés côté serveur avant de prévenir le commerçant.
      order = await verifyNewOrder(getFirestore(), event.data.ref, order);
      if (!order) return;

      // 1. Trouver le propriétaire du magasin
      const shopSnap = await getFirestore().collection('shops').doc(shopId).get();
      if (!shopSnap.exists) {
        console.log(`Shop ${shopId} introuvable`);
        return;
      }
      const ownerId = shopSnap.data().ownerId;
      if (!ownerId) {
        console.log(`Pas de ownerId pour le shop ${shopId}`);
        return;
      }

      // 2. Récupérer les tokens FCM du commerçant
      const userSnap = await getFirestore().collection('users').doc(ownerId).get();
      if (!userSnap.exists) {
        console.log(`User ${ownerId} introuvable`);
        return;
      }
      const fcmTokens = userSnap.data().fcmTokens || [];
      if (fcmTokens.length === 0) {
        console.log(`Aucun token FCM pour le commerçant ${ownerId}`);
        return;
      }

      // 3. Construire le message
      const items = order.items || [];
      const totalQty = items.reduce((sum, item) => sum + (item.qty || 0), 0);
      const totalStr = typeof order.totalEstimated === 'number'
        ? order.totalEstimated.toFixed(2)
        : '?';

      // Message DATA-ONLY : sur le web, un bloc `notification` déclencherait
      // un affichage automatique du navigateur EN PLUS de celui du service
      // worker → notification en double. Le titre et le corps passent donc
      // par `data`, et c'est firebase-messaging-sw.js qui affiche.
      const multicastMessage = {
        webpush: { headers: { Urgency: 'high' } },
        data: {
          type: 'new_order',
          orderId: event.params.orderId,
          shopId: shopId,
          title: '🛒 Nouvelle commande !',
          body: `${customerName} · ${totalQty} article${totalQty > 1 ? 's' : ''} · ${totalStr} €`,
        },
        tokens: fcmTokens,
      };

      // 4. Envoyer
      const response = await getMessaging().sendEachForMulticast(multicastMessage);
      console.log(
        `FCM envoyé : ${response.successCount} succès, ${response.failureCount} échecs`
      );

      // 5. Nettoyer les tokens invalides
      const invalidTokens = [];
      response.responses.forEach((resp, idx) => {
        if (
          !resp.success &&
          (resp.error?.code === 'messaging/invalid-registration-token' ||
            resp.error?.code === 'messaging/registration-token-not-registered')
        ) {
          invalidTokens.push(fcmTokens[idx]);
        }
      });

      if (invalidTokens.length > 0) {
        const cleanedTokens = fcmTokens.filter((t) => !invalidTokens.includes(t));
        await getFirestore()
          .collection('users')
          .doc(ownerId)
          .update({ fcmTokens: cleanedTokens });
        console.log(`${invalidTokens.length} token(s) invalide(s) supprimé(s)`);
      }
    } catch (err) {
      console.error('Erreur envoi FCM :', err);
    }
  }
);

/**
 * Notifie le CLIENT via FCM dès que sa commande passe au statut « ready ».
 * Le clic sur la notification ouvre le récap de la commande (/order/{id}).
 * Se déclenche sur : orders/{orderId} (update)
 */
exports.notifyClientOrderReady = onDocumentUpdated(
  { document: 'orders/{orderId}', region: 'europe-west1' },
  async (event) => {
    const before = event.data.before.data();
    const after = event.data.after.data();
    if (!before || !after) return;

    // Uniquement à la transition vers « ready »
    if (before.status === 'ready' || after.status !== 'ready') return;

    const clientId = after.clientId;
    if (!clientId) return;

    try {
      const userSnap = await getFirestore().collection('users').doc(clientId).get();
      if (!userSnap.exists) {
        console.log(`Client ${clientId} introuvable`);
        return;
      }
      const fcmTokens = userSnap.data().fcmTokens || [];
      if (fcmTokens.length === 0) {
        console.log(`Aucun token FCM pour le client ${clientId}`);
        return;
      }

      const orderId = event.params.orderId;
      const shopName = after.shopName || 'votre magasin';
      const code = after.pickupCode ? ` · Code ${after.pickupCode}` : '';

      // Data-only : évite le doublon (affichage navigateur + service worker).
      // Le clic est géré par `notificationclick` dans firebase-messaging-sw.js.
      const multicastMessage = {
        webpush: { headers: { Urgency: 'high' } },
        data: {
          type: 'order_ready',
          orderId: orderId,
          shopId: after.shopId || '',
          title: '✅ Votre commande est prête !',
          body: `${shopName} a préparé votre commande${code}. Touchez pour voir le récap.`,
        },
        tokens: fcmTokens,
      };

      const response = await getMessaging().sendEachForMulticast(multicastMessage);
      console.log(
        `FCM client prête : ${response.successCount} succès, ${response.failureCount} échecs`
      );

      // Nettoyage des tokens invalides
      const invalidTokens = [];
      response.responses.forEach((resp, idx) => {
        if (
          !resp.success &&
          (resp.error?.code === 'messaging/invalid-registration-token' ||
            resp.error?.code === 'messaging/registration-token-not-registered')
        ) {
          invalidTokens.push(fcmTokens[idx]);
        }
      });
      if (invalidTokens.length > 0) {
        const cleanedTokens = fcmTokens.filter((t) => !invalidTokens.includes(t));
        await getFirestore()
          .collection('users')
          .doc(clientId)
          .update({ fcmTokens: cleanedTokens });
        console.log(`${invalidTokens.length} token(s) client invalide(s) supprimé(s)`);
      }
    } catch (err) {
      console.error('Erreur envoi FCM client :', err);
    }
  }
);

/**
 * Envoie une campagne de notification à TOUS les clients inscrits.
 * Se déclenche sur : campaigns/{campaignId} (create), document créé par le
 * compte maître depuis l'écran Campagne. Les règles Firestore garantissent
 * que seul un admin peut créer ce document ; on revérifie ici par sécurité.
 */
exports.sendCampaign = onDocumentCreated(
  { document: 'campaigns/{campaignId}', region: 'europe-west1' },
  async (event) => {
    const camp = event.data.data();
    if (!camp) return;
    const ref = event.data.ref;

    try {
      // Défense en profondeur : le créateur doit être admin.
      const creatorSnap = await getFirestore()
        .collection('users')
        .doc(camp.createdBy || '_')
        .get();
      const creatorRole = creatorSnap.exists ? creatorSnap.data().role : null;
      if (!['admin', 'superadmin'].includes(creatorRole)) {
        console.log(
          `Campagne ${event.params.campaignId} refusée : créateur non admin (role=${creatorRole})`
        );
        await ref.update({ status: 'rejected' });
        return;
      }

      // Récolter les tokens de tous les utilisateurs (dédupliqués).
      const usersSnap = await getFirestore().collection('users').get();
      const tokenSet = new Set();
      usersSnap.forEach((d) => {
        (d.data().fcmTokens || []).forEach((t) => tokenSet.add(t));
      });
      const allTokens = [...tokenSet];

      if (allTokens.length === 0) {
        console.log('Campagne : aucun token client');
        await ref.update({ status: 'sent', sentCount: 0, failureCount: 0 });
        return;
      }

      // Envoi par lots de 500 (limite FCM multicast).
      let successCount = 0;
      let failureCount = 0;
      const invalidTokens = new Set();

      for (let i = 0; i < allTokens.length; i += 500) {
        const batch = allTokens.slice(i, i + 500);
        // Data-only : évite le doublon (affichage navigateur + service worker).
        const message = {
          webpush: { headers: { Urgency: 'high' } },
          data: {
            type: 'campaign',
            campaignId: event.params.campaignId,
            title: camp.title || APP_NAME,
            body: camp.body || '',
            ...(camp.imageUrl ? { imageUrl: camp.imageUrl } : {}),
          },
          tokens: batch,
        };

        const response = await getMessaging().sendEachForMulticast(message);
        successCount += response.successCount;
        failureCount += response.failureCount;
        response.responses.forEach((resp, idx) => {
          if (
            !resp.success &&
            (resp.error?.code === 'messaging/invalid-registration-token' ||
              resp.error?.code === 'messaging/registration-token-not-registered')
          ) {
            invalidTokens.add(batch[idx]);
          }
        });
      }

      console.log(
        `Campagne ${event.params.campaignId} : ${successCount} envoyées, ${failureCount} échecs`
      );

      // Nettoyage des tokens invalides chez chaque utilisateur concerné.
      if (invalidTokens.size > 0) {
        const updates = [];
        usersSnap.forEach((d) => {
          const tokens = d.data().fcmTokens || [];
          const cleaned = tokens.filter((t) => !invalidTokens.has(t));
          if (cleaned.length !== tokens.length) {
            updates.push(d.ref.update({ fcmTokens: cleaned }));
          }
        });
        await Promise.all(updates);
        console.log(`${invalidTokens.size} token(s) invalide(s) nettoyé(s)`);
      }

      await ref.update({
        status: 'sent',
        sentCount: successCount,
        failureCount: failureCount,
        sentAt: FieldValue.serverTimestamp(),
      });
    } catch (err) {
      console.error('Erreur campagne :', err);
      await ref.update({ status: 'error', error: String(err) }).catch(() => {});
    }
  }
);

// ---------------------------------------------------------------------------
// Compteur de réservations par créneau
// ---------------------------------------------------------------------------
//
// Un client ne peut pas lire les commandes des autres : il ne peut donc pas
// compter lui-même les réservations d'un créneau. Cette fonction tient à jour
// slotCounts/{shopId} = { counts: { "Mer 22/04 10h30": 2, ... } }, lisible
// par tous, et vérifié par les règles Firestore à la création d'une commande.

const ACTIVE_STATUSES = ['pending', 'preparing', 'ready', 'completed'];
const DAY_MS = 24 * 60 * 60 * 1000;
// Les créneaux n'ont pas d'année ("Lun 21/09") : on ne compte que les
// commandes récentes pour ne pas mélanger avec le même jour d'une autre année.
const RECENT_MS = 30 * DAY_MS;

/** Date d'un créneau "Mer 22/04 10h30" (année déduite de la date du jour). */
function slotDate(slot, now) {
  const m = /(\d{2})\/(\d{2})\s+(\d{1,2})h(\d{2})/.exec(slot || '');
  if (!m) return null;
  const d = new Date(now.getFullYear(), Number(m[2]) - 1, Number(m[1]),
    Number(m[3]), Number(m[4]));
  const halfYear = 183 * DAY_MS;
  if (d.getTime() - now.getTime() > halfYear) d.setFullYear(d.getFullYear() - 1);
  else if (now.getTime() - d.getTime() > halfYear) d.setFullYear(d.getFullYear() + 1);
  return d;
}

function isPastSlot(slot, now) {
  const d = slotDate(slot, now);
  return d !== null && now.getTime() - d.getTime() > DAY_MS;
}

function isActiveRecent(order, now) {
  if (!order || !ACTIVE_STATUSES.includes(order.status)) return false;
  const created = order.createdAt && order.createdAt.toDate
    ? order.createdAt.toDate()
    : null;
  return !created || now.getTime() - created.getTime() < RECENT_MS;
}

async function countSlot(db, shopId, slot, now) {
  const snap = await db.collection('orders')
    .where('shopId', '==', shopId)
    .where('pickupSlot', '==', slot)
    .get();
  let n = 0;
  snap.forEach((d) => { if (isActiveRecent(d.data(), now)) n++; });
  return n;
}

async function rebuildShopCounts(db, shopId, now) {
  const snap = await db.collection('orders')
    .where('shopId', '==', shopId)
    .where('status', 'in', ACTIVE_STATUSES)
    .get();
  const counts = {};
  snap.forEach((d) => {
    const o = d.data();
    if (!o.pickupSlot || !isActiveRecent(o, now) || isPastSlot(o.pickupSlot, now)) return;
    counts[o.pickupSlot] = (counts[o.pickupSlot] || 0) + 1;
  });
  return counts;
}

exports.syncSlotCounts = onDocumentWritten(
  { document: 'orders/{orderId}', region: 'europe-west1' },
  async (event) => {
    const before = event.data.before.exists ? event.data.before.data() : null;
    const after = event.data.after.exists ? event.data.after.data() : null;

    // Rien à recompter si ni le magasin, ni le créneau, ni le fait d'être
    // « active » (non annulée) n'ont changé — ex : scan d'articles.
    const isActive = (o) => !!o && ACTIVE_STATUSES.includes(o.status);
    if (before && after &&
        before.shopId === after.shopId &&
        before.pickupSlot === after.pickupSlot &&
        isActive(before) === isActive(after)) {
      return;
    }

    const targets = new Map(); // shopId -> Set(créneaux touchés)
    for (const o of [before, after]) {
      if (!o || !o.shopId || !o.pickupSlot) continue;
      if (!targets.has(o.shopId)) targets.set(o.shopId, new Set());
      targets.get(o.shopId).add(o.pickupSlot);
    }

    const db = getFirestore();
    const now = new Date();

    for (const [shopId, slots] of targets) {
      const ref = db.collection('slotCounts').doc(shopId);
      try {
        const doc = await ref.get();

        // Première fois (ou document absent) : recompte complet du magasin,
        // ce qui intègre aussi les réservations passées avant cette fonction.
        if (!doc.exists || !doc.data().initialized) {
          const counts = await rebuildShopCounts(db, shopId, now);
          await ref.set({
            counts,
            initialized: true,
            updatedAt: FieldValue.serverTimestamp(),
          });
          continue;
        }

        // Sinon : recompte des seuls créneaux touchés + ménage des créneaux
        // passés. Mise à jour champ par champ pour ne pas écraser un autre
        // créneau mis à jour en parallèle.
        const args = [];
        for (const slot of slots) {
          const n = isPastSlot(slot, now) ? 0 : await countSlot(db, shopId, slot, now);
          args.push(new FieldPath('counts', slot), n > 0 ? n : FieldValue.delete());
        }
        const existing = doc.data().counts || {};
        for (const slot of Object.keys(existing)) {
          if (!slots.has(slot) && isPastSlot(slot, now)) {
            args.push(new FieldPath('counts', slot), FieldValue.delete());
          }
        }
        args.push('updatedAt', FieldValue.serverTimestamp());
        await ref.update(...args);
      } catch (err) {
        console.error(`Compteur créneaux ${shopId} :`, err);
      }
    }
  }
);
