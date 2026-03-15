export function sanitizeString(input: string): string {
    const allowedChars = /[a-zA-Z0-9 ]/g;
    const sanitized = input.match(allowedChars)?.join("") || "";
    return sanitized;
  }