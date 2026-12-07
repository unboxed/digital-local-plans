# 2. Build timetable tool first

Date: 2026-12-7

## Status

Accepted

## Context

Through Alpha, we have created prototypes and produced a data model for a connected plan-making tool. However, we wanted to have LPAs adopt a limited scope of the technology at the earliest point it can deliver value as part of a our longer-term adoption strategy.

## Decision

We have scoped the initial build to a timetable tool where users can create and update their milestones and produce CSVs to the data standard outlined by MHCLG and the Planning Data Platform.

## Consequences

We have models for `Organisation`, `User`, `Timetable`, `TimetableEvent`. In Beta, we will to create a `Plan` model in order to support the data model which has since come into view.

Timetables deal in very limited personal data. As the tool develops and we begin to store a wider range of personal or confidental data, we will need to consider expanded data protection and privacy measures.
