# 3. Use Solid Queue for jobs

Date: 2026-12-7

## Status

Accepted

## Context

The dev team assessed the use of Solid Queue, with Sidekiq/Clockwork as the primary comparator.

## Decision

We decided Solid Queue is a capable and sufficient Rails native gem that currently meets the needs for Digital Local Plans. We have configured it to use a separate database as per the default configuration, along with Mission Control as a simple UI to assess the progress of jobs.

## Consequences

Recurring jobs will be configured in `recurring.yml` with queues and concurrency resources defined in `queue.yml`.
