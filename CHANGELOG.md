# Changelog

Release notes for the Flight Assessment of Risk Tool. The version headings are what
`Scripts/release-notes.sh` reads and what the Release workflow writes into App Store Connect's
"What's New" — so a heading is `## <version>`, matching the tag exactly.

Write the entries to survive both renderings. The changelog is read as Markdown here and as plain
text on the store, where the field shows whatever it is given verbatim: a line that only makes
sense with its formatting will read badly in one of the two places.

Versions before 1.4 predate this file; their notes live only on App Store Connect.

## 2.0.2

- Flight ART asks once for your age range, as California law requires. It doesn't use or keep your answer.

## 2.0.1

- Unfolding iPhone Duo or resizing the window on iPad keeps you on the tab you were using, instead
  of returning you to Pilot.

- The results dial fits short screens, such as an iPhone in landscape or iPhone Duo's outer display,
  without running over the risk level, and the score stays inside the dial.

- On large screens, such as iPhone Duo's inner display, the score, risk level and explanation stay
  together in the middle of the Results screen.

- A web page you open from About stays open when you fold or unfold iPhone Duo or resize the window
  on iPad.

- The score badge stays on one line once the score reaches two digits.

- The link to the FAA Safety Team's Flight Risk Assessment Tool works again.

## 2.0

- This version requires iOS 27, iPadOS 27, macOS 27 or visionOS 27. If you are staying on
  version 26 of your operating system for now, keep using FART 1.4.1 — it remains available and
  keeps working. Nothing about your saved pilot profile or your assessments changes.

## 1.4.1

- VoiceOver now says what each setting on the Pilot Profile screen controls. The rating, hours,
  ceiling and visibility pickers used to read out only their selected value, leaving you to work
  out which setting you had landed on.

## 1.4

- Share your finished assessment as a one-page PDF. A new Share button on the Results screen brings
  the printable FRAT report — until now a Mac-only feature — to iPhone and iPad.

- VoiceOver now reads the results dial as a single instrument, speaking the score together with its
  risk level instead of an unlabeled number followed by "PTS."

- Printing or exporting a report on Mac now tells you when rendering fails instead of doing nothing.
