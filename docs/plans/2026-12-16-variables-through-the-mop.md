# Variables through the MOP: scalars are containers

**Origin:** perigrin, 2026-12-16. Approved from the design page "Variables
through the MOP". This extends
`2026-11-15-perls-special-hashes-have-mop-metaobjects.md` from arrays and
hashes to scalars and to lexical scopes. Things perigrin said:

- "SSA for unaliased names, a MOP load/store call for package variables."
- "They become package variables whose load runs a hook, just as perl does
  it. They have a custom MOP" (on `$!` and `$$`).
- "Magic is like tie it's just a metaclass swap to a custom metaclass."
- "Scalars are containers like Array and Hash."
- "DualVar doesn't need a Slot tag it's a complex type (like slot itself).
  Or string."
- "Scope object would allow guard to work as well as DESTROY."
- "Inlining stays an optimization done by a future optimizing pass."
- "Shouldn't the class names be the English.pm names?" Yes.
- On reaching getpid: "Chalk::Native but like an FFI"; the C functor kept as data.
- On `$< = ...`: "Give the functor arguments and do the full STORE."

## The model

| Variable | Lowered as |
|---|---|
| Unaliased lexical | An SSA value with no memory, as today. |
| Captured lexical (a closure reaches it) | A slot of the block's `Chalk::MOP::Scope`. |
| Package variable | `mop_load` / `mop_store` on the slot. Its metaclass decides what that does: Plain, Tied, Errno (`$!`), Pid (`$$`), Env (`%ENV`). |

## Decisions

1. **The rule.** Every package-variable access lowers to a MOP load or
   store. Specials such as `$!`, `$$` and `%ENV` are package variables in
   `main::` with a built-in custom metaclass. They are not hand-written
   cases.
   A punctuation variable's metaclass takes its English.pm name:
   `Chalk::Impl::PROCESS_ID` (`$$`), `Chalk::Impl::REAL_USER_ID` (`$<`),
   `Chalk::Impl::OS_ERROR` (`$!`).
7. **A metaclass reaches the system through the C functor.** It is
   `Chalk::Native`, perigrin's Functor::FFI proposal held as data until
   chalk parses `functor`: `functor C :attach(libc) { sub getpid() Int32; ... }`.
   T2 lowers a call of `Chalk::Native::NAME` to a direct call of the C
   function. Each function must be one the runtime declares.
2. **Scalars are containers like Array and Hash.** A scalar gets a `%Meta`
   (fetch and store, plus a datum), the way `%Array` has one. A tie swaps
   the metaobject. Magic is the same swap, to a built-in metaclass. A
   special variable's metaobject is a MOP object, not a tie, so `tied $!`
   stays false, as `tied %SIG` does.
   **The layout (perigrin, 2026-12-16: "%Scalar is fine"):** every scalar
   container is a `%Scalar = { %Slot, %Meta* }`, references included. A
   null meta is a plain scalar. Heap cells, `my` slots, package globals
   (named by an alias of the slot), the read-only literal pool and `$@`'s
   runtime cell all take it; a `%Slot*` still points at the slot, so the
   meta is beside it. `t2_mop_load` / `t2_mop_store` read the slot where the
   meta is null and call its vtable (0 fetch, 1 store) where it is not.
3. **No wire change in phase 1.** B::SoN already sends package reads
   (`EntryDef` with package, symbol and `mem_in`) and stores. Chalk decides
   how to lower them. Any wire change needs perigrin first.
4. **A dualvar is its own complex type, not a Slot tag.** It is a number
   and a string side by side, as `%Slot` and `%Str` are complex types.
   `$!` loads as one. A numeric use takes the number; a string use takes
   the message. Until the type lands, `$!` read as anything but a string
   stays refused.
5. **Inlining is a later optimizing pass.** Lowering always emits the MOP
   call. Nothing inlines until that pass exists.
6. **Captured lexicals live in a `Chalk::MOP::Scope`.** There is one Scope
   object per block entry, as V8's Context. It holds only the variables a
   closure captures. A loop body gets a fresh Scope each iteration, which
   gives Perl's fresh `my` per iteration. The per-variable cells go.
   Leaving a scope is a MOP event that drops the Scope's references. A
   guard object's DESTROY then runs at block exit, where perl runs it.
   This is the path to lifting chalk's DESTROY refusal.

## Today against the model

| Access | Chalk today | The model |
|---|---|---|
| `our $x` / `$Pkg::x` | A direct load or store of the LLVM global `@g_Pkg::x` | A MOP call on the slot |
| `$!` | Special case `ErrnoStr`, string use only | Errno metaclass. Load gives errno as a dualvar; store sets errno. |
| `$$` | Special case `Pid` | Pid metaclass. Load gives the process id; a store is refused by name. |
| `$<` | Special case `Uid` | A metaclass like Pid |
| `%ENV`, `$0` | Partly refused | A metaclass each, added as the self-host files need them |
| `tie $x` | Refused. Containers have it (`t2_tie_call`). | The same swap as for containers. The scalar's metaobject entries call FETCH and STORE. |
| `local $x` | Saves and restores the global | Saves and restores the slot's value and its metaclass |
| Captured lexicals | One memory cell per variable | Slots of the block's Scope. Scope exit releases them. |

## When the future optimizing pass may inline a MOP call

This is the same idea as C2's per-field alias classes, or as devirtualizing
a call. A slot is **proven plain** when the whole program, its followed
modules included, has none of these for that name:

- a `tie` or `untie` of it, or any `tie` whose target the compiler can't see;
- a glob assignment (`*x = ...`), or a stash store or delete;
- a symbolic reference, a string `eval` or a `do FILE` anywhere (any one of
  these makes every slot unproven);
- a reference to the slot passed to code the compiler can't see.

A slot with a built-in metaclass, such as `$!`, inlines to its own hook,
under the same conditions. `_stash_changes` already asks "may anything
change `%main::`?" for the whole program. The pass would ask the same
question for each slot instead of each stash.

## How it orders with memory

A MOP load reads a memory version, and a MOP store makes a new one. A call
through a slot that isn't proven plain is treated as an unknown call,
because FETCH can run any code. Since producer `9034f3e4`, every world
write (`mkdir`, `unlink`, `open`, ...) is a memory version too. So a `$!`
load after a `mkdir` is ordered after it, with no special rule for errno.

## Phases

1. **Specials as metaclasses.** Move `$!`, `$$`, `$<` and `%ENV` from
   `special_scalar` into metaclass records with a load hook and a store
   hook. Behaviour stays the same.
2. **The MOP call for package variables.** Every package access goes
   through the slot's metaclass as a call. The census and corpus-gate must
   not lose a case to it. Code is slower until the optimizing pass comes.
   *Done for package scalars and the special scalars (chalk d01c21009,
   c35aca131): a special's metaobject is its Impl object, its vtable
   FETCH and STORE. Package arrays and hashes go through their `%Meta`
   already.*
3. **Tie.** Add the Tied metaclass, with `tie` and `untie` as the swap.
   *Deferred (perigrin, 2026-12-16: "Stash, resume ratchet"): nothing in
   chalk ties a scalar, and a tie of a package scalar stays refused by
   name. The work is in a chalk stash (runtime `@t2_vt_tiescalar`,
   ScalarTieBind/ScalarTied/ScalarUntie, a 7-case test). What blocks it:
   the wire gives `"$g $g"` one EntryDef read, so chalk would FETCH once
   where perl FETCHes twice. The fix is a wire change: each read of a
   package scalar a `tie` names becomes its own pinned EntryDef (control
   chain, memory version after), so the read goes through the metaobject
   and untie keeps the last value fetched.*
4. **Scope objects.** Captured lexicals move from per-variable cells into a
   `Chalk::MOP::Scope` per block entry, with a scope-exit hook. DESTROY and
   guards then run at scope exit.
   *Deferred with DESTROY (perigrin, 2026-12-16: "Scopes now, DESTROY
   later", then "Keep it lazy"): B::SoN keeps its lazy cells (MakeCell at
   the closure). Its one wrong-or-refused case, a closure made each pass
   over a renewed `my`, is fixed by MakeCell fresh_each_pass (producer
   cebe390e, chalk 4e014272d). ScopeEnter / ScopeLeave (approved as a wire
   change) wait until DESTROY is scheduled: nothing reads a scope exit
   before then.*

## Risks

- **Code size and speed:** every package access is a call until the
  optimizing pass exists. Not measured yet.
- **Where the metaobject lives at run time:** a `%Meta` pointer beside each
  package scalar, as `%Array` carries one.
- **Name collisions:** global names like `my::` and `bind::` could collide
  with a package called `my`. This is separate from the MOP, but it touches
  the same naming code.
