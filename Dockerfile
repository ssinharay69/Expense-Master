# Development image for Expense-Master.
# Goal: run the app on Ruby 3.4.13 (plus Node 16 and Yarn 1 until Webpacker is gone)
# without installing any of those old versions on your own machine.

# ---------------------------------------------------------------------------
# 1. Base image
# ---------------------------------------------------------------------------
# Every image starts FROM another image. The official ruby image gives us
# Debian 12 ("bookworm") with Ruby 3.4.13 already compiled and installed.
# The full (non "slim") variant also ships compilers and libpq-dev, which
# gems with C extensions (pg, bcrypt, ffi, sassc) need to build.
FROM ruby:3.4.13-bookworm

# ---------------------------------------------------------------------------
# 2. Node 16 + Yarn 1 (Webpacker needs them to compile app/javascript)
# ---------------------------------------------------------------------------
# COPY --from=<image> copies files out of ANOTHER image. Instead of
# installing Node with apt, we lift the ready-made binary out of the
# official node:16 image (built on Debian 11; the binary runs fine on 12).
COPY --from=node:16.20.2-bullseye /usr/local/bin/node /usr/local/bin/node
COPY --from=node:16.20.2-bullseye /usr/local/lib/node_modules /usr/local/lib/node_modules
# RUN executes a shell command while BUILDING the image. Each RUN becomes a
# cached layer.
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && npm install --global yarn@1.22.19 \
 && node --version && yarn --version

# ---------------------------------------------------------------------------
# 3. A non-root user
# ---------------------------------------------------------------------------
# Your code folder is mounted into the container (see docker-compose.yml).
# Files Rails writes there (log/, tmp/, public/packs) would be owned by
# root on your machine if the container ran as root. Using the same user
# id as you (1000 on most Linux desktops; check with `id -u`) avoids that.
ARG UID=1000
RUN useradd --create-home --uid ${UID} app

# WORKDIR = "cd" for every following instruction and for the running container.
WORKDIR /app
RUN chown app:app /app

# ---------------------------------------------------------------------------
# 4. Ruby gems
# ---------------------------------------------------------------------------
# Ruby 3.4 ships with Bundler 2.6, which reads the "BUNDLED WITH" line in
# Gemfile.lock and switches to that version by itself.

# Copy ONLY the dependency files first, then install. Docker caches each
# step: as long as Gemfile/Gemfile.lock don't change, this slow step is
# reused, even if you edit every controller in the app.
COPY Gemfile Gemfile.lock ./
RUN bundle install

# ---------------------------------------------------------------------------
# 5. JavaScript packages (same caching trick)
# ---------------------------------------------------------------------------
COPY --chown=app:app package.json yarn.lock ./
USER app
RUN yarn install --frozen-lockfile

# ---------------------------------------------------------------------------
# 6. The application code
# ---------------------------------------------------------------------------
# In development docker-compose.yml mounts your folder over /app anyway,
# but copying it makes the image work on its own too (e.g. for CI).
COPY --chown=app:app . .

# The entrypoint runs before every command (see bin/docker-entrypoint).
ENTRYPOINT ["bash", "bin/docker-entrypoint"]

# EXPOSE documents the port. It doesn't publish it: compose does that.
EXPOSE 3000

# CMD is the default command when the container starts.
# -b 0.0.0.0: listen on every network interface, not only the container's
# own localhost, otherwise your browser outside the container can't reach it.
CMD ["bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
