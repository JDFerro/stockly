# Stockly — Ruby on Rails POC

Inventory app built with Ruby on Rails: HTML interface (Hotwire/Turbo, hand-written modern CSS with dark mode)
plus a JSON API, backed by PostgreSQL. **Every resource is identified by a UUID in its URL**
(`/products/6f1c…`), never by a sequential id.

| Layer | What |
|---|---|
| MVC | `Category`, `Product`, `StockMovement` models; controllers for web and `Api::V1`; ERB views |
| ActiveRecord | associations, validations, scopes, DB constraints, transactions with row lock |
| Routes | `resources` with a UUID constraint, nested movements, `api/v1` namespace |
| Stock | append-only ledger (`stock_movements`); stock on hand = sum of the ledger |

## 1. Install on Windows 11 (one time)

1. **Ruby**: download *Ruby+Devkit 3.3.x (x64)* from rubyinstaller.org and run it. At the end keep
   "Run ridk install" checked and press Enter to accept option 1/3.
   Check: `ruby -v` and `gem -v` in a new PowerShell.
2. **PostgreSQL**: you already have it (native + pgAdmin). You only need the `postgres` user password.
3. Nothing else: Node is not required (Rails uses importmap, no bundler).

## 2. Create and run the app

```powershell
cd <this folder>
$env:DB_PASSWORD = "your-postgres-password"     # never written to any file
.\setup.ps1                                     # rails new + applies the code + db:create db:migrate db:seed
cd stockly
bin/rails server
```
Open <http://localhost:3000>. If PowerShell blocks the script: `Set-ExecutionPolicy -Scope Process Bypass`.

Later sessions only need:
```powershell
cd stockly
$env:DB_PASSWORD = "your-postgres-password"
bin/rails server
```

> `setup.ps1` generates the Rails skeleton with `rails new` and copies `overlay/` on top of it.
> `overlay/` holds all of the code written for this POC (same folder layout as a Rails app).

## 3. Run the tests
```powershell
$env:DB_PASSWORD = "your-postgres-password"
$env:PARALLEL_WORKERS = "1"        # Windows has no fork
bin/rails test
```
Covers: domain rules (pure Ruby), model behavior, the stock service, the JSON API lifecycle and the HTML flow.

## 4. Functional test (what to show)

**Browser** (<http://localhost:3000>)
1. *Categories* → **+ New category** → "Audio" → Create. (Create)
2. *Products* → **+ New product** → SKU `HP-1`, category Audio, price 229 → Create. It opens with **0 stock**. Note the UUID in the address bar. (Create / Read)
3. On the product page, register **Receipt 50** → stock 50. Register **Issue 20** → 30. Try **Issue 31** → red alert "Insufficient stock". (Business rule)
4. **Edit** the product (change the price) → Save. (Update)
5. Try **Delete** → refused, "has stock history, deactivate it instead". Untick *Active* in Edit to deactivate. (Soft-delete policy)
6. Change the UUID in the URL to `…/products/1` → 404; to a random valid UUID → "We couldn't find that". (UUID in URL)
7. Toggle *Dark mode* in the sidebar.

**Postman**: import `postman/stockly.postman_collection.json` and run the collection (17 requests, each with assertions; it stores `categoryId` and `productId` itself). Base URL `http://localhost:3000`.

## 5. API

| Method | Path | Purpose |
|---|---|---|
| GET / POST | `/api/v1/categories` | list / create |
| GET / PATCH / DELETE | `/api/v1/categories/:uuid` | read / update / delete |
| GET / POST | `/api/v1/products` (`?q=&category_id=&status=`) | list / create |
| GET / PATCH / DELETE | `/api/v1/products/:uuid` | read / update / delete (409 if it has history) |
| GET / POST | `/api/v1/products/:uuid/movements` | ledger + balance / register a movement |

Movement types: `receipt`, `issue`, `adjustment_increase`, `adjustment_decrease` (quantity is always positive; the type sets the direction).
Errors are `{ "code": "...", "message": "..." }` with 400 / 404 / 409 / 422.

```powershell
curl.exe -s http://localhost:3000/api/v1/products
```

## 6. Ruby syntax refresher (with examples from this project)

```ruby
# Everything is an object; no semicolons, no parentheses required
name = "Keyboard"                 # variables are dynamically typed
"Hello #{name}"                   # string interpolation
:receipt                          # symbol: immutable, used as identifiers / hash keys
prices = { kb: 149.9, mouse: 59 } # hash;  prices[:kb]
list = [1, 2, 3]                  # array

# Blocks and iterators instead of for-loops
list.map { |n| n * 2 }            # => [2, 4, 6]
list.select(&:odd?)               # => [1, 3]   (&:sym = call that method)
totals.sum { |type, qty| Stock::Effect.delta_for(type, qty) }

# Methods: the last expression is the return value
def stock_on_hand
  Stock::Balance.from_totals(stock_movements.group(:movement_type).sum(:quantity))
end
def code = self.class.name.demodulize.upcase   # endless method (Ruby 3)

# Keyword arguments, default values
def call(product:, movement_type:, quantity:, reason: nil)

# Conditionals; unless; safe navigation; modifiers
raise Errors::InactiveProduct unless context.active
amount&.positive?                 # nil-safe call
puts "low" if stock <= 5

# Classes, modules, mixins, constants
module Stock; class RegisterMovement; ...; end; end
class Product < ApplicationRecord; has_many :stock_movements; end
SIGNS = { "receipt" => 1, "issue" => -1 }.freeze

# Exceptions
begin ... rescue Stock::Errors::Base => e ... end
rescue_from ActiveRecord::RecordNotFound do ... end   # Rails: handled once per controller

# Convention over configuration: Product -> products table -> ProductsController -> app/views/products
```

## 7. What was verified and what was not (be explicit with your mentor)

Verified while building (sandbox without access to RubyGems, so **Rails itself could not be run there**):
- Ruby syntax of all `.rb` files (`ruby -c`).
- The stock domain (`Stock::Effect`, `Balance`, rules, `RegisterMovement`) executed under Minitest with a stub of the model: all assertions pass.
- The migrations' equivalent SQL on a real PostgreSQL 16: UUID defaults, foreign keys (`RESTRICT`), unique SKU, case-insensitive unique category name, `quantity > 0`, valid movement types, and the ledger `GROUP BY` sums.
- The CSS rendered in a browser (light and dark) — see `preview/`.

**Not run until you do it on your machine:** `rails new`, the Rails models/controllers/views, `bin/rails test`.
Run `bin/rails test` first; if something fails, send me the output and I'll fix it.
