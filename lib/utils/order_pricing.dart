const standardDeliveryFee = 1500;
const freeDeliveryThreshold = 15000;
const charityRate = 0.10;

int deliveryFeeFor(num subtotal) =>
    subtotal <= 0 || subtotal >= freeDeliveryThreshold
    ? 0
    : standardDeliveryFee;
int discountFor(num subtotal, String? reward) =>
    reward == 'passport5' ? (subtotal * .05).round() : 0;
int charityFor(num discountedSubtotal) =>
    (discountedSubtotal * charityRate).round();
int remainingForFreeDelivery(num subtotal) => subtotal >= freeDeliveryThreshold
    ? 0
    : (freeDeliveryThreshold - subtotal).ceil();
int checkoutTotal(num subtotal, String? reward) =>
    subtotal.round() - discountFor(subtotal, reward) + deliveryFeeFor(subtotal);
