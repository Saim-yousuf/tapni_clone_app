String drawErrorMessage(String? code, String? fallback) {
  switch (code) {
    case 'DRAW_PHONE_REQUIRED':
      return 'Verify your phone number to use draws.';
    case 'DRAW_ACTIVE_LIMIT':
      return fallback ??
          'You already have an active draw. End it or upgrade to Pro for more.';
    case 'DRAW_RULES_LOCKED':
      return 'Prizes and rules cannot change after the first entry.';
    case 'DRAW_PURCHASE_NOT_ALLOWED':
      return 'Purchase-based entry is not allowed in your region.';
    case 'DRAW_SOCIAL_OPEN_DISABLED':
      return 'Social link steps are disabled on this server.';
    case 'DRAW_HAS_ENTRIES':
      return 'End this draw first — people have already joined.';
    case 'DRAW_NO_ENTRIES':
      return 'No one has joined yet — share the draw first.';
    case 'DRAW_CLAIM_CODE_INVALID':
      return 'Claim code does not match. Ask the winner for their code.';
    default:
      return fallback ?? 'Something went wrong. Please try again.';
  }
}