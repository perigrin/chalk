# ABOUTME: RED tests for 4 latent LLVM-lowering bugs (R2-reopen I-A..I-D).
# ABOUTME: Each subtest exposes one latent bug; all must be GREEN after the fixes.
use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
our $TODO;
use Chalk::CodeGen::Harness::Rooted qw(rooted);

use Chalk::IR::NodeFactory;
use Chalk::Target::LLVM;

use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;


# Helper: write .ll to a temp file and run lli; return stdout (chomped).
# Returns undef if lli exits non-zero (invalid IR).
sub run_ll {
    my ($ll) = @_;
    require Chalk::Test::Temp;
    my ($fh, $tmpfile) = Chalk::Test::Temp->file('.ll');
    print $fh $ll;
    close $fh;
    my $out = `$LLI $tmpfile 2>/dev/null`;
    return undef if $?;
    chomp $out;
    return $out;
}

# Helper: run lli and return exit status (0 = valid IR, non-zero = invalid/error).
sub ll_exit_code {
    my ($ll) = @_;
    require Chalk::Test::Temp;
    my ($fh, $tmpfile) = Chalk::Test::Temp->file('.ll');
    print $fh $ll;
    close $fh;
    `$LLI $tmpfile 2>/dev/null`;
    return $?;
}

sub _mk { Chalk::IR::NodeFactory->new }

# Observe a value the way a program does: PRINT it, then return undef. A
# program's observable contract is stdout plus exit status; it has no side
# channel that hands a value back to a harness. The Print is appended AFTER
# the graph's last existing effect so any ordering under test is preserved.
sub print_and_return {
    my ($f, $value, $last_effect) = @_;

    # Print takes a Str, so a non-Str value is bridged with an explicit
    # Coerce -- the same node a source program's producer inserts.
    my $arg  = $value;
    my $repr = $value->stamp ? $value->stamp->name : undef;
    if (!defined $repr || $repr ne 'Str') {
        $arg = $f->make('Coerce', inputs => [$value],
            from_repr => $repr, to_repr => 'Str');
        $arg->set_stamp( Chalk::MOP::Type->named('Str') );
    }

    my $print = $f->make('Print', inputs => [$arg]);
    $print->set_control_in($last_effect // $f->make_cfg('Start'));

    my $undef = $f->make('Constant', value => undef, const_type => 'undef');
    $undef->set_stamp( Chalk::MOP::Type->named('Undef') );
    my $ret = $f->make_cfg('Return', inputs => [$undef]);
    $ret->set_control_in($print);
    return $ret;
}

# ---------------------------------------------------------------------------
# I-A: cache poisoning in _lower_subscript (ArrayRef case)
#
# One ArrayRef node is used as BOTH a Subscript container AND a PostfixDeref
# input.  After Subscript runs, cache{id} holds %Array* instead of i8*.
# A subsequent lower_value on the SAME ArrayRef node returns %Array* from
# cache, and _lower_array_deref then emits:
#   bitcast i8* %Array* to %Array*   <- LLVM type error
#
# Equivalent Perl shape: my $r=[10,20,30]; my $x=$r->[0]; my @v=@$r; $x+scalar(@v)
# Both $r->[0] (Subscript) and @$r (PostfixDeref) use the same ArrayRef node.
# After fix: lli must accept the .ll and return Int:30 (10 + 20 = subscript[0]=10;
# length(@$r)=3; but we just test subscript then deref-length: 10 + 3 = 13 is
# not interesting — instead we do $r->[1] + scalar(@$r): 20 + 3 = 23).
# ---------------------------------------------------------------------------
subtest 'I-A: ArrayRef node used as Subscript container AND PostfixDeref input' => sub {
    my $f = _mk();

    # Build ArrayRef(10, 20, 30)
    my $c10 = $f->make('Constant', value => '10', const_type => 'integer');
    $c10->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c20 = $f->make('Constant', value => '20', const_type => 'integer');
    $c20->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c30 = $f->make('Constant', value => '30', const_type => 'integer');
    $c30->set_stamp( Chalk::MOP::Type->named('Int') );

    my $arr = $f->make('ArrayLiteral', inputs => [$c10, $c20, $c30]);
    $arr->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Consumer 1: Subscript($arr, 1) -> Int:20
    my $idx1 = $f->make('Constant', value => '1', const_type => 'integer');
    $idx1->set_stamp( Chalk::MOP::Type->named('Int') );
    my $elem = $f->make('Subscript', inputs => [$arr, $idx1]);
    $elem->set_stamp( Chalk::MOP::Type->named('Int') );

    # Consumer 2: PostfixDeref(@, $arr) -> Array; Length -> Int:3
    # (Same $arr node as Consumer 1 — this is the poison trigger)
    my $deref = $f->make('PostfixDeref', inputs => [$arr], sigil => '@');
    $deref->set_stamp( Chalk::MOP::Type->named('Array') );
    my $len = $f->make('Length', inputs => [$deref]);
    $len->set_stamp( Chalk::MOP::Type->named('Int') );

    # Result: elem(=20) + len(=3) = 23
    my $sum = $f->make('Add', inputs => [$elem, $len]);
    $sum->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = print_and_return($f, $sum);

    my $ll;
    eval { $ll = Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!$@, "I-A lower() does not die: $@") or diag("error: $@");
    diag("I-A .ll snippet:\n" . substr($ll // '', 0, 800)) unless defined $ll;

    SKIP: {
        skip "I-A lowering failed, cannot run lli", 2 unless defined $ll;

        my $ec = ll_exit_code($ll);
        is($ec, 0, 'I-A .ll is valid LLVM IR (lli exit 0)')
            or diag("I-A LLVM IR was invalid (cache poisoning bug):\n$ll");

        my $out = run_ll($ll);
        is($out, '23', "I-A lli output is 23 (20+3)");
    }

    done_testing;
};

# ---------------------------------------------------------------------------
# I-A (HashRef variant): same cache-poisoning bug for HashRef/Hash* path.
#
# One HashRef node is used as BOTH a Subscript container AND a PostfixDeref
# input.  After Subscript, cache{id} holds %Hash*; subsequent lower_value
# returns %Hash*, and _lower_hash_deref emits:
#   bitcast i8* %Hash* to %Hash*    <- LLVM type error
# ---------------------------------------------------------------------------
subtest 'I-A(Hash): HashRef node used as Subscript container AND PostfixDeref input' => sub {
    my $f = _mk();

    my $ka = $f->make('Constant', value => 'x', const_type => 'string');
    $ka->set_stamp( Chalk::MOP::Type->named('Str') );
    my $v7 = $f->make('Constant', value => '7', const_type => 'integer');
    $v7->set_stamp( Chalk::MOP::Type->named('Int') );
    my $kb = $f->make('Constant', value => 'y', const_type => 'string');
    $kb->set_stamp( Chalk::MOP::Type->named('Str') );
    my $v8 = $f->make('Constant', value => '8', const_type => 'integer');
    $v8->set_stamp( Chalk::MOP::Type->named('Int') );

    # One HashRef node, used twice
    my $hash = $f->make('HashLiteral', inputs => [$ka, $v7, $kb, $v8]);
    $hash->set_stamp( Chalk::MOP::Type->named('HashRef') );

    # Consumer 1: Subscript($hash, "x") -> Int:7
    my $lk = $f->make('Constant', value => 'x', const_type => 'string');
    $lk->set_stamp( Chalk::MOP::Type->named('Str') );
    my $elem = $f->make('Subscript', inputs => [$hash, $lk]);
    $elem->set_kind('hash');   # (a hash subscript, as B::SoN marks it)
    $elem->set_stamp( Chalk::MOP::Type->named('Int') );

    # Consumer 2: PostfixDeref(%, $hash) -> Hash; Subscript("y") -> Int:8
    # (Same $hash node — poison trigger)
    my $deref = $f->make('PostfixDeref', inputs => [$hash], sigil => '%');
    $deref->set_stamp( Chalk::MOP::Type->named('Hash') );
    my $lk2 = $f->make('Constant', value => 'y', const_type => 'string');
    $lk2->set_stamp( Chalk::MOP::Type->named('Str') );
    my $elem2 = $f->make('Subscript', inputs => [$deref, $lk2]);
    $elem2->set_kind('hash');   # (a hash subscript, as B::SoN marks it)
    $elem2->set_stamp( Chalk::MOP::Type->named('Int') );

    # Result: 7 + 8 = 15
    my $sum = $f->make('Add', inputs => [$elem, $elem2]);
    $sum->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = print_and_return($f, $sum);

    my $ll;
    eval { $ll = Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!$@, "I-A(Hash) lower() does not die: $@") or diag("error: $@");

    SKIP: {
        skip "I-A(Hash) lowering failed, cannot run lli", 2 unless defined $ll;

        my $ec = ll_exit_code($ll);
        is($ec, 0, 'I-A(Hash) .ll is valid LLVM IR (lli exit 0)')
            or diag("I-A(Hash) LLVM IR was invalid (cache poisoning bug):\n$ll");

        my $out = run_ll($ll);
        is($out, '15', "I-A(Hash) lli output is 15 (7+8)");
    }

    done_testing;
};

# ---------------------------------------------------------------------------
# I-B: missing ptrtoint guard in Assign(Array-lvalue) when rhs is ArrayRef.
#
# Assign(Subscript(outerArr, idx), innerRef) where innerRef is an ArrayRef.
# Without the ptrtoint guard, emits: store i64 i8* ...   <- LLVM type error
# After fix: lli accepts the .ll; we verify by returning the inner array's length
# via a round-trip (subscript the slot back, deref, Length = 3).
# ---------------------------------------------------------------------------
subtest 'I-B(Array-lvalue): Assign stores ArrayRef value -> ptrtoint needed' => sub {
    my $f = _mk();

    # Outer array: 3 zero-slots initially (we will overwrite slot 0)
    my $z0 = $f->make('Constant', value => '0', const_type => 'integer');
    $z0->set_stamp( Chalk::MOP::Type->named('Int') );
    my $z1 = $f->make('Constant', value => '0', const_type => 'integer');
    $z1->set_stamp( Chalk::MOP::Type->named('Int') );
    my $z2 = $f->make('Constant', value => '0', const_type => 'integer');
    $z2->set_stamp( Chalk::MOP::Type->named('Int') );
    my $outer = $f->make('ArrayLiteral', inputs => [$z0, $z1, $z2]);
    $outer->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Inner array ref: [5, 6, 7]
    my $c5 = $f->make('Constant', value => '5', const_type => 'integer');
    $c5->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c6 = $f->make('Constant', value => '6', const_type => 'integer');
    $c6->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c7 = $f->make('Constant', value => '7', const_type => 'integer');
    $c7->set_stamp( Chalk::MOP::Type->named('Int') );
    my $inner = $f->make('ArrayLiteral', inputs => [$c5, $c6, $c7]);
    $inner->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Subscript lvalue: $outer[0]
    my $idx0 = $f->make('Constant', value => '0', const_type => 'integer');
    $idx0->set_stamp( Chalk::MOP::Type->named('Int') );
    my $lval = $f->make('Subscript', inputs => [$outer, $idx0]);
    $lval->set_stamp( Chalk::MOP::Type->named('ArrayRef') );  # storing an ArrayRef

    # Assign: $outer[0] = $inner (storing i8* ref -> needs ptrtoint to i64).
    # Assign returns the rhs value (the ArrayRef i8* pointer).
    my $asgn = $f->make('Assign', inputs => [$lval, $inner]);
    $asgn->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Length(Assign(...)) — Assign returns rhs (ArrayRef), Length reads its len=3.
    # This forces Assign to be in the return data path so the store is emitted.
    my $asgn_len = $f->make('Length', inputs => [$asgn]);
    $asgn_len->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = print_and_return($f, $asgn_len);

    my $ll;
    # T2 REFUSES IT, by its reason (only the retired fallback lowered this
    # graph): refused by name, never lowered wrong.
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!defined $t2_ll, 'T2 lowers no module for it');
    like($@, qr/GAP: T2: out of its slices \(\QAssign\E\)/, "refused by T2's reason");
};

# ---------------------------------------------------------------------------
# I-B (HashRef value) — V1+V2+V3 combined: round-trip a ref through a hash slot.
#
# This pins THREE findings end-to-end (the prior version of this test was
# VACUOUS — V3 review: it wired Return to Length(inner) directly, so the hash
# was never read back and neither guard was exercised):
#   V1: the HashRef value store (_lower_hash_ref) must ptrtoint a ref-typed
#       value (ArrayRef/HashRef) before `store i64`, else `store i64 i8*` is
#       invalid IR.
#   V2: reading a ref-valued slot back out via Subscript on a Hash/HashRef
#       must inttoptr the i64 payload to i8* (the `ArrayRef||HashRef` result
#       branch _lower_hash_read was missing — it returned i1, not i8*).
#
# Shape: my %h = ("k" => [1,2]); scalar $h{"k"}->@*  -> 2
#   HashRef("k" => innerArrayRef)  (V1: store the ref)
#   Subscript(%h, "k")             (V2: read the ref back, repr ArrayRef)
#   Length(...)                    -> Int:2
# ---------------------------------------------------------------------------
subtest 'I-B(HashRef-value): ref stored in hash slot + read back -> ptrtoint/inttoptr' => sub {
    my $f = _mk();

    # Inner array: [1, 2]
    my $c1 = $f->make('Constant', value => '1', const_type => 'integer');
    $c1->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c2 = $f->make('Constant', value => '2', const_type => 'integer');
    $c2->set_stamp( Chalk::MOP::Type->named('Int') );
    my $inner = $f->make('ArrayLiteral', inputs => [$c1, $c2]);
    $inner->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Hash: { "k" => $inner }  -- value is ArrayRef (i8*) (V1: store needs ptrtoint)
    my $key = $f->make('Constant', value => 'k', const_type => 'string');
    $key->set_stamp( Chalk::MOP::Type->named('Str') );

    my $hash = $f->make('HashLiteral', inputs => [$key, $inner]);
    $hash->set_stamp( Chalk::MOP::Type->named('HashRef') );

    # Read the ref back OUT of the hash slot (V2: read needs inttoptr).
    my $key2 = $f->make('Constant', value => 'k', const_type => 'string');
    $key2->set_stamp( Chalk::MOP::Type->named('Str') );
    my $got = $f->make('Subscript', inputs => [$hash, $key2]);
    $got->set_kind('hash');   # (a hash subscript, as B::SoN marks it)
    $got->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Length of the read-back ref = 2.
    my $got_len = $f->make('Length', inputs => [$got]);
    $got_len->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = print_and_return($f, $got_len);

    my $ll;
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    is(defined $t2_ll ? run_ll($t2_ll) : $@, '2', 'the length of the array read back');
};

# ---------------------------------------------------------------------------
# V1: hash element-store (Assign over a Hash Subscript-lvalue) of a ref value
# lacks the ptrtoint guard the array-lvalue branch has.  _lower_assign's
# hash-lvalue branch emits `store i64 $rhs_ref` at the matched-key update block
# with NO ptrtoint when $rhs is ArrayRef/HashRef -> `store i64 i8*` invalid IR.
#
# Shape: my %h = ("k" => 0); $h{"k"} = [1,2]; scalar $h{"k"}->@*  -> 2
#   HashRef("k" => 0)                       (existing key, Int value)
#   Assign(Subscript(%h,"k"), innerArrayRef) (V1: element-store the ref)
#   Length(Subscript(%h,"k"))                (V2 read branch: inttoptr)
# After fix: lli accepts and returns Int:2.
# ---------------------------------------------------------------------------
subtest 'V1: hash element-store of a ref value -> ptrtoint guard' => sub {
    my $f = _mk();

    # Hash: { "k" => 0 }  (Int placeholder so the key exists for the update scan)
    my $key = $f->make('Constant', value => 'k', const_type => 'string');
    $key->set_stamp( Chalk::MOP::Type->named('Str') );
    my $zero = $f->make('Constant', value => '0', const_type => 'integer');
    $zero->set_stamp( Chalk::MOP::Type->named('Int') );
    my $hash = $f->make('HashLiteral', inputs => [$key, $zero]);
    $hash->set_stamp( Chalk::MOP::Type->named('HashRef') );

    # Inner array: [1, 2]
    my $c1 = $f->make('Constant', value => '1', const_type => 'integer');
    $c1->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c2 = $f->make('Constant', value => '2', const_type => 'integer');
    $c2->set_stamp( Chalk::MOP::Type->named('Int') );
    my $inner = $f->make('ArrayLiteral', inputs => [$c1, $c2]);
    $inner->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # $h{"k"} = $inner  -- element store of a ref (V1: store needs ptrtoint)
    my $key_w = $f->make('Constant', value => 'k', const_type => 'string');
    $key_w->set_stamp( Chalk::MOP::Type->named('Str') );
    my $lval = $f->make('Subscript', inputs => [$hash, $key_w]);
    $lval->set_kind('hash');   # (a hash subscript, as B::SoN marks it)
    $lval->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $assign = $f->make('Assign', inputs => [$lval, $inner]);
    $assign->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # Read back: Length(Subscript(%h,"k")) = 2
    my $key_r = $f->make('Constant', value => 'k', const_type => 'string');
    $key_r->set_stamp( Chalk::MOP::Type->named('Str') );
    my $got = $f->make('Subscript', inputs => [$hash, $key_r]);
    $got->set_kind('hash');   # (a hash subscript, as B::SoN marks it)
    $got->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
    my $got_len = $f->make('Length', inputs => [$got]);
    $got_len->set_stamp( Chalk::MOP::Type->named('Int') );

    # Existing chain: the store is the last effect; the Print goes after it,
    # keeping the store emitted before the read this case is testing.
    my $ret = print_and_return($f, $got_len, $assign);

    my $ll;
    my $t2_ll = eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    is(defined $t2_ll ? run_ll($t2_ll) : $@, '2', 'the length of the array read back');
};

# ---------------------------------------------------------------------------
# I-C: _lower_length Str branch emits extractvalue on an i8* pointer.
#
# lower_value for Str returns i8*, not %StrPair.  The length branch does:
#   extractvalue %StrPair $str_ref, 1   <- i8* is not %StrPair, invalid IR
#
# After fix: use _str_len_table for compile-time-known lengths, or die GAP
# if length is not tracked.  For a string constant, the length IS tracked
# (see _lower_str_constant), so lli must accept and return Int:<len>.
# ---------------------------------------------------------------------------
subtest 'I-C: Length(Str) uses _str_len_table not extractvalue' => sub {
    my $f = _mk();

    # A string constant "hello" (length=5)
    my $str = $f->make('Constant', value => 'hello', const_type => 'string');
    $str->set_stamp( Chalk::MOP::Type->named('Str') );

    my $len = $f->make('Length', inputs => [$str]);
    $len->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = print_and_return($f, $len);

    my $ll;
    eval { $ll = Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!$@, "I-C lower() does not die: $@") or diag("error: $@");

    SKIP: {
        skip "I-C lowering failed, cannot run lli", 2 unless defined $ll;

        my $ec = ll_exit_code($ll);
        is($ec, 0, 'I-C .ll is valid LLVM IR (lli exit 0)')
            or diag("I-C: extractvalue on i8* is invalid LLVM IR:\n$ll");

        my $out = run_ll($ll);
        is($out, '5', 'I-C lli output is 5 (length("hello")=5)');
    }

    done_testing;
};

# ---------------------------------------------------------------------------
# I-D: _lower_length fallback assumes cache holds i8*, but _lower_array_deref
# puts %Array* there.
#
# Length(PostfixDeref(@$ref)) — scalar(@$ref):
# - _lower_array_deref is called first, puts %Array* in cache{deref_node->id}
# - _lower_length calls lower_value(deref_node) -> hits cache -> returns %Array*
# - fallback branch: bitcast i8* %Array* to %Array*  <- type error
#
# After fix: _lower_array_deref populates _arr_table; _lower_length finds it
# and skips the bitcast.  lli must accept and return Int:3.
# ---------------------------------------------------------------------------
subtest 'I-D: Length(PostfixDeref(@$ref)) — scalar(@$ref) — valid IR' => sub {
    my $f = _mk();

    # Build ArrayRef(100, 200, 300)
    my $c100 = $f->make('Constant', value => '100', const_type => 'integer');
    $c100->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c200 = $f->make('Constant', value => '200', const_type => 'integer');
    $c200->set_stamp( Chalk::MOP::Type->named('Int') );
    my $c300 = $f->make('Constant', value => '300', const_type => 'integer');
    $c300->set_stamp( Chalk::MOP::Type->named('Int') );
    my $ref = $f->make('ArrayLiteral', inputs => [$c100, $c200, $c300]);
    $ref->set_stamp( Chalk::MOP::Type->named('ArrayRef') );

    # PostfixDeref(@, ref) -> Array
    my $deref = $f->make('PostfixDeref', inputs => [$ref], sigil => '@');
    $deref->set_stamp( Chalk::MOP::Type->named('Array') );

    # Length(deref) — scalar(@$ref) -> 3
    my $len = $f->make('Length', inputs => [$deref]);
    $len->set_stamp( Chalk::MOP::Type->named('Int') );

    my $ret = print_and_return($f, $len);

    my $ll;
    eval { $ll = Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
    ok(!$@, "I-D lower() does not die: $@") or diag("error: $@");

    SKIP: {
        skip "I-D lowering failed, cannot run lli", 2 unless defined $ll;

        my $ec = ll_exit_code($ll);
        is($ec, 0, 'I-D .ll is valid LLVM IR (lli exit 0)')
            or diag("I-D: bitcast i8* %Array* to %Array* is invalid LLVM IR:\n$ll");

        my $out = run_ll($ll);
        is($out, '3', 'I-D lli output is 3 (scalar(@$ref) = 3)');
    }

    done_testing;
};

# ---------------------------------------------------------------------------
# Branch-review ERRH-F3: a %Slot payload store must DIE GAP for a repr it
# cannot hold, not emit invalid `store i64 <i8*/double>` for lli to reject.
# The contract is loud-at-lowering, not loud-at-lli.
#
# WHICH reprs it cannot hold has narrowed. A %Slot is {i1 defined, i64 payload}
# and a %HashEntry inlines the same pair, so an element is ONE MACHINE WORD --
# but _box_payload now BOXES the wide ones rather than refusing them: a Str
# allocates a heap %StrPair and stores its address, a Num bitcasts, a Boolean
# zero-extends. So a Str element in a LITERAL aggregate lowers correctly, and
# this subtest no longer asserts it GAPs. Verified end-to-end against perl:
# `my @a = ("hi","there"); print $a[1]` prints "there", and length() of it is 5.
#
# What is STILL a GAP is a type-changing element STORE, and for a reason that
# is about inference rather than storage: a container's element repr is derived
# from its literal initializers alone (_element_repr), so a store that changes
# the element type is invisible to it and every read stays stamped at the old
# repr. The store would box correctly and the read would unbox as the wrong
# type -- a silent miscompile. That is the assertion this subtest keeps.
# ---------------------------------------------------------------------------
subtest 'a wide literal element is boxed; a type-changing store is TODO' => sub {
    # A Str element in a LITERAL ArrayRef now lowers -- it is boxed.
    {
        my $f = _mk();
        my $s = $f->make('Constant', value => 'oops', const_type => 'string');
        $s->set_stamp( Chalk::MOP::Type->named('Str') );
        my $arr = $f->make('ArrayLiteral', inputs => [$s]);
        $arr->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
        my $len = $f->make('Length', inputs => [$arr]);
        $len->set_stamp( Chalk::MOP::Type->named('Int') );
        my $ret = $f->make_cfg('Return', inputs => [$len]);
        eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
        unlike($@ // '', qr/GAP/,
            'a Str element in a literal ArrayRef lowers (boxed into a %StrPair)');
    }
    # Likewise a Str VALUE in a literal HashRef: %HashEntry boxes by the same
    # rule. (This case used to "pass" for an unrelated reason -- the lowering
    # died on `cannot emit return of repr=HashRef` before the Str value was
    # ever reached -- so it never tested what it claimed. Return the Length
    # instead, which is lowerable, so the value store is actually exercised.)
    {
        my $f = _mk();
        my $k = $f->make('Constant', value => 'k', const_type => 'string');
        $k->set_stamp( Chalk::MOP::Type->named('Str') );
        my $v = $f->make('Constant', value => 'oops', const_type => 'string');
        $v->set_stamp( Chalk::MOP::Type->named('Str') );
        my $h = $f->make('HashLiteral', inputs => [$k, $v]);
        $h->set_stamp( Chalk::MOP::Type->named('HashRef') );
        my $len = $f->make('Length', inputs => [$h]);
        $len->set_stamp( Chalk::MOP::Type->named('Int') );
        my $ret = $f->make_cfg('Return', inputs => [$len]);
        eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
        unlike($@ // '', qr/GAP/,
            'a Str value in a literal HashRef lowers (boxed into a %HashEntry)');
    }
    # A type-changing element store: `my @a = (0); $a[0] = "oops"`.
    #
    # TODO rather than an asserted GAP. Asserting the GAP would go RED the day
    # the capability lands -- punishing the fix and training the next person to
    # edit the test. As a TODO the same event is a SURPRISE SUCCESS: still
    # visible, but as good news.
    #
    # What it needs: a container's element repr is derived from its literal
    # initializers alone (_element_repr), so a store that CHANGES the element
    # type is invisible to inference and every read stays stamped at the old
    # repr. The store boxes correctly and the read unboxes as the wrong type --
    # a silent miscompile, which is why the backend refuses. Closing it means
    # the element repr becoming the join over the literals AND every stored
    # value, with a coercion bridging any element that does not conform.
    TODO: {
        local $TODO = 'element repr is derived from literal initializers only, '
                    . 'so a type-changing store is invisible to inference';

        my $f = _mk();
        my $z = $f->make('Constant', value => '0', const_type => 'integer');
        $z->set_stamp( Chalk::MOP::Type->named('Int') );
        my $arr = $f->make('ArrayLiteral', inputs => [$z]);
        $arr->set_stamp( Chalk::MOP::Type->named('ArrayRef') );
        my $idx = $f->make('Constant', value => '0', const_type => 'integer');
        $idx->set_stamp( Chalk::MOP::Type->named('Int') );
        my $lv = $f->make('Subscript', inputs => [$arr, $idx]);
        $lv->set_stamp( Chalk::MOP::Type->named('Int') );
        my $s = $f->make('Constant', value => 'oops', const_type => 'string');
        $s->set_stamp( Chalk::MOP::Type->named('Str') );
        my $as = $f->make('Assign', inputs => [$lv, $s]);
        $as->set_stamp( Chalk::MOP::Type->named('Str') );
        my $ret = $f->make_cfg('Return', inputs => [$as]);
        eval { Chalk::Target::LLVM->lower(rooted($ret), program_mode => 1) };
        unlike($@ // '', qr/GAP/,
            'a Str rhs in an element store lowers');
    }
};

done_testing;
