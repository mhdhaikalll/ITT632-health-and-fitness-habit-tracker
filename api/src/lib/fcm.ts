import type { Messaging } from 'firebase-admin/messaging';

/** Reminder copy (PRD-02 §1.5). */
export const REMINDER_MESSAGE = {
  title: "Don't forget to log today",
  body: 'Add your water or meals to keep your streak going.',
  data: { route: '/log' },
} as const;

export interface SendResult {
  successCount: number;
  /** Tokens FCM reported as unregistered/invalid; the caller removes them. */
  invalidTokens: string[];
}

export interface Messenger {
  sendReminder(tokens: readonly string[]): Promise<SendResult>;
}

const INVALID_CODES = new Set([
  'messaging/registration-token-not-registered',
  'messaging/invalid-registration-token',
  'messaging/invalid-argument',
]);

/** FCM through the Admin SDK (P1). */
export function createFcmMessenger(messaging: () => Messaging): Messenger {
  return {
    async sendReminder(tokens) {
      if (tokens.length === 0) return { successCount: 0, invalidTokens: [] };
      const res = await messaging().sendEachForMulticast({
        tokens: [...tokens],
        notification: { title: REMINDER_MESSAGE.title, body: REMINDER_MESSAGE.body },
        data: { ...REMINDER_MESSAGE.data },
        android: { priority: 'high' },
      });
      const invalidTokens: string[] = [];
      res.responses.forEach((r, i) => {
        if (!r.success && r.error && INVALID_CODES.has(r.error.code)) {
          invalidTokens.push(tokens[i]!);
        }
      });
      return { successCount: res.successCount, invalidTokens };
    },
  };
}
