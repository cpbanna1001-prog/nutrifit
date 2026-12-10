# NutriFit - Eat Smart. Live Healthy.

Flutter Web project, backed by your Firebase project (`nutrifit-8be3a`) for
Auth + Firestore, so an action in one tab/device shows up live everywhere
else - a customer's order appears in Admin instantly, a menu edit by the
admin shows up on everyone's Menu page, and so on.

## What changed in this update
Previously only Login, Sign Up, Profile and the Menu page talked to
Firebase directly, while every other page (Cart, Checkout, Orders,
Tracking, Nutrition, Reviews, and all of Admin) still ran on the old
in-memory sample data - so they were disconnected from each other and
from Firestore. `lib/data/app_state.dart` is now the single Firebase-backed
source of truth for the whole app: every page listens to it, and it reads
and writes your real Firestore project in real time. Login, Sign Up,
Profile, and Menu were rewritten to go through it too, so there's now one
consistent way the whole app talks to Firebase.

## Run it
No new setup needed - `lib/firebase_options.dart` already has your real
project's keys. Just:
```
flutter pub get
flutter run -d chrome
```
The first time it runs against an **empty** `food_items` collection, it
auto-seeds the 19 built-in sample meals. If you already seeded items
yourself via the seed tool (see below), it leaves them exactly as they
are.

## Admin role
`app_routes.dart` used to treat `admin@nutrifit.com` as admin by a
hardcoded check - both your own login page and route guard even had a
`// Temporary admin check` comment about this. That's now resolved: admin
status comes from an `isAdmin` field on the user's document in Firestore's
`users` collection. To make an account an admin:
1. Sign up normally in the app with that email.
2. In the Firebase console → Firestore Database → `users` collection →
   open that account's document → set `isAdmin` to `true` (boolean).
3. Log out and back in - you'll land on the Admin dashboard.

## About the seed tool (`lib/features/admin/seed/seed_food_page.dart`)
This page isn't wired into any route (not reachable from the app's UI),
and it's optional now - `AppState` auto-seeds `food_items` the same way on
first run. Two things worth knowing if you do use it:
- Its sample data has 17 items (not all 19 from `mock_data.dart`), with
  `image` values like `'oats_bowl.jpg'`. Nothing in `assets/images/`
  matches that name/extension, so those items will just show the app's
  placeholder icon until you either fix their `image` field from
  **Admin > Menu Management > Edit** or replace them by clearing the
  `food_items` collection and letting `AppState` reseed it.
- If you want to route it, add a `SeedFoodPage` entry to
  `AppRoutes` and its route table.

## Firestore security rules
`firestore.rules` has the real rules for this app (each person can only
see/edit their own cart, orders and nutrition log; only an admin account
can edit the menu or change order status). Paste its contents into
Firebase console → Firestore Database → Rules → Publish before treating
this as anything beyond a local/test-mode demo.

## Try the multi-tab flow
1. Tab 1: log in as a normal customer, place an order.
2. Tab 2: log in as the admin account, open **Admin > Orders** - the
   order appears immediately, no refresh needed.
3. Change its status in Tab 2 - Tab 1's **Track Order** page updates live.

## What's included
All 17 pages from the brief, all backed by the same Firestore project in
real time:

User site: Landing, Login, Sign Up, Home, Menu (search + meal time +
nutrition goal + calorie range + calorie slider + sort), Food Details,
Cart, Checkout, Order Confirmation, Order Tracking (live status stepper),
My Orders (reorder), Nutrition Dashboard (daily totals, 7-day chart, meal
logging), Reviews & Ratings, Profile (goals, preferences, settings,
forgot-password email).

Admin: Dashboard (stats, recent orders, top sellers), Menu Management
(add/edit/delete with a form dialog), Order Management (status updates,
search/filter), Users, Reviews, Settings (delivery charge, pause orders,
reset demo menu data).

## Notes
- Payment is a UI-only choice (Cash on Delivery / Online Payment); no real
  payment gateway is connected, per the brief.
- Order numbers (NF1024, NF1025, ...) are generated with a Firestore
  transaction, so two customers checking out at the same instant never get
  the same number.
- Admin > Settings > "Reset Demo Menu Data" re-writes the 19 sample foods
  from `mock_data.dart` without touching real orders, users or reviews.
