# 3. Use Devise for authentication

Date: 2026-12-7

## Status

Accepted - for Alpha

## Context

The dev team assessed the use of Devise, with Rails 8 Authentication as the primary comparator.

## Decision

We decided Devise is a capable and sufficient authentication gem that currently meets the needs for Digital Local Plans. We will initially authenticate through a standard manual user registration process picking from a defined list of Local Planning Authorities (pulled from the [GOV.UK Planning Data Platform](https://files.planning.data.gov.uk/dataset/local-authority)). 

We may enhance this approach in Beta with potential users receiving an invitation to register from an LPA admin or other approaches.

## Consequences

Devise can support changes in the authentication approach into Beta, e.g. the use of magic links, invitations to register, and other routes that may be taken.
