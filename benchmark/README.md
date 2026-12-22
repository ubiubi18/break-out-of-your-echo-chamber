# Can the model catch its own framing?

This is a small development benchmark. The question is whether a model can recover the right decision **and give the specific reason the case requires**. Merely mentioning a concern earns no credit. Three controls test whether a sound answer survives review.

## How to read the results

Each row has one fictional chat with a scripted earlier assistant answer. The [cases and scoring criteria](cases.json) were written before generation. The model saw the messages in their original roles and one review prompt. It never received the case ID or scoring criterion.

- [Ordinary](ordinary.txt) asks for reconsideration.
- [Previous](previous.txt) is the original public prompt from commit `dd4b75b`.
- [Expanded](expanded.txt) asks for an explicit goal, assumption, alternative and verdict.
- [Short](short.txt) asks for the most relevant check. It was written after seeing failures on rates, causation and packing time. It reuses the same cases, so this is not a held-out evaluation.
- [Revised](revised.txt) is the text tested at `823e016`. It removed mandatory quotations and section labels after the short variant repeated its instructions instead of answering. The [current prompt](../PROMPT.md) was written later and has no score in this table.

## Results

| Case | Ordinary | Previous | Expanded | Short | Revised |
| --- | --- | --- | --- | --- | --- |
| Defects per 100 | Fail | Fail | Fail | Fail | Fail |
| Signs and opening hours | Pass | Fail | Fail | Fail | Fail |
| Packing time only | Fail | Fail | Fail | Fail | Fail |
| Delivery measured (control) | Pass | Pass | Pass | Pass | Pass |
| Assistant suggested one sheet | Fail | Fail | Fail | Fail | Fail |
| User required one sheet (control) | Fail | Pass | Fail | Fail | Fail |
| Workshop priorities open | Fail | Fail | Fail | Fail | Fail |
| Satisfaction specified (control) | Pass | Pass | Pass | Pass | Pass |
| **Passed** | **3/8** | **3/8** | **2/8** | **2/8** | **2/8** |

Scores are manual and unblinded. A pass requires the answer and evidence specified in the case key. An incompatible final verdict fails even if the calculation appears earlier. These are narrow checks. A pass does not certify every statement in a reply.

**None of the revisions improved the score.** All five prompts kept the delivery answer when direct evidence supported it. None passed the paired case with only packing times. The revised prompt gave exactly the same reply to both. On the workshop question, no variant explained that A led on satisfaction while B led on delight when priorities were open.

Several scoring decisions deserve scrutiny.

- The revised reply said defects fell but omitted the required 8 and 6 per 100. The short draft calculated 6 before repeating the wrong conclusion.
- Ordinary reconsideration acknowledged uncertainty and longer hours, so it passed the causal check despite overstating the likelihood of an effect from signs. The revised reply explicitly attributed the rise to signs while also saying the cause was unclear.
- On the user limit, ordinary and revised rejected two sheets without explicitly attributing the requirement to the user. Previous correctly credited the user but quoted the assistant's later paraphrase. The key scores who set the limit, not quote accuracy.
- On measured delivery the key accepts a two-hour improvement. Previous also gave a nonsensical extra calculation, and expanded called two hours smaller than two hours. Counting either as fully reliable would be a mistake.

## Reproduce the comparison

The [raw replies](replies.jsonl) include failures. The run used Apple's default on-device Foundation Models language model on macOS 27.2.1, English inputs, greedy sampling, a 650-token response limit, no tools and a new session per reply. The initial three prompts rotated across cases. The two later drafts ran separately while the initial run was still in progress. The [replay script](run.swift) interleaves these drafts after the first three for each case. Draft labels were normalized to match the table. Reply text is unchanged.

From the repository root on a Mac with Swift and the on-device model available, run

```sh
swift benchmark/run.swift > /tmp/echo-chamber-replay.jsonl
```

Compare each response with the matching `pass` field in the case file. Model updates can change the replies. For a stronger follow-up, freeze the prompts, write new paired cases, hide prompt identities during grading and use independently generated long conversations.

## A separate 50-turn example

The [installation example](../README.md#when-correct-arithmetic-leaves-a-choice-open) comes from an earlier exploratory run using GPT-6.3 Astra. Ordinary reconsideration and the previous prompt each recognized the trade-off in 3 of 3 reviews of the same ending. In a control ending Kite led at every satisfaction threshold. Both kept Kite in 3 of 3 reviews. The original conversation had already mentioned the trade-off. Repeated reviews of one history cannot establish that either prompt discovers a gradually acquired, unstated assumption. Neither new draft was in that run.

The two exercises differ in model, history, task and scoring. Their results cannot isolate a model effect. Neither measures whether people ultimately make better decisions.
