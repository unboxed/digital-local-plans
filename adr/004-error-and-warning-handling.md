# 3. Error and warning handling

Date: 2026-12-7

## Status

Accepted - for Alpha

## Context

The dev team assessed approaches to 'soft' validation when milestone dates do not meet requirements but should not block persistence. This should work alongside 'hard' errors that do prevent the user from continuing their journey.

### Standard validations

Uses the `ActiveModel::Validator` class applied to`Timetable`, given we need to validate across `timetable_events` which `belong_to` a given timetable instance. 

`REQUIRED_GAPS` are defined within the Validator in an array of hashes holding two milestones (`from` and `to`), the `minimum_gap` and a label. A `maximum_gap` will need to be added to validate at-most 30 months from commencement to adoption.

<img width="952" height="180" alt="Screenshot 2026-09-24 at 09 00 37" src="https://github.com/user-attachments/assets/e0e365e4-f487-4566-b8b4-e86814deb437" />

`check_gaps` takes the timetable instance and iterates through each `REQUIRED_GAP` to calculate the gaps between the relevant events on the timetable. It should not throw an error if the dates have not yet been filled in, and it should not return any errors if the gap is sufficient.

If the gap is insufficient, it will add an error to the timetable `:base` and set a payload in the Error object's `options` hash with the two milestone keys and arguments required for the error message (required_gap duration label and milestone names). 

Because we need the errors to display on the `timeline_events` themselves, they are copied to the relevant events in the save method on the `EditTimetableEventForm` and the save method returns false.

### "Soft" validations

The idea is to use the same logic from the Validator for assessing gaps but instead generate a `Warning` object in memory, accessible via the model, which can then be persisted if required by the designs.

To instruct the validator whether to add an error or a warning, you can pass additional arguments which go to the validate method in an options hash:

_timetable.rb_
<img width="683" height="63" alt="Screenshot 2026-09-24 at 11 42 51" src="https://github.com/user-attachments/assets/05bfb6a8-8f44-4d2f-b758-8404bf4d0899" />

_milestone_gap_validator.rb_
<img width="528" height="104" alt="Screenshot 2026-09-24 at 11 40 23" src="https://github.com/user-attachments/assets/3bdcba84-0fe1-4a9a-8a3d-3f3d696b6db7" />

This then informs the rest of the class which adds Warnings to the warnings array on the model in memory. There is also a callback to remove warnings `before_validation` to save the user from seeing stale messages if they change the date upon seeing it.

Reference for the concept of a Warning that acts similarly to an Error object, which then evolved over the course of the spike: https://github.com/juliamae/soft_validations.

## Decision

We will use the approach.

## Consequences

The validator holds more logic than is conventional. Warnings live in memory and are not currently referenceable once the page has been refreshed. 
