# machine

Use this package when you are writing an interpreter that runs a combinator program, such as a parser, as an explicit stack machine instead of through nested closures.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/machine", branch: "main")`
- `.product(name: "Machine", package: "machine")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Machine` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Machine

- `Machine` (enum)
- `Machine.Builder` (struct)
- `Machine.Capture` (enum)
- `Machine.Capture.Frozen` (struct)
- `Machine.Capture.ID` (struct)
- `Machine.Capture.Mode` (enum)
- `Machine.Capture.Mode.Reference` (enum)
- `Machine.Capture.Mode.Unchecked` (enum)
- `Machine.Capture.Slot` (struct)
- `Machine.Capture.Slot.ID` (struct)
- `Machine.Capture.Store` (struct)
- `Machine.Combine` (enum)
- `Machine.Combine.Erased` (struct)
- `Machine.Finalize` (enum)
- `Machine.Finalize.Array` (struct)
- `Machine.Frame` (enum)
- `Machine.Frame.Sequence` (enum)
- `Machine.Next` (enum)
- `Machine.Next.Erased` (struct)
- `Machine.Node` (enum)
- `Machine.Node.ID` (typealias)
- `Machine.Program` (struct)
- `Machine.Transform` (enum)
- `Machine.Transform.Erased` (struct)
- `Machine.Transform.Throwing` (struct)
- `Machine.Value` (struct)
- `Machine.Value.Arena` (struct)
- `Machine.Value.Handle` (struct)
