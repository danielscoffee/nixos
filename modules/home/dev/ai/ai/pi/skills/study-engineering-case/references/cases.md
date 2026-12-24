# Cases and primary sources

Status from 2026-12-21. "Opened" means the page loaded and its opening was read, not the whole article. Read it in full before writing a lesson.

| Case | Use when the problem is | Primary source | Status |
|---|---|---|---|
| Netflix chaos engineering | Unknown failure modes between services | https://principlesofchaos.org | Opened |
| | | https://netflixtechblog.com/the-netflix-simian-army-16e57fbab116 | `UNVERIFIED`, returned 403 |
| Google SRE book | How reliable is reliable enough | https://sre.google/sre-book/embracing-risk/ | Opened |
| Stripe API design | An API that must change without breaking users | https://stripe.com/blog/payment-api-design | Opened |
| | | https://stripe.com/blog/api-versioning | Opened |
| Cloudflare postmortems | Learning from outages in public | https://blog.cloudflare.com/details-of-the-cloudflare-outage-on-july-2-2019/ | Opened |
| | | https://blog.cloudflare.com/tag/post-mortem/ | Opened |
| Discord database migrations | A datastore that costs too much to operate | https://discord.com/blog/how-discord-stores-trillions-of-messages | Opened |
| Figma Postgres scaling | One relational database near its limit | https://www.figma.com/blog/how-figmas-databases-team-lived-to-tell-the-scale/ | Opened |
| Shopify modular monolith | A large codebase with weak boundaries | https://shopify.engineering/shopify-monolith | Opened |
| WhatsApp, small team at scale | Doing more with few engineers | https://blog.whatsapp.com/1-million-is-so-2011 | `UNVERIFIED`, returned 400 |
| Zerodha's stack | Boring, self-hosted technology in finance | https://zerodha.tech/blog/hello-world/ | Opened |
| 37signals leaving the cloud | A cloud bill that outgrew its benefit | https://world.hey.com/dhh/why-we-re-leaving-the-cloud-654b47e0 | Opened |
| | | https://world.hey.com/dhh/we-have-left-the-cloud-251760fb | Opened |
| Jeff Dean's latency numbers | Estimating before building | https://static.googleusercontent.com/media/research.google.com/en//people/jeff/Stanford-DL-Nov-2010.pdf | `UNVERIFIED`: the PDF downloads, but the slide was not read |

## Facts seen in the sources

- **Figma:** one Postgres instance in 2020; by the end of 2022 caching, read replicas and a dozen vertical partitions; then a nine-month project for horizontal sharding.
- **Discord:** Cassandra went from 12 nodes in 2017 to 177 at the start of 2022, with unpredictable latency and frequent paging.
- **Shopify:** over 2.8 million lines of Ruby in the core monolith when the 2020 article was written.
- **Zerodha:** a 30-person tech team, by its own account.
- **37signals:** says the cloud suits very small or very irregular load, and that its own load was neither. The author is a public advocate of leaving, so read the savings as one company's account.

## Reading with care

- Company blogs show the version that worked. Look for what is missing: cost, people, failed attempts.
- Latency figures from 2010 are for hardware of that time. Keep the ratios in mind and measure your own.

## Source post
- https://x.com/AskYoshik/status/2133575309236810057 (a list of topics, with no links)
