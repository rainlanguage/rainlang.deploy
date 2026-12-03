# Known false positives

Mutants that survive because no input can tell the mutated code from the
original.

| Mutant                                  | Site                                                       | Why it is equivalent                                                                                                      |
| --------------------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| U07: `unframe` allocates one extra word | `LibFramedPointers.sol` `unframe` `new bytes(chunks * 32)` | `unframe` sets the length word to `length` after copying, so the returned bytes are the same; only unused memory differs. |
