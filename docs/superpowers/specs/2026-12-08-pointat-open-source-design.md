# pointa open-source project and website design

## Goal

Present pointa as a credible open-source project rather than a product landing-page exercise. A visitor should understand the family problem, the privacy boundary, the current Android status, the self-hosting path, and the iOS research direction within one page.

## Audience

- Families looking for a calmer way to help an older relative use a phone.
- Android and WebRTC developers who may inspect, self-host, or contribute.
- People who need an honest statement about what pointa does not do: no remote control, no recording, and no account.

## Visual direction

The site continues the app's warm paper, dark ink, family green, and coral visual language. It uses an editorial layout with real product screenshots, strong typographic contrast, thin rules, and restrained motion. It avoids a generic SaaS gradient aesthetic and does not imply that iOS is already available.

## Information architecture

1. Hero: what pointa is, who it is for, and links to GitHub and roadmap.
2. Three-step flow: ask for help, share a six-digit code, point directly.
3. Origin story: the remote teaching problem and the missing visual feedback.
4. Product boundary: only pointing, three-second marks, no remote control.
5. Technical shape: Android, WebRTC, Node signaling, optional TURN, self-hosting.
6. Platform status: Android available for testing; iOS is a separate research path.
7. Roadmap and contribution entry points.

## Internationalization

One static page supports Chinese and English through a client-side dictionary and a persistent language toggle. Chinese is the default. Product names remain `指点一下` and `pointa`.

## Privacy and open-source boundary

The website never includes official signaling domains, TURN credentials, or
private APK links. The public Android release may use an encoded endpoint
injected by a protected release workflow; plaintext production configuration
remains outside the repository. Self-hosting remains an optional public path.

## Delivery

- Static HTML, CSS, and JavaScript in `website/`.
- Real Android screenshots from `android/screenshots/`.
- Nginx container for Dokploy.
- DNS and TLS configured outside the repository.
- GitHub metadata, issue templates, contribution guidance, security policy, and roadmap included in the repository.
