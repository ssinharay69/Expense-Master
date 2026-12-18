# Development image for Expense-Master.
# Goal: run the app on Ruby 3.4.13. No Node needed: JavaScript is served
# through importmap (see config/importmap.rb), straight from app/javascript.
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
# 2. A non-root user
# ---------------------------------------------------------------------------
# Your code folder is mounted into the container (see docker-compose.yml).
# Files Rails writes there (log/, tmp/, app/assets/builds) would be owned by
# root on your machine if the container ran as root. Using the same user
# id as you (1000 on most Linux desktops; check with `id -u`) avoids that.
ARG UID=1000
RUN useradd --create-home --uid ${UID} app

# WORKDIR = "cd" for every following instruction and for the running container.
WORKDIR /app
RUN chown app:app /app

# ---------------------------------------------------------------------------
# 3. Ruby gems
# ---------------------------------------------------------------------------
# Ruby 3.4 ships with Bundler 2.6, which reads the "BUNDLED WITH" line in
# Gemfile.lock and switches to that version by itself.

# Copy ONLY the dependency files first, then install. Docker caches each
# step: as long as Gemfile/Gemfile.lock don't change, this slow step is
# reused, even if you edit every controller in the app.
COPY Gemfile Gemfile.lock ./
RUN bundle install

USER app

# ---------------------------------------------------------------------------
# 4. The application code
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
