# Pilot resource proposal

On 2026-12-18, a host preflight observed 5,183,877,120 free bytes on the IP volume through Python `shutil.disk_usage`, and 2,221,367,296 available physical memory bytes of 16,357,158,912 total through the Windows `GlobalMemoryStatusEx` API. These are host observations. Compile time, peak process memory, waveform size and point count are unmeasured.

| Item | Proposed admission policy |
|---|---|
| Concurrency | One build or simulation job at a time. Limit native compile parallelism to one. |
| Disk | Recheck before each launch. Reserve a minimum 2 GiB free and a maximum 512 MiB of pilot output above that reserve. The 512 MiB figure is a proposed pilot cap pending measurement. Monitor output growth and terminate within the cap. |
| Memory | Recheck physical availability before admitting a build. Record peak process-tree working set if supported and label unavailable measurements. Do not increase concurrency without measured headroom. |
| Waveform | Retain one bounded waveform per priority case. Include both clocks, resets, port stimuli and outputs, and declared request/acknowledge toggle observations. Capture only the transaction or recovery window needed for the checkpoints. |
| Retention | Keep passing and failing logs, raw coverage, required waveforms, source hashes and replay commands. Estimate full-regression storage from observed pilot outputs before running the configuration matrix. |

Review the pilot cap at G1. Record accepted limits in the simulation workspace before execution.
