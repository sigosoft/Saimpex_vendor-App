# Phone test, 5 Dec 2026 (Samsung M11, dev server, food.01)

Build: `main` + #165 #167 #168 #170 #175 #176 #177 #178 #179 #181 (debug APK `Saimpex-Vendor-2026-12-05.apk`).

| Bug | PR | Result | Screenshot |
|---|---|---|---|
| Scheduled date label overflow (ORD-001587) | #175 | Pass: chip fits beside DELIVERING, no overflow banner, none in the log | order-details-scheduled-and-address.png |
| Blank space around the delivery address | #179 | Pass: address top-aligned beside the map, no gap before Chat With Customer | order-details-scheduled-and-address.png |
| Chat With Customer: "TextEditingController disposed" | #177 | Pass on two opens in a row (the original error could not be reproduced on the old build either) | chat-opens-second-time.png |
| Chat image upload: "image field is required" | #176 | Pass: photo sent, bubble shows with double tick, no error | chat-image-sent.png |
| Add Time Slot shows two plus signs | #178 | Pass: one plus | add-time-slot-one-plus.png |

Not tested here: push after logout (#170, needs the password typed on the phone), HS-16 / HS-15 / HS-12 (need laundry, car wash and cleaning logins), #181 (needs a kitchen Prepare / Ready push).
