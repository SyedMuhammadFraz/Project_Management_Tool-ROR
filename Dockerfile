# --- Build stage ---
FROM ruby:3.3.0-slim AS build

WORKDIR /rails

# Install build dependencies
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      build-essential git libpq-dev nodejs postgresql-client yarn && \
    rm -rf /var/lib/apt/lists/*

# Copy Gemfiles and install gems
COPY Gemfile Gemfile.lock ./
RUN bundle install

# Copy app source
COPY . .

# Precompile assets (use dummy secret to bypass master key)
ENV SECRET_KEY_BASE_DUMMY=1 RAILS_ENV=production
RUN bundle exec rails assets:precompile

# Precompile bootsnap
RUN bundle exec bootsnap precompile app/ lib/

# --- Final stage ---
FROM ruby:3.3.0-slim

WORKDIR /rails

# Install runtime dependencies
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
      libpq-dev nodejs postgresql-client yarn && \
    rm -rf /var/lib/apt/lists/*

# Copy gems and app from build stage
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build /rails /rails

# Create non-root user
RUN groupadd --system --gid 1000 rails && \
    useradd --uid 1000 --gid 1000 --create-home --shell /bin/bash rails && \
    chown -R rails:rails /rails

USER rails

# Expose port
EXPOSE 3000

# Entrypoint
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Default command
CMD ["./bin/thrust", "./bin/rails", "server"]
