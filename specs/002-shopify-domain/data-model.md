# Data Model: ZC-002 Shopify-Like Domain

All archetypes are Zorphy-generated; identity is the declared principal key.

## Catalog & merchandising

| Archetype | Identity | Key fields |
| :--- | :--- | :--- |
| `Collection` | `collectionId` | title, slug, productKeys |
| `StoreProduct` | `(sellerId, sku)` | handle, title, brand, category, description, variantKeys, isWishlisted |
| `ProductVariant` | `(sellerId, sku, variantId)` | option values, price (`ZfaMoney`), stockRef |
| `InventoryItem` | `(warehouseId, sku)` | onHand, reserved, backordered |
| `ProductReview` | `(productKey, reviewId)` | rating, body, author, createdAt |
| `StorefrontPage` | `slug` | title, markdown body, publishedAt |

## Cart & checkout

| Archetype | Identity | Key fields |
| :--- | :--- | :--- |
| `Cart` | `cartId` | tenantId, marketCode, lines, appliedPromo, locked |
| `CartLine` | `(cartId, variantKey)` | quantity, unitPrice (`ZfaMoney`) |
| `PromotionRule` | `promoCode` | percentOff, amountOff, minSubtotal, marketCodes |
| `CheckoutSession` | `checkoutId` | cartId, step, idempotencyKey, shipping, paymentRef |
| `Order` | `orderId` | checkoutId, lines, total, status, placedAt |
| `ReturnClaim` | `(orderId, claimId)` | reason, status, photoRefs |

## Customer & ops

| Archetype | Identity | Key fields |
| :--- | :--- | :--- |
| `CustomerProfile` | `(tenantId, customerId)` | displayName, email, wishlist |
| `SupportMessage` | `(threadId, messageId)` | sender, body, sentAt |

## Intents (all `replaySafe: true`)

`BrowseCollectionIntent(collectionId)` · `SearchCatalogIntent(term)` · `AddToCartIntent(cartId, variantKey, quantity)` · `ApplyPromoIntent(cartId, promoCode)` · `BeginCheckoutIntent(cartId)` · `CompleteOrderIntent(checkoutId, idempotencyKey)` · `ToggleWishlistIntent(productKey)` · `SubmitReturnClaimIntent(orderId, reason)` · `SwitchMarketIntent(market)` · `SwitchProfileIntent(tenantId, customerId)`

## State transitions

```text
Cart: open ──add/update/remove──▶ open ──beginCheckout──▶ locked
CheckoutSession: created ─▶ shipping ─▶ paymentAuthorized ─▶ orderPlaced ─▶ closed
Order: placed ─▶ fulfilled ─▶ delivered ─▶ returned?
ReturnClaim: submitted ─▶ approved | rejected
```

## Validation rules

- Every money field is `ZfaMoney` (minor units + ISO code).
- Quantity `0` removes a cart line; negative quantities are rejected typed.
- `CheckoutSession.idempotencyKey` is required and stable across resumes.
- A tenant-scoped entity without a tenant field is a generation error.
- Wire decode is a trust boundary: malformed JSON → `BoundaryErr`, never a throw.
