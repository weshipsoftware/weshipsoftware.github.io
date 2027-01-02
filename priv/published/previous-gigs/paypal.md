---
layout: _layout.md
pageTitle: We Ship Software / Previous Gigs / PayPal
pageClass: previous-gig
pageId: paypal
breadcrumbs:
  - We Ship Software: "/"
  - Previous Gigs: "/previous-gigs"
  - PayPal: null
---

{HTML.breadcrumbs @breadcrumbs}

PayPal
======
Jarrod built iOS and Android Retailer SDKs for **PayPal**, helping retailers
connect their apps to point-of-sale systems and ==accept mobile payments
in-store==.

In 2014, PayPal set out to let shoppers pay in stores through participating
retailers’ mobile apps. Jarrod joined the effort at PayPal’s San Jose
headquarters as the **sole mobile developer**.

The Challenge
-------------
1. Give retailers a way to integrate PayPal’s services **into their own apps.**
2. **Connect those apps to cash registers** to handle digital in-store payments.
3. Make the process **seamless for shoppers**.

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
built on the PayPal Retailer SDK, giving shoppers a way to ==make in-person
purchases without cash or a card on hand==.

<section class="cta">

  Are you looking to **revamp your payment system**?

  Do you want an SDK your **customers can embed in their own apps**?

  How about an in-house **payment system of your own**?

  {HTML.include "_cta-calendly.md"}

</section>
