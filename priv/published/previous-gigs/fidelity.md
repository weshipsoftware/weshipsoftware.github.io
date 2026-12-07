---
layout: _layout.md
pageClass: previous-gig
pageId: fidelity
---



<p class="breadcrumbs">
  <a href="/">Home</a>
  / <a href="/previous-gigs/">Previous Gigs</a>
  / Fidelity
</p>



Fidelity Investments
====================
Jarrod helped **Fidelity** build a _scalable configuration system_ for
**Bloom**, its behavioral-finance app, enabling tailored, **_private-label
versions for university and corporate sponsors_**.

Bloom paired separate “Save” and “Spend” brokerage accounts with round-ups,
debit-card cash back, and savings matches—including a 10-cent cash-back reward.
Universities and corporate sponsors wanted to offer the app under their own
brands, with features tailored to their needs.



The Challenge
-------------
1. Let partners customize the app’s branding and features.
2. Update partner-specific settings remotely.
3. Produce a distinct build for each partner.

<!-- 2022-2024 -->

The Solution
------------
Over four months, Jarrod worked alongside a team of point-of-sale engineers to
create a new way for retailers to integrate PayPal’s services into their stores.

### In-App Services

<aside class="right">
  <strong>Minor setback:</strong><br/>
  Apple released Swift as this project was in development.
  Jarrod quickly ported the iOS code to the new language and still managed
  to ship on time.
</aside>

While PayPal’s services were already built, tested, and in use in PayPal’s own
mobile apps, the APIs for those services were undocumented, and the people who
designed them had been shuffled through dozens of teams over the years.

As part of this internal PayPal project, Jarrod **documented the APIs by
analyzing traffic** between PayPal’s mobile apps and internal services and
**tracked down the developers** who built them to fill in the details.

He then built a pair of mobile Retailer SDKs for iOS and Android that made those
services **embeddable**, **configurable**, and **easily accessible** for the
developers at PayPal’s retail partners.

### In-Store Payments

Working with a team of point-of-sale engineers, Jarrod developed a way for
phones to **interface with cash registers**.

Cashiers could ring up items and have the register **send the total via
Bluetooth** to the shopper’s phone running the retailer’s app built around the
PayPal Retailer SDK. The SDK would then **create a transaction on PayPal** for
that amount and display a **QR code on the phone** for the cashier to scan.
Scanning the QR code **logged the transaction for settlement** during the next
nightly reconciliation, when the **retailer would receive payment from the
shopper’s PayPal account**.

### In-House Testing

The team did a **dry run at the in-house Starbucks at PayPal HQ**, where
employees purchased coffee using prototype mobile apps hooked up to their
company accounts.



The Result
----------
Major retailers such as **Walmart**, **Best Buy**, **Target**, **Home Depot**,
and **Sephora** updated their point-of-sale systems and rolled out updated apps
built on the PayPal Retailer SDK, giving shoppers a way to **_make in-person
purchases without cash or a card on hand_**.



<section class="cta">

  Are you looking to **revamp your payment system**?

  Do you want an SDK your **customers can embed in their own apps**?

  How about an in-house **payment system of your own**?

  {WSS.include "_cta-calendly.md"}

</section>
