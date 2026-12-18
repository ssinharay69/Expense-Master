# Expense Master

Welcome to **Expense Master**! This README will guide you through the steps to set up and run the application. Please follow the instructions below.

## Table of Contents

1. [Requirements](#1-requirements)
2. [Getting Started](#2-getting-started)
3. [Usage](#3-usage)
4. [Branching and pull requests](#4-branching-and-pull-requests)

## 1. Requirements

Before you begin, ensure that you have the following software and tools installed:

- Ruby version: 3.4.13
- Database: PostgreSQL
- Rails version: 8.1.4
- Docker (recommended): runs everything above for you
- No Node or Yarn: JavaScript is served with importmap (Hotwire: Turbo + Stimulus)

## 2. Getting Started

Follow these steps to get the application up and running:

With Docker:

```sh
docker compose build        # first time, and after Gemfile changes
docker compose up           # app on localhost:3000, Postgres on localhost:5433
docker compose exec web bin/rails db:setup   # first time: create, load schema, seed
```

Without Docker (Ruby 3.4.13 and PostgreSQL installed locally):

```sh
bundle install
bin/rails db:setup
bin/dev    # or: bin/rails server, plus bin/rails tailwindcss:watch in another terminal
```

### Demo logins

The seed always creates the organization **Demo Company** with these logins (plus random data and other orgs):

| Role  | Email            | Password       |
|-------|------------------|----------------|
| Admin | admin@demo.com   | `Password#123` |
| Staff | staff@demo.com   | `Password#123` |

They are for local development only. Reseed any time with `bin/rails db:seed` (it clears the old data first).

### How the front end works

- **Turbo Drive** turns link clicks and form submits into fetch requests and swaps the page body.
- **Turbo Frames** (`turbo_frame_tag`) do inline edits: the category/sub-category edit forms,
  the invite-user form and the reject-expense modal load into a frame without a full page.
- **Turbo Streams** (`*.turbo_stream.erb`) answer create/update/delete with small DOM changes
  (append, replace, remove). Failed saves return `422` so Turbo shows the form with errors.
- **Stimulus** controllers in `app/javascript/controllers` hold the small bits of page JS
  (password toggle, tabs, filters, dropdowns, accordion, file input, sub-category select).
- **importmap** (`config/importmap.rb`) maps module names to files, so there is no bundler.

## 3. Usage

Once the application is up and running, you can access it by opening a web browser and navigating to `localhost:3000`. Here's a quick rundown of what you can do next:

- To preview the mails please navigate to `localhost:3000/letter_opener`

---

## 4. Branching and pull requests

| Branch | What it is | How code gets in |
| --- | --- | --- |
| `main` | What is (or will be) deployed. Always green. | Release PR from `dev`, **merge commit** |
| `dev` | Integration branch: finished features waiting for a release. | PR from a feature branch, **squash merge** |
| `feature/...`, `fix/...`, `docs/...` | One short-lived branch per task. | Your commits |

Day to day:

```sh
git checkout dev && git pull                 # start from the latest dev
git checkout -b feature/m1-tenant-switching   # one branch per task
# ...commit as you go...
git push -u origin feature/m1-tenant-switching
# open a PR into dev; CI (RSpec) must pass; squash merge; delete the branch
```

Releasing: open a PR from `dev` into `main` and merge it with a **merge commit**, never a squash.
A squash copies the changes but not the history, so `dev` and `main` drift apart and the next release PR shows conflicts for code that is already in both.

Rules on GitHub: `main` and `dev` only take changes through pull requests, the CI `rspec` check must pass, and force pushes and branch deletion are blocked.

