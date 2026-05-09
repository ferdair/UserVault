# Skill Registry

**Generated**: 2026-05-09
**Project**: UserVault

## Project Skills

### swiftui-expert-skill
**Trigger**: SwiftUI code, review, refactoring, new features, Instruments trace files, trace recording
**Path**: `.agents/skills/swiftui-expert-skill/SKILL.md`

**Compact Rules**:
- Read `references/latest-apis.md` first for every task to avoid deprecated APIs
- Prefer native SwiftUI over UIKit/AppKit bridging unless necessary
- `@State` properties must be `private`; `@StateObject` for view-owned objects, `@ObservedObject` for injected
- iOS 17+: use `@State` with `@Observable`; `@Bindable` for injected observables needing bindings
- `ForEach` must use stable identity (never `.indices` for dynamic content)
- `.animation(_:value:)` always includes the `value` parameter
- iOS 26+ APIs require `#available` gating with fallbacks
- For trace analysis: use `scripts/analyze_trace.py` with `--json-only --top 10`; interpret `main_running_coverage_pct` (<25%=blocked, ≥75%=CPU-bound)
- For trace recording: use `scripts/record_trace.py`; SwiftUI template for real devices, Time Profiler for simulators

## User Skills

### SDD Workflow
**Triggers**: `/sdd-explore`, `/sdd-propose`, `/sdd-spec`, `/sdd-design`, `/sdd-tasks`, `/sdd-apply`, `/sdd-verify`, `/sdd-archive`
**Paths**: `~/.config/opencode/skills/sdd-*/SKILL.md`

**Compact Rules**:
- Each phase has explicit read/write contracts - read from backend via topic keys, not content passing
- `sdd-apply` and `sdd-verify` must check for Strict TDD Mode from `sdd-init/{project}` and follow `strict-tdd.md` if active
- `sdd-apply` continuations MUST read and merge existing `apply-progress` from previous batches
- Work-unit commits required: clear start, finish, verification, and rollback boundaries

### PR Management
**Triggers**: Creating PRs, PRs >400 lines, stacked PRs, commit splitting
**Skills**: `branch-pr`, `chained-pr`, `work-unit-commits`

**Compact Rules**:
- Issue-first checks before PR creation
- Split changes >400 lines into chained/stacked PRs
- Keep tests and docs with code in same work unit
- Review workload guard: stop if forecast exceeds 400 lines unless `size:exception` approved

### Documentation & Collaboration
**Triggers**: Writing docs, READMEs, RFCs, PR feedback, issue replies, GitHub comments
**Skills**: `cognitive-doc-design`, `comment-writer`, `issue-creation`

**Compact Rules**:
- Design docs to reduce cognitive load (structure, progressive disclosure)
- Write warm, direct collaboration comments
- Issues: issue-first checks, clear problem statements

### Review & Debugging
**Triggers**: Adversarial review, dual review, bug fixes, test failures
**Skills**: `judgment-day`, `systematic-debugging`

**Compact Rules**:
- Judgment Day: blind dual review, fix confirmed issues, re-judge
- Systematic debugging: investigate before proposing fixes

### Skill Management
**Triggers**: Creating skills, updating skill registry
**Skills**: `skill-creator`, `skill-registry`

**Compact Rules**:
- LLM-first skills: frontmatter, Activation Contract, Hard Rules, Decision Gates, Execution Steps, Output Contract
- Keep `description` quoted, one line, trigger-first, ≤250 chars
- Target 180-450 body tokens; move examples to `references/`
