// src/utils/generateId.ts

/**
 * Generates a unique ID using timestamp + random suffix.
 * Avoids external uuid dependency.
 */
export const generateId = (): string => {
  const timestamp = Date.now().toString(36);
  const random = Math.random().toString(36).substring(2, 9);
  return `${timestamp}-${random}`;
};

