import { initializeApp } from 'firebase-admin/app';
import { getFirestore, FieldValue, Timestamp } from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';
import { onCall, HttpsError } from 'firebase-functions/v2/https';
import { onSchedule } from 'firebase-functions/v2/scheduler';

initializeApp();

const DATABASE_ID = 'ai-studio-a99245a3-0d19-4be8-b88c-d2bd02f38e0e';
const db = getFirestore(DATABASE_ID);

async function getUserFcmTokens(uid: string): Promise<string[]> {
  const snap = await db.collection('users').doc(uid).collection('devices').get();
  return snap.docs
    .map((d) => d.data().fcmToken as string | undefined)
    .filter((t): t is string => Boolean(t && t.length > 0));
}

// ۱. ارسال نوتیفیکیشن لحظه‌ای برای پیام جدید (با رعایت مسدودسازی و سکوت گفتگو)
export const onNewMessageNotify = onDocumentCreated(
  {
    document: 'chats/{chatId}/messages/{messageId}',
    database: DATABASE_ID,
  },
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const chatId = event.params.chatId;
    const senderId = data.senderId as string;

    const [senderDoc, membersSnap, chatDoc] = await Promise.all([
      db.collection('users').doc(senderId).get(),
      db.collection('chats').doc(chatId).collection('members').get(),
      db.collection('chats').doc(chatId).get(),
    ]);

    const senderName = (senderDoc.data()?.displayName as string) || 'کیهان';
    const chatTitle = (chatDoc.data()?.title as string) || senderName;
    const isGroup = chatDoc.data()?.type === 'group';

    const tokens: string[] = [];
    for (const m of membersSnap.docs) {
      if (m.id === senderId) continue;

      const blockedSnap = await db
        .collection('users')
        .doc(m.id)
        .collection('blocked')
        .doc(senderId)
        .get();
      if (blockedSnap.exists) continue;

      const refDoc = await db
        .collection('users')
        .doc(m.id)
        .collection('chatRefs')
        .doc(chatId)
        .get();
      if (refDoc.data()?.muted === true) continue;

      const userTokens = await getUserFcmTokens(m.id);
      tokens.push(...userTokens);
    }

    if (tokens.length === 0) return;

    await getMessaging().sendEachForMulticast({
      tokens,
      notification: {
        title: isGroup ? `${senderName} در ${chatTitle}` : senderName,
        body: data.isEncrypted ? 'پیام رمزنگاری‌شده جدید دریافت شد' : 'پیام جدید در کیهان',
      },
      data: {
        type: 'new_message',
        chatId,
      },
    });
  },
);

// ۲. ارسال اعلان فوری تماس صوتی/تصویری ورودی
export const onIncomingCallNotify = onDocumentCreated(
  {
    document: 'calls/{callId}',
    database: DATABASE_ID,
  },
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const callerId = data.callerId as string;
    const calleeId = data.calleeId as string;
    const callType = data.type as string;

    const blockedSnap = await db
      .collection('users')
      .doc(calleeId)
      .collection('blocked')
      .doc(callerId)
      .get();
    if (blockedSnap.exists) return;

    const [callerDoc, tokens] = await Promise.all([
      db.collection('users').doc(callerId).get(),
      getUserFcmTokens(calleeId),
    ]);
    if (tokens.length === 0) return;

    const callerName = (callerDoc.data()?.displayName as string) || 'کاربر کیهان';
    await getMessaging().sendEachForMulticast({
      tokens,
      notification: {
        title: callType === 'video' ? 'تماس تصویری ورودی' : 'تماس صوتی ورودی',
        body: `${callerName} در حال تماس با شماست`,
      },
      data: {
        type: 'incoming_call',
        callId: event.params.callId,
        callerId,
      },
      android: { priority: 'high' },
    });
  },
);

// ۳. عضویت ایمن در گروه از طریق لینک دعوت
export const joinGroupByInvite = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'ابتدا وارد حساب خود شوید.');
  }
  const uid = request.auth.uid;
  const inviteCode = String(request.data?.inviteCode || '').trim();
  if (!inviteCode) {
    throw new HttpsError('invalid-argument', 'کد دعوت نامعتبر است.');
  }

  const inviteDoc = await db.collection('groupInvites').doc(inviteCode).get();
  if (!inviteDoc.exists || inviteDoc.data()?.isActive !== true) {
    throw new HttpsError('not-found', 'لینک دعوت یافت نشد یا غیرفعال است.');
  }

  const chatId = inviteDoc.data()!.chatId as string;
  const chatDoc = await db.collection('chats').doc(chatId).get();
  if (!chatDoc.exists) {
    throw new HttpsError('not-found', 'گروه مورد نظر یافت نشد.');
  }

  const memberRef = db.collection('chats').doc(chatId).collection('members').doc(uid);
  const existingMember = await memberRef.get();
  if (!existingMember.exists) {
    const now = FieldValue.serverTimestamp();
    const batch = db.batch();
    batch.set(memberRef, {
      uid,
      role: 'member',
      addedBy: uid,
      joinedAt: now,
    });
    batch.set(db.collection('users').doc(uid).collection('chatRefs').doc(chatId), {
      chatId,
      ownerUid: uid,
      type: 'group',
      title: chatDoc.data()?.title || 'گروه کیهان',
      photoUrl: chatDoc.data()?.photoUrl || '',
      lastMessagePreview: 'از طریق لینک دعوت عضو شدید',
      unreadCount: 0,
      muted: false,
      updatedAt: now,
    });
    batch.update(db.collection('chats').doc(chatId), {
      memberCount: FieldValue.increment(1),
      updatedAt: now,
    });
    await batch.commit();
  }

  return { chatId };
});

// ۴. پاکسازی خودکار استوری‌های منقضی‌شده بعد از ۲۴ ساعت
export const cleanupExpiredStories = onSchedule('every 60 minutes', async () => {
  const now = Timestamp.now();
  const expiredSnap = await db
    .collection('stories')
    .where('expiresAt', '<=', now)
    .limit(200)
    .get();

  if (expiredSnap.empty) return;
  const batch = db.batch();
  for (const doc of expiredSnap.docs) {
    batch.delete(doc.ref);
  }
  await batch.commit();
});
