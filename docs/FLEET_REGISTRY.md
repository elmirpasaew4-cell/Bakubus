# Baku fleet identity registry

This folder contains a **partial, source-attributed seed**, not an official complete vehicle register.

## Separate identifiers

- `fleet_number`: operator/depot-assigned onboard number (for example, 10038).
- `registration_plate`: road registration plate (for example, 99-JM-360).
- `route_code`: public route identifier from the AYNA route dataset.
- `validator_asset`: the in-game fare-validator model/type. A validator's serial number is a separate device-level identifier and is not present in the public fleet lists used here.

Do not merge these fields or infer one from another.

## Data files

- `baku_fleet_registry_seed.json`: partial BakuBus seed.
- `xaliq_faiqoglu_fleet_seed.json`: partial Xaliq Faiqoğlu seed with public fleet-number/plate pairs.

## Confidence and status

Every vehicle record carries a source and confidence label. Community-maintained fleet catalogues are useful for research but are not equivalent to an official AYNA/operator export. Records can be historical, transferred, renumbered, or withdrawn. Do not show them as currently active unless independently confirmed.

Garage series reported by the user (Z = 67…, Koroğlu = 15…, Xaliq Faiqoğlu = 10…) are recorded as user-reported hints, not as universal official numbering rules. Note especially that a registration plate beginning with 10 is not the same thing as a fleet number beginning with 10.

## Validator handling

The game may reproduce the visible design and interaction of the BakıKART validator based on reference photos. Do not invent per-device serial numbers. Use neutral in-game instance IDs (e.g. `validator_front_01`) unless a serial is verified from a legitimate public source. No real card data or payment processing is used.

## Sources

- BakuBus fleet: https://phototrans.eu/24,25649,0,___BakuBus____M__hdud_M__suliyy__tli_C__miyy__ti.html
- Xaliq Faiqoğlu fleet: https://fotobus.msk.ru/depot/26149
- Xaliq Faiqoğlu vehicles without photos: https://fotobus.msk.ru/depot/26149/nophotos
- Xaliq Faiqoğlu statistics: https://fotobus.msk.ru/depot/26149/stats
- BakuBus garage infrastructure: https://www.bakubus.az/az/garage
- Official vehicle identification marking requirements: https://nk.gov.az/uploads/doc/docs/old/ac13aa7baab04ea8dde4082e3eb92cfd.pdf#page=5
