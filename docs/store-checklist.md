# Store release checklist

Store rules change; check the current Apple and Google requirements before submitting.

## Blocking, in the code

- [ ] Real payment gateway with 3-D Secure, Apple Pay and Google Pay.
- [ ] Release signing: both Android apps still sign release builds with the debug key.
- [ ] Final app IDs. Android is currently `ae.gymroam.member_app` and `ae.gymroam.gym_scanner`; the plan
      said `ae.gymroam.member` and `ae.gymroam.scanner`. They cannot change after publishing.
- [ ] App icons, launch screens and final name.
- [ ] Push notifications (needs a Firebase project).
- [ ] Crash reporting (Sentry is in the brief and not added yet).

## Needed from the business

- [ ] Apple Developer and Google Play accounts for the company.
- [ ] Privacy policy, terms, waiver and refund policy, written by a lawyer, at public addresses.
- [ ] Support contact address.
- [ ] A web page for requesting account deletion (Google Play asks for one besides the in-app option).

## Listing

- [ ] Descriptions in English and Arabic, screenshots from real devices.
- [ ] Privacy declarations. The app handles: name, phone, email, date of birth, gender, emergency contact,
      profile photo, approximate or precise location at check-in and search, purchase records, a device
      identifier.
- [ ] Permission texts: location (member), camera (scanner), photo library (member).
- [ ] Review notes: a demo account, how to see a check-in, and that gym access is a real-world service, so
      in-app purchase is not used.
- [ ] Scanner app: decide whether it is public or distributed privately to gyms.

## Test before submitting

- [ ] A range of real Android and iOS phones and a tablet.
- [ ] Screen reader pass (TalkBack and VoiceOver) in both languages.
- [ ] Native Arabic speaker review of every screen.
