# Charter — <project name>

Written by the human. Every agent reads it first. Agents never edit it.

## Goal

<!-- 3 lines: what we build, for whom, what "good" looks like. -->

## Users

<!-- Each kind of user and what they come to do. -->

## Product rules

<!-- The rules the product must never break. One per line, checkable.
     Mark the ones whose break is critical with (critical). Example:
- (critical) A failed screening is never shown as "sent", and never says which answer failed.
- Every user-facing text exists in PT and EN. -->

## Out of scope

<!-- What we do not build now. -->

## Protected paths

<!-- Paths only a human changes. Also add each one to permissions.deny in .claude/settings.json,
     as "Edit(<path>)" and "Write(<path>)". -->
- CHARTER.md

## Stack and design

<!-- Stack in one line. Where the design tokens and the design links live. UI languages. -->

## Personas

<!-- For the candidate agent. One line each: name, device, what they want, how they behave. -->

## Autonomy

- max_assumed: 5      <!-- more assumed rows than this in one epic → the orchestrator stops and asks -->
- tracker: none       <!-- or: linear (then the product file is the board, see factory-ai README) -->
- pr_reviewer: none   <!-- or: coderabbit -->
